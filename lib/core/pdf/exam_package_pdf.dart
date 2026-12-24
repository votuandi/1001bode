import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../sheet_layout/sheet_layout.dart';
import 'answer_key_pdf.dart';
import 'answer_sheet_pdf.dart';
import 'exam_paper_pdf.dart';
import 'formula_image.dart';

export 'answer_key_pdf.dart' show AnswerKeyDoc, AnswerKeySection;

/// The ways of exporting a locked exam set (US-21, S12).
enum ExamPackageKind {
  /// One file per variant: its exam paper and one answer sheet.
  perVariant,

  /// One file for the printer: every variant repeated [ExamPackageRequest.copies]
  /// times, optionally interleaved (101, 102, 103, 101, 102…).
  combined,

  /// One file with the answer sheet of every variant, for an exam that is
  /// projected or already printed.
  sheetsOnly,
  shared,
}

/// One variant to export, worded and read in the main isolate.
class PackageVariant {
  const PackageVariant({required this.code, required this.sheet, this.paper});

  final int code;

  /// Exam paper; null when only answer sheets are exported.
  final ExamPaper? paper;

  /// QR of the variant's answer sheet; the sheet is drawn from the
  /// `SheetLayout` of the same question counts (AGENTS.md rule 1).
  final SheetQrPayload sheet;
}

/// File names of a package, "KiemTra15Phut_Toan_Lop10_ma101.pdf".
class ExamPackageNames {
  const ExamPackageNames(this.stem);

  final String stem;

  String variant(int code) => '${stem}_ma$code.pdf';
  String get combined => '${stem}_gop_in.pdf';
  String get sheets => '${stem}_phieu_tra_loi.pdf';
  String get answerKey => '${stem}_dap_an.pdf';
}

/// Everything the background isolate needs to build a package.
class ExamPackageRequest {
  const ExamPackageRequest({
    required this.kind,
    required this.variants,
    required this.sheetTexts,
    required this.names,
    this.copies = 1,
    this.interleave = false,
    this.answerKey,
  }) : assert(copies >= 1);

  final ExamPackageKind kind;

  /// Variants in the order the teacher sees them (by code).
  final List<PackageVariant> variants;

  /// Copies of every variant in a [ExamPackageKind.combined] file.
  final int copies;

  /// 101, 102, 103, 101, 102… instead of 101, 101…, 102, 102….
  final bool interleave;
  final AnswerSheetTexts sheetTexts;
  final ExamPackageNames names;

  /// The teacher's answer key; no answer-key file when null.
  final AnswerKeyDoc? answerKey;
}

enum ExportedPdfKind { variant, combined, sheets, answerKey }

/// One page of a student file, in printed order.
@immutable
class PackagePage {
  const PackagePage.exam(this.code, this.index) : qr = null;
  const PackagePage.sheet(this.code, String this.qr) : index = 0;

  final int? code;

  /// Page of the exam paper (0-based); 0 for a sheet.
  final int index;

  /// QR text printed on the answer sheet; null on an exam page.
  final String? qr;

  bool get isSheet => qr != null;

  @override
  bool operator ==(Object other) =>
      other is PackagePage &&
      other.code == code &&
      other.index == index &&
      other.qr == qr;

  @override
  int get hashCode => Object.hash(code, index, qr);

  @override
  String toString() => isSheet ? 'sheet($code)' : 'exam($code#$index)';
}

/// One built file.
class ExportedPdf {
  const ExportedPdf({
    required this.kind,
    required this.fileName,
    required this.bytes,
    required this.pageCount,
    required this.codes,
    this.copies = 1,
    this.pages = const [],
  });

  final ExportedPdfKind kind;
  final String fileName;
  final Uint8List bytes;
  final int pageCount;

  /// Variants in the file.
  final List<int> codes;

  /// Copies of each variant.
  final int copies;

  /// What every page shows, in order; empty for the answer key.
  final List<PackagePage> pages;
}

/// Order in which the variants of a combined file are printed: each code
/// [copies] times, either 101, 102, 103, 101, 102… ([interleave]) or
/// 101, 101…, 102, 102….
List<int> packageCodeOrder(
  List<int> codes, {
  required int copies,
  required bool interleave,
}) => interleave
    ? [for (var copy = 0; copy < copies; copy++) ...codes]
    : [
        for (final code in codes)
          for (var copy = 0; copy < copies; copy++) code,
      ];

