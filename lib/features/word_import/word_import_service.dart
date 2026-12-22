import 'dart:isolate';
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;

import '../../data/providers.dart';
import '../../data/question_images.dart';
import '../../domain/docx_parser.dart';
import '../../domain/paste_parser.dart';

typedef WordFilePicker = Future<XFile?> Function();

final wordFilePickerProvider = Provider<WordFilePicker>(
  (ref) =>
      () => openFile(
        acceptedTypeGroups: const [
          XTypeGroup(
            label: 'Word',
            extensions: ['docx'],
            mimeTypes: [
              'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
            ],
            uniformTypeIdentifiers: [
              'org.openxmlformats.wordprocessingml.document',
            ],
          ),
        ],
      ),
);

final wordImportServiceProvider = Provider<WordImportService>(
  (ref) => WordImportService(ref.watch(questionImageStoreProvider)),
);

/// Prepares illustrations before preview. Rows are written only on confirmation.
class WordImportService {
  WordImportService(this.images);
  final QuestionImageStore images;

  Future<List<PastedQuestion>> read(XFile file) async {
    final name = file.name;
    if (!name.toLowerCase().endsWith('.docx')) {
      throw const DocxException(DocxFailure.wrongType);
    }
    if (await file.length() > maxDocxBytes) {
      throw const DocxException(DocxFailure.tooLarge);
    }
    final bytes = await file.readAsBytes();
    final document = await Isolate.run(() => parseDocx(bytes, fileName: name));
    final paths = <String, String>{};
    final unreadable = <String>{};
    try {
      for (final entry in document.images.entries) {
        try {
          final pictures = entry.value;
          final bytes = pictures.length == 1
              ? pictures.single
              : await Isolate.run(() => _combinePictures(pictures));
          paths[entry.key] = await images.importImage(bytes);
        } on FormatException {
          unreadable.add(entry.key);
        }
      }
      return [
        for (final q in document.questions)
          PastedQuestion(
            number: q.number,
            draft: q.draft
                .withImage(paths[q.draft.imagePath])
                .withOptionImage(0, paths[q.draft.optionImages[0]])
                .withOptionImage(1, paths[q.draft.optionImages[1]])
                .withOptionImage(2, paths[q.draft.optionImages[2]])
                .withOptionImage(3, paths[q.draft.optionImages[3]]),
            readProblems: [
              ...q.readProblems,
              if (q.draft.imagePaths.any(unreadable.contains))
                const PasteProblem(PasteProblemKind.unsupportedImage),
            ],
          ),
      ];
    } catch (_) {
      await images.deleteUnused(paths.values);
      rethrow;
    }
  }
}

Uint8List _combinePictures(List<Uint8List> pictures) {
  final decoded = [for (final bytes in pictures) img.decodeImage(bytes)];
  if (decoded.any((image) => image == null)) {
    throw const FormatException('Unsupported Word illustration');
  }
  final scaled = [
    for (final image in decoded)
      if (image!.width > 1600) img.copyResize(image, width: 1600) else image,
  ];
  final width = scaled
      .map((image) => image.width)
      .reduce((a, b) => a > b ? a : b);
  final height = scaled.fold<int>(0, (sum, image) => sum + image.height);
  final combined = img.Image(width: width, height: height)
    ..clear(img.ColorRgb8(255, 255, 255));
  var y = 0;
  for (final image in scaled) {
    img.compositeImage(combined, image, dstY: y);
    y += image.height;
  }
  return img.encodePng(combined);
}
