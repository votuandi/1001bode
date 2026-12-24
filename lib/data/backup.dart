import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:path_provider/path_provider.dart';
import 'package:omr/omr.dart' show SheetLayoutException;
import 'package:sqlite3/sqlite3.dart' as sql;

import '../domain/backup.dart';
import '../domain/exam_set.dart';
import '../domain/question.dart';
import '../domain/question_list.dart';
import '../domain/question_structure.dart';
import '../domain/variant_parts.dart';
import 'database.dart';
import 'question_images.dart';
import 'repositories/exam_set_repository.dart';
import 'submission_images.dart';

/// Entry names inside a backup zip.
abstract final class BackupEntries {
  static const manifest = 'backup.json';
  static const database = 'database.sqlite';
}

/// Value of `app` in the manifest; any other zip is no backup of this app.
const _appId = '1001bode';

/// Layout of the zip; bump when entries change in a way older apps misread.
const _format = 1;

/// A picture entry: `question_images/<name>` or `submission_images/<name>`.
final _imageEntry = RegExp(
  '^($questionImagesFolder|$submissionImagesFolder)/[A-Za-z0-9_-]+'
  r'(\.[A-Za-z0-9]+)?$',
);

/// A backup just written to the app's temporary folder, ready to share.
class BackupFile {
  const BackupFile({
    required this.path,
    required this.fileName,
    required this.record,
    this.missingImages = 0,
  });

  final String path;
  final String fileName;
  final BackupRecord record;

  /// Pictures a row points to whose file is no longer on the phone; the
  /// backup holds the rows without them and the teacher is told (rule 2).
  final int missingImages;
}

/// A backup checked, unpacked and migrated to this app's schema, waiting
/// for the teacher to confirm. Nothing on the phone has changed yet.
class PreparedRestore {
  const PreparedRestore._({
    required this.databasePath,
    required this.summary,
    required this.createdAt,
    required this._images,
    required this._folder,
  });

  /// A restore that is only shown, for widget tests of the backup screen.
  @visibleForTesting
  const PreparedRestore.forTest({
    required this.summary,
    required this.createdAt,
  }) : databasePath = '',
       _images = const [],
       _folder = '';

  /// The unpacked database, already at this app's schema version.
  final String databasePath;
  final BackupSummary summary;

  /// When the backup was made, in local time.
  final DateTime createdAt;

  final List<String> _images;
  final String _folder;
}

/// Backup and restore of every table and picture (US-32).
///
/// Restore replaces all data in one transaction: if anything fails part way,
/// the rows and pictures on the phone stay as they were (US-32-AC2).
class BackupService {
  BackupService(
    this._db, {
    Future<Directory> Function()? supportDirectory,
    Future<Directory> Function()? temporaryDirectory,
    DateTime Function()? clock,
  }) : _supportDirectory = supportDirectory ?? getApplicationSupportDirectory,
       _temporaryDirectory = temporaryDirectory ?? getTemporaryDirectory,
       _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final Future<Directory> Function() _supportDirectory;
  final Future<Directory> Function() _temporaryDirectory;
  final DateTime Function() _clock;

  /// Sets, variants and graded sheets on the phone now.
  Future<BackupSummary> currentSummary() => _summaryOf(_db);

  /// Sheets graded after [since]; every sheet when [since] is null.
  Future<int> sheetsGradedSince(DateTime? since) async {
    final count = _db.submissions.id.count();
    final query = _db.selectOnly(_db.submissions)..addColumns([count]);
    if (since != null) {
      query.where(_db.submissions.scannedAt.isBiggerThanValue(since));
    }
    return (await query.getSingle()).read(count)!;
  }

