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
  }) : _baseDirectory = baseDirectory ?? getApplicationSupportDirectory,
       _compress = compress ?? _compressInIsolate;

  final Future<Directory> Function() _baseDirectory;
  final Future<Uint8List> Function(Uint8List jpeg) _compress;
  Future<Directory>? _base;

  Future<Directory> get _root => _base ??= _baseDirectory();

  static Future<Uint8List> _compressInIsolate(Uint8List jpeg) =>
      Isolate.run(() => compressSheetImage(jpeg));

  /// Compresses [jpeg] to at most [maxSheetImageBytes] (US-25-AC2), writes
  /// it as a new file and returns the path to store.
  Future<String> save(Uint8List jpeg) async {
    final bytes = await _compress(jpeg);
    final path = '$submissionImagesFolder/${newId()}.jpg';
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
}
