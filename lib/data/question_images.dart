import 'dart:io';
import 'dart:isolate';

import 'package:drift/drift.dart';
import 'package:path_provider/path_provider.dart';

import '../core/images/illustration_codec.dart';
import 'database.dart';
import 'ids.dart';

/// Folder of question and answer illustrations, under the app's private
/// support directory. Stored paths are relative to that directory
/// (`question_images/<id>.jpg`) so they survive a moved app container.
const questionImagesFolder = 'question_images';

/// Pictures of unfinished edits in the bank editor (US-56), found in the
/// stored text so that an unreadable edit keeps its pictures and never stops
/// a clean-up or a backup.
Future<Set<String>> bankDraftImages(AppDatabase db) async => {
  for (final row in await db.customSelect('SELECT draft FROM bank_draft').get())
    for (final match in _draftImage.allMatches(row.read<String>('draft')))
      match[0]!,
};

final _draftImage = RegExp('$questionImagesFolder/[A-Za-z0-9_-]+\\.jpg');

/// Illustration files of questions and answers (US-12).
///
/// The database stores only the relative path. A file is deleted only when
/// no question, answer or bank row points to it any more, so copies of a
/// question (duplicated sets, bank copies) never lose their picture.
class QuestionImageStore {
  QuestionImageStore(
    this._db, {
    Future<Directory> Function()? baseDirectory,
    Future<Uint8List> Function(Uint8List bytes)? compress,
    DateTime Function()? clock,
  }) : _baseDirectory = baseDirectory ?? getApplicationSupportDirectory,
       _compress = compress ?? _compressInIsolate,
       _startedAt = (clock ?? DateTime.now)();

  final AppDatabase _db;
  final Future<Directory> Function() _baseDirectory;
  final Future<Uint8List> Function(Uint8List bytes) _compress;

  /// Files written before this were made by an earlier run of the app.
  final DateTime _startedAt;
  Future<Directory>? _base;

  /// Files written by this store (file times can be too coarse to tell).
  final _written = <String>{};

  Future<Directory> get _root => _base ??= _baseDirectory();

  static Future<Uint8List> _compressInIsolate(Uint8List bytes) =>
      Isolate.run(() => compressIllustration(bytes));

  /// Compresses [bytes] (US-12-AC1) and writes them as a new file; returns
  /// the path to store. Throws [FormatException] for bytes that are no image.
  Future<String> importImage(Uint8List bytes) async {
    final jpeg = await _compress(bytes);
    final path = '$questionImagesFolder/${newId()}.jpg';
    final file = await resolve(path);
    await file.parent.create(recursive: true);
    _written.add(path);
    await file.writeAsBytes(jpeg, flush: true);
    return path;
  }

  /// The file of a stored [path].
  Future<File> resolve(String path) async {
    final root = await _root;
    return File('${root.path}/$path');
  }

  /// Deletes the files of [paths] that no row refers to any more. Call it
  /// after the rows were deleted or changed. Never throws for a file that is
  /// already gone.
  Future<void> deleteUnused(Iterable<String?> paths) async {
    final candidates = {
      for (final p in paths)
        if (p != null && _isIllustrationPath(p)) p,
    };
    if (candidates.isEmpty) return;
    final used = await _usedAmong(candidates);
    for (final path in candidates.difference(used)) {
      await _delete(path);
    }
  }

  /// Deletes every illustration file no row refers to that an earlier run of
  /// the app left behind (closed while an undo was still possible, or before
  /// a replaced picture was cleaned up). Files of this run are skipped: the
  /// editor may hold one that is not saved yet.
  Future<int> deleteOrphans() async {
    final dir = Directory('${(await _root).path}/$questionImagesFolder');
    if (!await dir.exists()) return 0;
    final old = <String>{};
    await for (final entity in dir.list()) {
      if (entity is! File) continue;
      final path = '$questionImagesFolder/${entity.uri.pathSegments.last}';
      if (_written.contains(path)) continue;
      final modified = await entity.lastModified();
      if (!modified.isBefore(_startedAt)) continue;
      old.add(path);
    }
    if (old.isEmpty) return 0;
    final orphans = old.difference(await _usedAmong(old));
    for (final path in orphans) {
      await _delete(path);
    }
    return orphans.length;
  }

  Future<Set<String>> _usedAmong(Set<String> paths) async {
    final used = <String>{};
    final list = paths.toList();
    // SQLite caps bound variables; 200 per query is far below the limit.
    for (var i = 0; i < list.length; i += 200) {
      final chunk = list.sublist(
        i,
        i + 200 > list.length ? list.length : i + 200,
      );
      final marks = List.filled(chunk.length, '?').join(', ');
      final rows = await _db
          .customSelect(
            'SELECT image_path AS p FROM question WHERE image_path IN ($marks) '
            'UNION SELECT image_path FROM option WHERE image_path IN ($marks) '
            'UNION SELECT image_path FROM bank_question '
            'WHERE image_path IN ($marks) '
            'UNION SELECT image_path FROM bank_option '
            'WHERE image_path IN ($marks)',
            variables: [
              for (var t = 0; t < 4; t++)
                for (final p in chunk) Variable.withString(p),
            ],
          )
          .get();
      used.addAll(rows.map((r) => r.read<String>('p')));
    }
    used.addAll(paths.intersection(await bankDraftImages(_db)));
    return used;
  }

  /// Only files this store wrote: `question_images/<name>`, nothing else.
  static bool _isIllustrationPath(String path) =>
      path.startsWith('$questionImagesFolder/') &&
      !path.contains('..') &&
      path.indexOf('/') == path.lastIndexOf('/');

  Future<void> _delete(String path) async {
    final file = await resolve(path);
    try {
      await file.delete();
    } on PathNotFoundException {
      // Already gone.
    }
  }
}