  /// Writes a `.zip` with a copy of the database, every picture a row points
  /// to and a manifest, in the temporary folder. The teacher shares it.
  Future<BackupFile> createBackup() async {
    final now = _clock();
    final folder = await _backupFolder();
    if (await folder.exists()) await folder.delete(recursive: true);
    await folder.create(recursive: true);
    final snapshot = File('${folder.path}/${BackupEntries.database}');
    // A consistent copy of the open database, without its WAL.
    await _db.customStatement('VACUUM INTO ?', [snapshot.path]);
    final summary = await currentSummary();
    final support = await _supportDirectory();
    final fileName = backupFileName(now);
    final zipPath = '${folder.path}/$fileName';
    final encoder = ZipFileEncoder()..create(zipPath);
    var missing = 0;
    try {
      await encoder.addFile(snapshot, BackupEntries.database);
      for (final path in await _referencedImages(_db)) {
        final file = File('${support.path}/$path');
        if (await file.exists()) {
          await encoder.addFile(file, path);
        } else {
          missing++;
        }
      }
      encoder.addArchiveFile(
        ArchiveFile.string(
          BackupEntries.manifest,
          jsonEncode({
            'app': _appId,
            'format': _format,
            'schemaVersion': _db.schemaVersion,
            'createdAt': now.toUtc().toIso8601String(),
            'summary': summary.toJson(),
            'missingImages': missing,
          }),
        ),
      );
    } finally {
      await encoder.close();
      await snapshot.delete();
    }
    return BackupFile(
      path: zipPath,
      fileName: fileName,
      record: BackupRecord(
        createdAt: now,
        sizeBytes: await File(zipPath).length(),
        summary: summary,
      ),
      missingImages: missing,
    );
  }

  /// How long a made backup stays in the temporary folder. The share sheet
  /// returns when the teacher picks an app, before that app (Gmail, Drive,
  /// Zalo) has read the file, so the zip cannot be deleted right then.
  static const staleAfter = Duration(hours: 1);

  /// Deletes backups made more than [staleAfter] ago: they hold pupils' data
  /// (AGENTS.md rule 7) and every share has long finished. Run when the app
  /// starts and when the backup screen opens; [createBackup] also replaces the
  /// previous one.
  Future<void> deleteStaleBackups() async {
    final folder = await _backupFolder();
    if (!await folder.exists()) return;
    final cutoff = _clock().subtract(staleAfter);
    await for (final entity in folder.list()) {
      final modified = (await entity.stat()).modified;
      if (modified.isBefore(cutoff)) await _deleteQuietly(entity);
    }
  }

  Future<Directory> _backupFolder() async =>
      Directory('${(await _temporaryDirectory()).path}/backup');

  /// Checks and unpacks the backup at [zipPath] and migrates its database to
  /// this app's schema. Throws [BackupInvalidException] for a file that is no
  /// backup or is damaged, [BackupTooNewException] for one from a newer app.
  Future<PreparedRestore> prepareRestore(String zipPath) async {
    final folder = await _restoreFolder();
    if (await folder.exists()) await folder.delete(recursive: true);
    await folder.create(recursive: true);
    try {
      return await _prepare(zipPath, folder);
    } catch (_) {
      await _deleteQuietly(folder);
      rethrow;
    }
  }

  /// Drops a backup the teacher did not restore.
  Future<void> discard(PreparedRestore prepared) =>
      _deleteQuietly(Directory(prepared._folder));

  /// Replaces every row and picture with those of [prepared]. Throws
  /// [RestoreFailedException] when it could not, leaving the data as it was.
  Future<void> restore(PreparedRestore prepared) async {
    final support = await _supportDirectory();
    final added = <File>[];
    try {
      // New pictures first: names are unique ids, so an existing file with
      // the same name already holds the same picture.
      for (final path in prepared._images) {
        final target = File('${support.path}/$path');
        if (await target.exists()) continue;
        await target.parent.create(recursive: true);
        added.add(target);
        await File('${prepared._folder}/$path').copy(target.path);
      }
      await _replaceRows(prepared.databasePath);
    } catch (e) {
      for (final file in added) {
        await _deleteQuietly(file);
      }
      throw RestoreFailedException(e);
    } finally {
      await _deleteQuietly(Directory(prepared._folder));
    }
    _db.notifyUpdates({
      for (final table in _db.allTables) TableUpdate.onTable(table),
    });
    // Pictures of the old data; a leftover only costs space.
    try {
      await _deleteUnreferencedImages(support);
    } catch (_) {}
  }

  Future<Directory> _restoreFolder() async =>
      Directory('${(await _temporaryDirectory()).path}/restore');

