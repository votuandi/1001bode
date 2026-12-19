import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

import '../core/images/sheet_image_codec.dart';
import 'ids.dart';

/// Folder of graded sheet pictures under the app's private support
/// directory. Stored paths are relative (`submission_images/<id>.jpg`) so
/// they survive a moved app container. Never leaves the phone (rule 7).
const submissionImagesFolder = 'submission_images';

/// Pictures of graded sheets, kept as evidence for review (US-25, US-27).
class SubmissionImageStore {
  SubmissionImageStore({
    Future<Directory> Function()? baseDirectory,
    Future<Uint8List> Function(Uint8List jpeg)? compress,
    DateTime Function()? clock,
  }) : _baseDirectory = baseDirectory ?? getApplicationSupportDirectory,
       _compress = compress ?? _compressInIsolate,
       _startedAt = (clock ?? DateTime.now)();

  final Future<Directory> Function() _baseDirectory;
  final Future<Uint8List> Function(Uint8List jpeg) _compress;
  final DateTime _startedAt;

  /// Files written by this run; the sweep never touches them.
  final _written = <String>{};
  Future<Directory>? _base;

  Future<Directory> get _root => _base ??= _baseDirectory();

  static Future<Uint8List> _compressInIsolate(Uint8List jpeg) =>
      Isolate.run(() => compressSheetImage(jpeg));

  /// Compresses [jpeg] to at most [maxSheetImageBytes] (US-25-AC2), writes
  /// it as a new file and returns the path to store.
  Future<String> save(Uint8List jpeg) async {
    final bytes = await _compress(jpeg);
    final path = '$submissionImagesFolder/${newId()}.jpg';
    _written.add(path);
    final file = await resolve(path);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes, flush: true);
    return path;
  }

  /// The file of a stored [path].
  Future<File> resolve(String path) async =>
      File('${(await _root).path}/$path');

  /// Deletes the file of [path]; nothing happens when it is already gone.
  Future<void> delete(String path) async {
    final file = await resolve(path);
    if (await file.exists()) await file.delete();
  }

  /// Deletes the pictures of an earlier run that no sheet refers to (the
  /// app closed while a deleted sheet could still be undone, US-26-AC3).
  /// [usedAmong] returns the paths a sheet still refers to. Files of this
  /// run are skipped: one may belong to a sheet being saved.
  Future<int> deleteOrphans(
    Future<Set<String>> Function(Set<String> paths) usedAmong,
  ) async {
    final dir = Directory('${(await _root).path}/$submissionImagesFolder');
    if (!await dir.exists()) return 0;
    final old = <String>{};
    await for (final entity in dir.list()) {
      if (entity is! File) continue;
      final path = '$submissionImagesFolder/${entity.uri.pathSegments.last}';
      if (_written.contains(path)) continue;
      if (!(await entity.lastModified()).isBefore(_startedAt)) continue;
      old.add(path);
    }
    if (old.isEmpty) return 0;
    final orphans = old.difference(await usedAmong(old));
    for (final path in orphans) {
      await delete(path);
    }
    return orphans.length;
  }
}