/// Builds the package in a background isolate so the screen keeps moving;
/// [onProgress] hears (variants done, variants in all).
Future<List<ExportedPdf>> buildExamPackageInIsolate(
  ExamPackageRequest request,
  ExamPaperFonts fonts, {
  void Function(int done, int total)? onProgress,
}) async {
  final port = ReceivePort();
  port.listen((message) {
    if (message case (final int done, final int total)) {
      onProgress?.call(done, total);
    }
  });
  try {
    return await _buildInIsolate(
      request,
      fonts,
      port.sendPort,
      await _formulas(request),
    );
  } finally {
    port.close();
  }
}

/// Kept apart from [buildExamPackageInIsolate] so the closure sent to the
/// isolate captures only these arguments, never [onProgress] (which may
/// hold a screen's state and cannot cross isolates).
Future<List<ExportedPdf>> _buildInIsolate(
  ExamPackageRequest request,
  ExamPaperFonts fonts,
  SendPort progress,
  FormulaImages formulas,
) => Isolate.run(
  () => buildExamPackage(
    request,
    fonts,
    formulas: formulas,
    onProgress: (done, total) => progress.send((done, total)),
  ),
);

/// Builds every file of [request]: the student file(s), then the answer key.
///
/// In a combined file each variant is laid out once; later copies reuse the
/// same page content, so 6 codes × 10 copies costs about as much as 6 codes
/// and the file stays small (US-21-AC3).
Future<List<ExportedPdf>> buildExamPackage(
  ExamPackageRequest request,
  ExamPaperFonts fonts, {
  void Function(int done, int total)? onProgress,
  FormulaImages? formulas,
  @visibleForTesting bool compress = true,
}) async {
  if (request.variants.isEmpty) {
    throw ArgumentError('No variant to export');
  }
  final pictures = formulas ?? await _formulas(request);
  final pdfFonts = ExamPaperPdfFonts.of(fonts);
  final sheetFonts = AnswerSheetFonts(
    regular: pdfFonts.regular,
    bold: pdfFonts.bold,
  );
  final total = request.variants.length;
  final codes = [for (final v in request.variants) v.code];
  final files = <ExportedPdf>[];

  /// Adds [v]'s pages to [doc]; returns them and what each shows.
  (List<PdfPage>, List<PackagePage>) addVariant(
    pw.Document doc,
    PackageVariant v, {
    bool withPaper = true,
  }) {
    final list = doc.document.pdfPageList.pages;
    final start = list.length;
    final paper = v.paper;
    final shown = <PackagePage>[];
    if (withPaper) {
      if (paper == null) {
        throw ArgumentError('Variant ${v.code} has no exam paper');
      }
      final count = addExamPaper(doc, paper, pdfFonts, pictures);
      shown.addAll([
        for (var i = 0; i < count; i++) PackagePage.exam(v.code, i),
      ]);
    }
    if (v.sheet.variantCode != '${v.code}') {
      throw ArgumentError('Sheet of ${v.code} reads ${v.sheet.variantCode}');
    }
    doc.addPage(
      answerSheetPage(
        layout: _layoutOf(v.sheet),
        payload: v.sheet,
        texts: request.sheetTexts,
        fonts: sheetFonts,
      ),
    );
    shown.add(PackagePage.sheet(v.code, v.sheet.encode()));
    return (list.sublist(start), shown);
  }

  switch (request.kind) {
    case ExamPackageKind.perVariant:
      for (final (i, v) in request.variants.indexed) {
        final doc = pw.Document(compress: compress);
        final (_, shown) = addVariant(doc, v);
        files.add(
          ExportedPdf(
            kind: ExportedPdfKind.variant,
            fileName: request.names.variant(v.code),
            bytes: await doc.save(),
            pageCount: shown.length,
            codes: [v.code],
            pages: shown,
          ),
        );
        onProgress?.call(i + 1, total);
      }

    case ExamPackageKind.shared:
      final doc = pw.Document(compress: compress);
      final base = request.variants.first.sheet;
      if (request.variants.any(
        (v) =>
            v.sheet.shortId != base.shortId ||
            v.sheet.questionCount != base.questionCount ||
            v.sheet.partCounts != base.partCounts,
      )) {
        throw ArgumentError('Inconsistent shared sheets');
      }
      final payload = switch (base.partCounts) {
        null => SheetQrPayload(
          shortId: base.shortId,
          variantCode: '',
          questionCount: base.questionCount,
        ),
        final counts => SheetQrPayload.threeParts(
          shortId: base.shortId,
          variantCode: '',
          partCounts: counts,
        ),
      };
      doc.addPage(
        answerSheetPage(
          layout: _layoutOf(payload),
          payload: payload,
          texts: request.sheetTexts,
          fonts: sheetFonts,
        ),
      );
      final pages = doc.document.pdfPageList.pages;
      for (var i = 1; i < request.copies; i++) {
        // PdfPage registers itself with the document.
        _PageCopy(doc.document, pages.first);
      }
      files.add(
        ExportedPdf(
          kind: ExportedPdfKind.sheets,
          fileName: '${request.names.stem}_phieu_trong.pdf',
          bytes: await doc.save(),
          pageCount: request.copies,
          codes: const [],
          copies: request.copies,
          pages: List.filled(
            request.copies,
            PackagePage.sheet(null, payload.encode()),
          ),
        ),
      );
      onProgress?.call(total, total);

    case ExamPackageKind.sheetsOnly:
      final doc = pw.Document(compress: compress);
      final shown = <PackagePage>[];
      for (final (i, v) in request.variants.indexed) {
        shown.addAll(addVariant(doc, v, withPaper: false).$2);
        onProgress?.call(i + 1, total);
      }
      files.add(
        ExportedPdf(
          kind: ExportedPdfKind.sheets,
          fileName: request.names.sheets,
          bytes: await doc.save(),
          pageCount: shown.length,
          codes: codes,
          pages: shown,
        ),
      );

    case ExamPackageKind.combined:
      final doc = pw.Document(compress: compress);
      final pageList = doc.document.pdfPageList.pages;
      final laid = <int, (List<PdfPage>, List<PackagePage>)>{};
      for (final (i, v) in request.variants.indexed) {
        laid[v.code] = addVariant(doc, v);
        onProgress?.call(i + 1, total);
      }
      final ordered = <PdfPage>[];
      final shown = <PackagePage>[];
      final placed = <int>{};
      for (final code in packageCodeOrder(
        codes,
        copies: request.copies,
        interleave: request.interleave,
      )) {
        final (pages, what) = laid[code]!;
        ordered.addAll(
          placed.add(code)
              ? pages
              : [for (final p in pages) _PageCopy(doc.document, p)],
        );
        shown.addAll(what);
      }
      pageList
        ..clear()
        ..addAll(ordered);
      files.add(
        ExportedPdf(
          kind: ExportedPdfKind.combined,
          fileName: request.names.combined,
          bytes: await doc.save(),
          pageCount: ordered.length,
          codes: codes,
          copies: request.copies,
          pages: shown,
        ),
      );
  }

  final key = request.answerKey;
  if (key != null && request.kind != ExamPackageKind.shared) {
    final (bytes, pages) = await buildAnswerKeyPdf(
      key,
      pdfFonts,
      compress: compress,
    );
    files.add(
      ExportedPdf(
        kind: ExportedPdfKind.answerKey,
        fileName: request.names.answerKey,
        bytes: bytes,
        pageCount: pages,
        codes: key.codes,
      ),
    );
  }
  return files;
}

/// Layout of the sheet [payload] is printed on: v2 for a "3 phần" set.
SheetLayout _layoutOf(SheetQrPayload payload) => switch (payload.partCounts) {
  null => layoutFor(questionCount: payload.questionCount),
  final counts => layoutForParts(counts),
};

/// A later copy of [source]: a page of its own that draws the content
/// stream and resources of [source], so the copy is not laid out again.
///
/// [source] is created first, so the document prepares it first and its
/// `/Contents` and `/Resources` are ready when the copy reads them.
class _PageCopy extends PdfPage {
  _PageCopy(super.pdfDocument, this.source)
    : super(pageFormat: source.pageFormat);

  final PdfPage source;

  @override
  void prepare() {
    super.prepare();
    for (final key in const ['/Contents', '/Resources', '/Group']) {
      final value = source.params[key];
      if (value != null) params[key] = value;
    }
    if (!params.containsKey('/Contents')) {
      // Never print a blank page in place of an exam (AGENTS.md rule 2).
      throw StateError('Copied page has no content');
    }
  }
}

Future<FormulaImages> _formulas(ExamPackageRequest request) => prepareFormulas(
  request.variants.map((v) => v.paper).whereType<ExamPaper>(),
);