  Future<PreparedRestore> _prepare(String zipPath, Directory folder) async {
    final input = InputFileStream(zipPath);
    final images = <String>[];
    Map<String, Object?>? manifest;
    final database = File('${folder.path}/${BackupEntries.database}');
    var hasDatabase = false;
    try {
      final Archive archive;
      try {
        archive = ZipDecoder().decodeStream(input, verify: true);
      } catch (e) {
        throw BackupInvalidException('not a zip: $e');
      }
      for (final entry in archive.files) {
        if (!entry.isFile) continue;
        final name = entry.name;
        try {
          if (name == BackupEntries.manifest) {
            final decoded = jsonDecode(utf8.decode(entry.readBytes()!));
            if (decoded is! Map<String, Object?>) {
              throw const FormatException('manifest is no object');
            }
            manifest = decoded;
          } else if (name == BackupEntries.database ||
              _imageEntry.hasMatch(name)) {
            final target = File('${folder.path}/$name');
            await target.parent.create(recursive: true);
            final out = OutputFileStream(target.path);
            try {
              entry.writeContent(out);
            } finally {
              await out.close();
            }
            if (name == BackupEntries.database) {
              hasDatabase = true;
            } else {
              images.add(name);
            }
          }
        } on BackupInvalidException {
          rethrow;
        } catch (e) {
          throw BackupInvalidException('bad entry $name: $e');
        }
      }
    } finally {
      await input.close();
    }

    final found = manifest;
    if (found == null || !hasDatabase) {
      throw const BackupInvalidException('manifest or database missing');
    }
    final (version, createdAt) = _readManifest(found);
    _checkDatabase(database.path, manifestVersion: version);

    final staged = AppDatabase(NativeDatabase(database));
    final BackupSummary summary;
    try {
      // The first query runs the migrations up to this app's schema.
      summary = await _summaryOf(staged);
      await _checkExamSets(staged);
      await _checkQuestions(staged);
      await _checkVariants(staged);
    } on BackupInvalidException {
      rethrow;
    } on QuestionStructureException catch (e) {
      throw BackupInvalidException('$e');
    } catch (e) {
      throw BackupInvalidException('migration failed: $e');
    } finally {
      await staged.close();
    }
    return PreparedRestore._(
      databasePath: database.path,
      summary: summary,
      createdAt: createdAt,
      images: images,
      folder: folder.path,
    );
  }

  (int, DateTime) _readManifest(Map<String, Object?> manifest) {
    final version = manifest['schemaVersion'];
    final createdAt = manifest['createdAt'];
    if (manifest['app'] != _appId ||
        manifest['format'] != _format ||
        version is! int ||
        version < 1 ||
        createdAt is! String) {
      throw const BackupInvalidException('unknown manifest');
    }
    final parsed = DateTime.tryParse(createdAt);
    if (parsed == null) {
      throw const BackupInvalidException('bad createdAt');
    }
    if (version > _db.schemaVersion) {
      throw BackupTooNewException(
        backupVersion: version,
        appVersion: _db.schemaVersion,
      );
    }
    return (version, parsed.toLocal());
  }

  /// Reads the unpacked file as plain SQLite before Drift touches it.
  void _checkDatabase(String path, {required int manifestVersion}) {
    final sql.Database raw;
    try {
      raw = sql.sqlite3.open(path, mode: sql.OpenMode.readOnly);
    } catch (e) {
      throw BackupInvalidException('cannot open database: $e');
    }
    try {
      final int version;
      try {
        version = raw.userVersion;
      } catch (e) {
        throw BackupInvalidException('not a database: $e');
      }
      if (version > _db.schemaVersion) {
        throw BackupTooNewException(
          backupVersion: version,
          appVersion: _db.schemaVersion,
        );
      }
      if (version < 1 || version != manifestVersion) {
        throw BackupInvalidException('schema version $version');
      }
      try {
        final check = raw.select('PRAGMA integrity_check');
        if (check.length != 1 || check.first.values.first != 'ok') {
          throw const BackupInvalidException('integrity check failed');
        }
        if (raw.select('PRAGMA foreign_key_check').isNotEmpty) {
          throw const BackupInvalidException('broken references');
        }
        final tables = raw.select(
          "SELECT 1 FROM sqlite_master WHERE type = 'table' "
          "AND name = 'exam_set'",
        );
        if (tables.isEmpty) {
          throw const BackupInvalidException('no exam_set table');
        }
      } on BackupInvalidException {
        rethrow;
      } catch (e) {
        throw BackupInvalidException('damaged database: $e');
      }
    } finally {
      raw.close();
    }
  }

