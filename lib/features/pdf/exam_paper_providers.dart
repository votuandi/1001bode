import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/pdf/exam_paper_pdf.dart';
import '../../data/providers.dart';
import '../../domain/variant_preview.dart';
import '../../l10n/app_localizations.dart';
import 'exam_paper_data.dart';

/// Builds the PDF bytes of a paper.
typedef ExamPaperRenderer = Future<Uint8List> Function(ExamPaper paper);

/// Reads the bytes of stored pictures, by stored path.
typedef PaperImageLoader = Future<Map<String, Uint8List>> Function(
  Set<String> paths,
);

/// Fonts embedded in the paper, loaded once from assets.
final examPaperFontsProvider = FutureProvider<ExamPaperFonts>(
  (ref) => ExamPaperFonts.load(),
);

/// Renders in a background isolate (US-20); tests replace it.
final examPaperRendererProvider = Provider<ExamPaperRenderer>(
  (ref) =>
      (paper) async => renderExamPaperInIsolate(
        paper,
        await ref.read(examPaperFontsProvider.future),
      ),
);

/// Pictures from the app's image store; a missing file stops the build
/// with [MissingPaperImage] instead of printing a gap.
final paperImageLoaderProvider = Provider<PaperImageLoader>((ref) {
  final store = ref.watch(questionImageStoreProvider);
  return (paths) async => {
    for (final path in paths)
      path: await () async {
        final file = await store.resolve(path);
        if (!await file.exists()) throw MissingPaperImage(path);
        return file.readAsBytes();
      }(),
  };
});

/// What to print: variant [code] of exam set [examSetId] at [fontSize], or
/// at the set's own size when null.
typedef ExamPdfRequest = ({
  String examSetId,
  int code,
  double? fontSize,
  AppLocalizations l10n,
});

/// PDF of one variant's exam paper, rebuilt when the set, its questions,
/// its variants or the print header change.
final examPaperPdfProvider = FutureProvider.autoDispose
    .family<Uint8List, ExamPdfRequest>((ref, request) async {
      final id = request.examSetId;
      final examSet = await ref.watch(examSetProvider(id).future);
      if (examSet != null) refuseThreeParts(examSet);
      final questions = await ref.watch(examSetQuestionsProvider(id).future);
      final variants = await ref.watch(examSetVariantsProvider(id).future);
      final header = await ref.watch(printHeaderProvider.future);
      final variant = variants.where((v) => v.code == request.code).firstOrNull;
      if (examSet == null || variant == null) {
        throw VariantMismatch('Variant ${request.code} of $id is missing');
      }
      final images = await ref.read(paperImageLoaderProvider)(
        paperImagePaths(questions),
      );
      final paper = examPaperFor(
        examSet: examSet,
        printHeader: header,
        variant: variant,
        questions: questions,
        images: images,
        l10n: request.l10n,
        fontSize: request.fontSize,
      );
      return ref.read(examPaperRendererProvider)(paper);
    });