  /// Throws [BackupInvalidException] when a "3 phần" set has no usable parts
  /// or totals that contradict them, or a "4 đáp án" set holds a question of
  /// another type: it could only be shown or graded wrongly.
  static Future<void> _checkExamSets(AppDatabase db) async {
    final misplaced = await db
        .customSelect(
          'SELECT q.id FROM question q JOIN exam_set e ON e.id = '
          "q.exam_set_id WHERE e.kind = 'mcq4' AND q.type <> 'mcq4' LIMIT 1",
        )
        .get();
    if (misplaced.isNotEmpty) {
      throw const BackupInvalidException('question type does not fit its set');
    }
    // Reading the rows also refuses an unknown kind or broken JSON.
    for (final set in await db.select(db.examSets).get()) {
      final points = set.partPoints;
      final counts = set.partCounts;
      if (set.kind != ExamSetKind.threeParts) {
        if (points != null || counts != null) {
          throw const BackupInvalidException('parts on a set without them');
        }
        continue;
      }
      if (points == null || !points.isValid) {
        throw const BackupInvalidException('bad points per part');
      }
      if (counts == null) continue;
      try {
        counts.check();
      } on SheetLayoutException catch (e) {
        throw BackupInvalidException('bad question counts: $e');
      }
      if (set.questionCount != counts.total ||
          (set.maxScore - points.maxScore(counts)).abs() > 1e-6) {
        throw const BackupInvalidException('totals do not match the parts');
      }
    }
  }

  /// Throws [QuestionStructureException] when a true/false or short-answer
  /// question lacks its statements or has an impossible answer: such a
  /// question could only be graded wrongly.
  static Future<void> _checkQuestions(AppDatabase db) async {
    for (final (questions, options, link) in [
      ('question', 'option', 'question_id'),
      ('bank_question', 'bank_option', 'bank_question_id'),
    ]) {
      final rows = await db
          .customSelect(
            'SELECT q.type, q.short_answers, q.unfinished_answers, '
            '(SELECT COUNT(*) FROM "$options" o WHERE o.$link = q.id) AS n '
            "FROM $questions q WHERE q.type <> 'mcq4'",
          )
          .get();
      for (final row in rows) {
        checkQuestionStructure(
          type: const QuestionTypeConverter().fromSql(row.read('type')),
          optionTotal: row.read('n'),
          shortAnswers: const StringListConverter().fromSql(
            row.read('short_answers'),
          ),
          unfinishedAnswers: const StringListConverter().fromSql(
            row.read('unfinished_answers'),
          ),
        );
      }
    }
  }

  /// Throws [BackupInvalidException] when a variant of a "3 phần" set does
  /// not hold exactly the questions of each part with their answers, or a
  /// "4 đáp án" variant has parts: sheets would be graded wrongly (US-59).
  static Future<void> _checkVariants(AppDatabase db) async {
    final examSets = {
      for (final set in await db.select(db.examSets).get()) set.id: set,
    };
    final repository = ExamSetRepository(db);
    final questions = <String, List<QuestionWithOptions>>{};
    for (final v in await db.select(db.variants).get()) {
      final set = examSets[v.examSetId]!;
      if (set.kind != ExamSetKind.threeParts) {
        if (v.trueFalse != null || v.shortAnswer != null) {
          throw const BackupInvalidException('parts on a variant without them');
        }
        continue;
      }
      final written = questions[set.id] ??= await repository.getQuestions(
        set.id,
      );
      final counts = set.partCounts;
      if (set.status == ExamSetStatus.locked &&
          counts != null &&
          SheetPart.values.any(
            (p) => questionsOfPart(written, p).length != counts.of(p),
          )) {
        throw const BackupInvalidException('questions do not fill the parts');
      }
      try {
        checkThreePartVariant(v.asDraft, written);
      } on ArgumentError catch (e) {
        throw BackupInvalidException('${e.message}');
      }
    }
  }

  /// Swaps every row for those of the staged database in one transaction.
  Future<void> _replaceRows(String stagedPath) async {
    // ATTACH cannot run inside a transaction.
    await _db.customStatement('ATTACH DATABASE ? AS backup', [stagedPath]);
    try {
      await _db.transaction(() async {
        // Rows are checked against each other only at the end.
        await _db.customStatement('PRAGMA defer_foreign_keys = ON');
        final tables = _db.allTables.toList();
        for (final table in tables.reversed) {
          await _db.customStatement(
            'DELETE FROM main."${table.actualTableName}"',
          );
        }
        for (final table in tables) {
          // By name: migrations may have left columns in another order.
          final columns = table.$columns.map((c) => '"${c.name}"').join(', ');
          final name = table.actualTableName;
          await _db.customStatement(
            'INSERT INTO main."$name" ($columns) '
            'SELECT $columns FROM backup."$name"',
          );
        }
        final broken = await _db
            .customSelect('PRAGMA main.foreign_key_check')
            .get();
        if (broken.isNotEmpty) {
          throw StateError('restored rows break references');
        }
      });
    } finally {
      await _db.customStatement('DETACH DATABASE backup');
    }
  }

  Future<void> _deleteUnreferencedImages(Directory support) async {
    final used = await _referencedImages(_db);
    for (final folder in [questionImagesFolder, submissionImagesFolder]) {
      final dir = Directory('${support.path}/$folder');
      if (!await dir.exists()) continue;
      await for (final entity in dir.list()) {
        if (entity is! File) continue;
        final path = '$folder/${entity.uri.pathSegments.last}';
        if (!used.contains(path)) await _deleteQuietly(entity);
      }
    }
  }

  static Future<Set<String>> _referencedImages(AppDatabase db) async {
    final rows = await db
        .customSelect(
          'SELECT image_path AS p FROM question WHERE image_path IS NOT NULL '
          'UNION SELECT image_path FROM option WHERE image_path IS NOT NULL '
          'UNION SELECT image_path FROM bank_question '
          'WHERE image_path IS NOT NULL '
          'UNION SELECT image_path FROM bank_option '
          'WHERE image_path IS NOT NULL '
          'UNION SELECT image_path FROM pending_sheets WHERE image_path IS NOT NULL '
          'UNION SELECT image_path FROM submission '
          'WHERE image_path IS NOT NULL',
        )
        .get();
    return {
      for (final row in rows) row.read<String>('p'),
      ...await bankDraftImages(db),
    }.where(_imageEntry.hasMatch).toSet();
  }

  static Future<BackupSummary> _summaryOf(AppDatabase db) async {
    final row = await db
        .customSelect(
          'SELECT (SELECT COUNT(*) FROM exam_set) AS sets, '
          '(SELECT COUNT(*) FROM variant) AS variants, '
          '(SELECT COUNT(*) FROM submission) AS sheets',
        )
        .getSingle();
    return BackupSummary(
      examSetCount: row.read<int>('sets'),
      variantCount: row.read<int>('variants'),
      submissionCount: row.read<int>('sheets'),
    );
  }

  static Future<void> _deleteQuietly(FileSystemEntity entity) async {
    try {
      await entity.delete(recursive: entity is Directory);
    } on FileSystemException {
      // Already gone, or held by the system; harmless.
    }
  }
}

/// The last backup and the reminder switch, in a small file next to the
/// database. Not part of a backup: it describes this phone.
class BackupPreferencesStore {
  BackupPreferencesStore({Future<Directory> Function()? directory})
    : _directory = directory ?? getApplicationSupportDirectory;

  final Future<Directory> Function() _directory;

  static const fileName = 'backup_preferences.json';

  Future<File> get _file async =>
      File('${(await _directory()).path}/$fileName');

  /// The saved preferences; defaults when none were saved or the file is
  /// unreadable.
  Future<BackupPreferences> load() async {
    try {
      final file = await _file;
      if (!await file.exists()) return const BackupPreferences();
      final json =
          jsonDecode(await file.readAsString()) as Map<String, Object?>;
      final last = json['last'];
      return BackupPreferences(
        last: last is Map<String, Object?> ? BackupRecord.fromJson(last) : null,
        remind: json['remind'] as bool? ?? true,
      );
    } catch (_) {
      return const BackupPreferences();
    }
  }

  Future<void> save(BackupPreferences preferences) async {
    final file = await _file;
    await file.parent.create(recursive: true);
    final temp = File('${file.path}.tmp');
    await temp.writeAsString(
      jsonEncode({
        'last': preferences.last?.toJson(),
        'remind': preferences.remind,
      }),
      flush: true,
    );
    await temp.rename(file.path);
  }
}
