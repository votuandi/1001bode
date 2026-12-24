import 'dart:isolate';
import 'dart:math' show min;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../domain/formulas.dart';
import '../../domain/new_exam_set_defaults.dart';
import 'formula_image.dart';

/// Exam paper of one variant (US-20) as plain data: every string already
/// worded, every picture already read. It holds no Flutter object, so it can
/// be sent to the isolate that builds the PDF.
class ExamPaper {
  const ExamPaper({
    required this.headerLeft,
    required this.headerRight,
    required this.questions,
    required this.texts,
    this.fontSize = examPaperDefaultFontSize,
  });

  /// School column of the header (Sở, Trường, Tổ), top to bottom.
  final List<ExamPaperLine> headerLeft;

  /// Exam column of the header (kỳ kiểm tra, môn, năm học, thời gian); the
  /// page count line is added under it.
  final List<ExamPaperLine> headerRight;

  /// Questions in printed order, options in printed order.
  final List<ExamPaperQuestion> questions;
  final ExamPaperTexts texts;

  /// Body text size (pt), one of [examPaperFontSizes].
  final double fontSize;

  ExamPaper withFontSize(double size) => ExamPaper(
    headerLeft: headerLeft,
    headerRight: headerRight,
    questions: questions,
    texts: texts,
    fontSize: size,
  );
}

/// Sizes the teacher may pick (US-20); 12 by default. None is under 11 pt,
/// the smallest body text allowed on paper.
const examPaperFontSizes = <double>[11, 12, 13];
const examPaperDefaultFontSize = defaultExamPaperFontSize;

// Locked papers can predate TeX. A field that cannot be parsed is
// original prose, regardless of where the dollar signs occur. Authoring
// still rejects that field before shuffle.
List<String> _printParts(String text) =>
    validFormulas(text) ? formulaParts(text) : [text];

enum ExamPaperLineStyle { normal, bold, caption }

/// One header line, already worded.
class ExamPaperLine {
  const ExamPaperLine(this.text, [this.style = ExamPaperLineStyle.normal]);

  final String text;
  final ExamPaperLineStyle style;
}

class PassageTooLong implements Exception {
  const PassageTooLong();
}

/// Printed above the first question of a part of a "3 phần" paper (US-60).
class ExamPaperPartHeading {
  const ExamPaperPartHeading({required this.title, required this.instruction});

  /// "PHẦN II. Câu trắc nghiệm đúng sai."; bold.
  final String title;

  /// How to answer; goes on after [title].
  final String instruction;
}

class ExamPaperQuestion {
  const ExamPaperQuestion({
    required this.number,
    required this.content,
    this.heading,
    this.image,
    this.passage,
    this.statements = false,
    required this.options,
  });

  /// Printed number; counts from 1 again in each part.
  final int number;

  /// On the first question of a part only.
  final ExamPaperPartHeading? heading;
  final String content;
  final String? passage;

  /// JPEG or PNG bytes.
  final Uint8List? image;

  /// [options] are the statements a) b) c) d) of a Đúng/Sai question, one
  /// under the other, rather than A–D.
  final bool statements;

  /// Options or statements in printed order; none for a short answer.
  final List<ExamPaperOption> options;
}

class ExamPaperOption {
  const ExamPaperOption({required this.content, this.image});

  final String content;
  final Uint8List? image;
}

/// Wording of the fixed parts of the paper, from l10n.
class ExamPaperTexts {
  const ExamPaperTexts({
    required this.student,
    required this.variantCode,
    required this.pageCount,
    required this.footer,
    required this.questionLabel,
    required this.optionLabels,
    required this.statementLabels,
    required this.end,
  });

  /// "Họ tên: … SBD: …".
  final String student;

  /// "Mã đề 101".
  final String variantCode;

  /// "(Đề có 3 trang)".
  final String Function(int pages) pageCount;

  /// "Mã đề 101 – Trang 1/3".
  final String Function(int page, int pages) footer;

  /// "Câu 1.".
  final String Function(int number) questionLabel;

  /// "A.", "B.", "C.", "D.".
  final List<String> optionLabels;

  /// "a)", "b)", "c)", "d)".
  final List<String> statementLabels;

  /// "----- HẾT -----".
  final String end;
}

/// Font files embedded in the paper. The default font of `pdf` has no
/// Vietnamese marks; [math] supplies the symbols Be Vietnam Pro lacks
/// (∞, π, √, ∈, …).
class ExamPaperFonts {
  const ExamPaperFonts({
    required this.regular,
    required this.bold,
    required this.math,
  });

  static const regularAsset = 'assets/fonts/BeVietnamPro-Regular.ttf';
  static const boldAsset = 'assets/fonts/BeVietnamPro-SemiBold.ttf';
  static const mathAsset = 'assets/fonts/NotoSansMath-Regular.ttf';

  final ByteData regular;
  final ByteData bold;
  final ByteData math;

  static Future<ExamPaperFonts> load([AssetBundle? bundle]) async {
    final source = bundle ?? rootBundle;
    final (regular, bold, math) = await (
      source.load(regularAsset),
      source.load(boldAsset),
      source.load(mathAsset),
    ).wait;
    return ExamPaperFonts(regular: regular, bold: bold, math: math);
  }
}

/// Builds the paper in a background isolate so the screen keeps moving
/// (US-20).
Future<Uint8List> renderExamPaperInIsolate(
  ExamPaper paper,
  ExamPaperFonts fonts,
) async {
  final formulas = await prepareFormulas([paper]);
  return Isolate.run(() => buildExamPaperPdf(paper, fonts, formulas: formulas));
}

/// Flutter painting needs the main isolate. Reuse each bitmap across all
/// questions, permutations and copies of this export.
Future<FormulaImages> prepareFormulas(Iterable<ExamPaper> papers) async {
  final result = <(double, String), FormulaImage>{};
  for (final paper in papers) {
    for (final q in paper.questions) {
      for (final text in [q.content, ...q.options.map((o) => o.content)]) {
        if (!text.contains(r'$')) continue;
        final parts = _printParts(text);
        for (var i = 1; i < parts.length; i += 2) {
          final key = (paper.fontSize, parts[i]);
          result[key] ??= await rasterFormula(parts[i], paper.fontSize);
        }
      }
    }
  }
  return result;
}

/// Page margins (mm). Margins are never shrunk to fit more on a page.
abstract final class ExamPaperGeometry {
  static const double marginX = 15;
  static const double marginTop = 12;
  static const double marginBottom = 10;

  /// Widest a question picture may be, as a share of the text width.
  static const double imageWidthShare = 0.6;

  /// Tallest a question picture may be, as a share of the text height.
  static const double imageHeightShare = 0.4;

  /// Tallest an option picture may be (mm).
  static const double optionImageMaxHeight = 35;

  /// Space between option columns (mm).
  static const double optionGap = 4;
}

/// A4 exam paper of one variant: header, questions in the order of [paper],
/// "HẾT" after the last one, "Mã đề … – Trang x/y" at the foot of every page.
/// A question moves whole to the next page unless it is taller than a page.
Future<Uint8List> buildExamPaperPdf(
  ExamPaper paper,
  ExamPaperFonts fonts, {
  FormulaImages? formulas,
  @visibleForTesting bool compress = true,
}) async {
  final doc = pw.Document(compress: compress);
  addExamPaper(
    doc,
    paper,
    ExamPaperPdfFonts.of(fonts),
    formulas ?? await prepareFormulas([paper]),
  );
  return doc.save();
}

/// [ExamPaperFonts] parsed once, so several papers in one document (US-21)
/// embed each font a single time.
class ExamPaperPdfFonts {
  ExamPaperPdfFonts.of(ExamPaperFonts fonts)
    : regular = pw.Font.ttf(fonts.regular),
      bold = pw.Font.ttf(fonts.bold),
      math = pw.Font.ttf(fonts.math);

  final pw.Font regular;
  final pw.Font bold;
  final pw.Font math;
}

/// Lays [paper] out at the end of [doc] and returns how many pages it took.
int addExamPaper(
  pw.Document doc,
  ExamPaper paper,
  ExamPaperPdfFonts fonts,
  FormulaImages formulas,
) {
  final images = _Images(paper, formulas);
  pw.MultiPage page(int pages, {int firstPage = 0}) => _examPaperPage(
    paper: paper,
    regular: fonts.regular,
    bold: fonts.bold,
    math: fonts.math,
    images: images,
    pages: pages,
    firstPage: firstPage,
  );

  // "(Đề có N trang)" sits on page 1, so the count is learnt from trial
  // layouts. Its digits barely change the header, so a second layout keeps
  // the count; a third is there just in case.
  var pages = 1;
  for (var i = 0; i < 4; i++) {
    final trial = pw.Document()..addPage(page(pages));
    final counted = trial.document.pdfPageList.pages.length;
    if (counted == pages) break;
    pages = counted;
  }
  final before = doc.document.pdfPageList.pages.length;
  doc.addPage(page(pages, firstPage: before));
  return doc.document.pdfPageList.pages.length - before;
}

/// Pictures decoded once and reused by every layout pass.
class _Images {
  final FormulaImages formulas;
  _Images(ExamPaper paper, this.formulas)
    : questions = [
        for (final q in paper.questions)
          q.image == null ? null : pw.MemoryImage(q.image!),
      ],
      options = [
        for (final q in paper.questions)
          [
            for (final o in q.options)
              o.image == null ? null : pw.MemoryImage(o.image!),
          ],
      ];

  final List<pw.ImageProvider?> questions;
  final List<List<pw.ImageProvider?>> options;
}

pw.MultiPage _examPaperPage({
  required ExamPaper paper,
  required pw.Font regular,
  required pw.Font bold,
  required pw.Font math,
  required _Images images,
  required int pages,
  int firstPage = 0,
}) => pw.MultiPage(
  pageTheme: pw.PageTheme(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.fromLTRB(
      ExamPaperGeometry.marginX * PdfPageFormat.mm,
      ExamPaperGeometry.marginTop * PdfPageFormat.mm,
      ExamPaperGeometry.marginX * PdfPageFormat.mm,
      ExamPaperGeometry.marginBottom * PdfPageFormat.mm,
    ),
    theme:
        pw.ThemeData.withFont(
          base: regular,
          bold: bold,
          fontFallback: [math],
        ).copyWith(
          defaultTextStyle: pw.TextStyle(
            font: regular,
            fontBold: bold,
            fontFallback: [math],
            fontSize: paper.fontSize,
            lineSpacing: paper.fontSize * 0.25,
            color: PdfColors.black,
          ),
        ),
  ),
  maxPages: 200,
  // Page numbers count from the start of the document; a paper added after
  // others (US-21) numbers its own pages from 1.
  footer: (context) => _footer(paper, context.pageNumber - firstPage, pages),
  build: (context) => _ExamPaperBody(
    paper: paper,
    regular: regular,
    bold: bold,
    math: math,
    images: images,
    pages: pages,
    context: context,
  ).build(),
);

pw.Widget _footer(ExamPaper paper, int page, int pages) => pw.Container(
  alignment: pw.Alignment.center,
  margin: const pw.EdgeInsets.only(top: 3 * PdfPageFormat.mm),
  child: pw.Text(
    paper.texts.footer(page, pages),
    style: pw.TextStyle(fontSize: paper.fontSize - 2),
  ),
);

class _ExamPaperBody {
  _ExamPaperBody({
    required this.paper,
    required this.regular,
    required this.bold,
    required this.math,
    required this.images,
    required this.pages,
    required this.context,
  });

  final ExamPaper paper;
  final pw.Font regular;
  final pw.Font bold;
  final pw.Font math;
  final _Images images;
  final int pages;
  final pw.Context context;

  double get _size => paper.fontSize;
  double get _gap => _size * 0.5;

  double get _textWidth =>
      PdfPageFormat.a4.width - 2 * ExamPaperGeometry.marginX * PdfPageFormat.mm;

  double get _textHeight =>
      PdfPageFormat.a4.height -
      (ExamPaperGeometry.marginTop + ExamPaperGeometry.marginBottom) *
          PdfPageFormat.mm;

  List<pw.Widget> build() => [
    _header(),
    pw.SizedBox(height: _size),
    for (final (i, q) in paper.questions.indexed) ..._placed(i, q),
    pw.SizedBox(height: _gap),
    pw.Center(
      child: pw.Text(
        paper.texts.end,
        style: pw.TextStyle(font: bold, fontWeight: pw.FontWeight.bold),
      ),
    ),
  ];

  pw.Widget _header() {
    pw.Widget column(List<ExamPaperLine> lines) => pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.center,
      children: [
        for (final line in lines)
          pw.Text(
            line.text,
            textAlign: pw.TextAlign.center,
            style: _lineStyle(line.style),
          ),
      ],
    );

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(child: column(paper.headerLeft)),
            pw.SizedBox(width: _size),
            pw.Expanded(
              child: column([
                ...paper.headerRight,
                ExamPaperLine(
                  paper.texts.pageCount(pages),
                  ExamPaperLineStyle.caption,
                ),
              ]),
            ),
          ],
        ),
        pw.SizedBox(height: _size),
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            pw.Expanded(child: pw.Text(paper.texts.student)),
            pw.SizedBox(width: _size),
            pw.Container(
              padding: pw.EdgeInsets.symmetric(
                horizontal: _size * 0.6,
                vertical: _size * 0.25,
              ),
              decoration: pw.BoxDecoration(border: pw.Border.all(width: 0.8)),
              child: pw.Text(
                paper.texts.variantCode,
                style: pw.TextStyle(font: bold, fontWeight: pw.FontWeight.bold),
              ),
            ),
          ],
        ),
        pw.SizedBox(height: _size * 0.5),
        pw.Divider(thickness: 0.6, height: 1),
      ],
    );
  }

  pw.TextStyle _lineStyle(ExamPaperLineStyle style) => switch (style) {
    ExamPaperLineStyle.normal => const pw.TextStyle(),
    ExamPaperLineStyle.bold => pw.TextStyle(
      font: bold,
      fontWeight: pw.FontWeight.bold,
    ),
    ExamPaperLineStyle.caption => pw.TextStyle(fontSize: _size - 1),
  };

  /// Height (pt) left for questions on a page: the text area less the
  /// footer.
  late final double _bodyHeight = () {
    final footer = _footer(paper, pages, pages)
      ..layout(context, pw.BoxConstraints(maxWidth: _textWidth));
    return _textHeight - footer.box!.height;
  }();

  /// Question [index] as page children. A question that fits on a page is
  /// one block that moves whole to the next page when it does not fit what
  /// is left; only one taller than a page is laid out part by part so it can
  /// continue on the next page (US-20-AC4).
  List<pw.Widget> _placed(int index, ExamPaperQuestion q) {
    if (_height(_question(index, q)) <= _bodyHeight) {
      return [
        pw.Inseparable(
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: _question(index, q),
          ),
        ),
      ];
    }
    // Never produce a dangling passage, even for an oversized block.
    if (q.passage != null) throw const PassageTooLong();
    return [
      // Nor a part heading alone at the foot of a page (US-60-AC2): it needs
      // room for the start of its question too.
      if (q.heading case final heading?)
        pw.NewPage(
          freeSpace: min(
            _height([..._heading(heading), _stem(q)]),
            _height(_heading(heading)) + _bodyHeight / 2,
          ),
        ),
      ..._question(index, q, span: true),
    ];
  }

  double _height(List<pw.Widget> widgets) {
    final column = pw.Column(children: widgets)
      ..layout(context, pw.BoxConstraints(maxWidth: _textWidth));
    return column.box!.height;
  }

  pw.TextStyle get _boldStyle =>
      pw.TextStyle(font: bold, fontWeight: pw.FontWeight.bold);

  List<pw.Widget> _heading(ExamPaperPartHeading heading) => [
    pw.SizedBox(height: _gap),
    pw.RichText(
      text: pw.TextSpan(
        children: [
          pw.TextSpan(text: '${heading.title} ', style: _boldStyle),
          pw.TextSpan(text: heading.instruction),
        ],
      ),
    ),
    pw.SizedBox(height: _gap),
  ];

  /// "Câu 1. " and the text of [q].
  pw.Widget _stem(ExamPaperQuestion q, {bool span = false}) => pw.RichText(
    overflow: span ? pw.TextOverflow.span : pw.TextOverflow.clip,
    text: pw.TextSpan(
      children: [
        pw.TextSpan(
          text: '${paper.texts.questionLabel(q.number)} ',
          style: _boldStyle,
        ),
        ..._spans(
          q.content,
          _textWidth,
          _textHeight * ExamPaperGeometry.imageHeightShare,
        ),
      ],
    ),
  );

  /// Parts of question [index], top to bottom. With [span] the text may
  /// break across pages.
  List<pw.Widget> _question(
    int index,
    ExamPaperQuestion q, {
    bool span = false,
  }) {
    final image = images.questions[index];
    return [
      if (q.heading case final heading?) ..._heading(heading),
      if (q.passage case final passage?) ...[
        pw.Text(passage),
        pw.SizedBox(height: _gap / 2),
      ],
      _stem(q, span: span),
      if (image != null) ...[
        pw.SizedBox(height: _gap / 2),
        pw.Center(
          child: pw.ConstrainedBox(
            constraints: pw.BoxConstraints(
              maxWidth: _textWidth * ExamPaperGeometry.imageWidthShare,
              maxHeight: _textHeight * ExamPaperGeometry.imageHeightShare,
            ),
            child: pw.Image(image, fit: pw.BoxFit.contain),
          ),
        ),
      ],
      pw.SizedBox(height: _gap / 2),
      ..._options(index, q),
      pw.SizedBox(height: _gap),
    ];
  }

  double _width(String text) => _printParts(text).indexed.fold(
    0.0,
    (width, part) =>
        width +
        (part.$1.isEven
            ? _measure([part.$2], regular).single
            : images.formulas[(_size, part.$2)]!.width),
  );

  List<pw.InlineSpan> _spans(String text, double available, double maxHeight) =>
      [
        for (final (index, part) in _printParts(text).indexed)
          if (index.isEven)
            pw.TextSpan(text: part)
          else
            _formula(images.formulas[(_size, part)]!, available, maxHeight),
      ];

  pw.WidgetSpan _formula(
    FormulaImage image,
    double available,
    double maxHeight,
  ) {
    final scale = min(
      1.0,
      min(available / image.width, maxHeight / image.height),
    );
    return pw.WidgetSpan(
      baseline: -image.descent * scale,
      child: pw.Image(
        pw.MemoryImage(image.png),
        width: image.width * scale,
        height: image.height * scale,
      ),
    );
  }

  /// One row per line of options.
  List<pw.Widget> _options(int index, ExamPaperQuestion q) {
    final labels = q.statements
        ? paper.texts.statementLabels
        : paper.texts.optionLabels;
    final labelWidth =
        _measure([for (final l in labels) l], bold).fold(0.0, _max) +
        _size * 0.4;
    final measures = [
      for (final o in q.options)
        OptionMeasure(
          width: labelWidth + _width(o.content),
          multiline: o.content.contains('\n'),
          hasImage: o.image != null,
        ),
    ];
    final gap = ExamPaperGeometry.optionGap * PdfPageFormat.mm;
    final columns = q.statements
        ? 1
        : optionColumns(measures, available: _textWidth, gap: gap);
    final cellWidth = (_textWidth - gap * (columns - 1)) / columns;

    pw.Widget cell(int k, ExamPaperOption o) {
      final image = images.options[index][k];
      return pw.SizedBox(
        width: cellWidth,
        child: pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.SizedBox(
              width: labelWidth,
              child: pw.Text(
                labels[k],
                style: pw.TextStyle(font: bold, fontWeight: pw.FontWeight.bold),
              ),
            ),
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  if (o.content.isNotEmpty)
                    if (o.content.contains(r'$'))
                      pw.RichText(
                        text: pw.TextSpan(
                          children: _spans(
                            o.content,
                            cellWidth - labelWidth,
                            ExamPaperGeometry.optionImageMaxHeight *
                                PdfPageFormat.mm,
                          ),
                        ),
                      )
                    else
                      pw.Text(o.content),
                  if (image != null)
                    pw.ConstrainedBox(
                      constraints: pw.BoxConstraints(
                        maxWidth: cellWidth - labelWidth,
                        maxHeight:
                            ExamPaperGeometry.optionImageMaxHeight *
                            PdfPageFormat.mm,
                      ),
                      child: pw.Image(image, fit: pw.BoxFit.contain),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    final cells = [for (final (k, o) in q.options.indexed) cell(k, o)];
    return [
      for (var row = 0; row < cells.length; row += columns)
        pw.Padding(
          padding: pw.EdgeInsets.only(bottom: _size * 0.2),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              for (var c = row; c < row + columns && c < cells.length; c++)
                if (c == row)
                  cells[c]
                else ...[
                  pw.SizedBox(width: gap),
                  cells[c],
                ],
            ],
          ),
        ),
    ];
  }

  /// Single-line width (pt) of each string at the body size; a symbol the
  /// main font lacks is measured in the fallback font.
  List<double> _measure(List<String> texts, pw.Font font) {
    final main = font.getFont(context);
    final fallback = math.getFont(context);
    return [
      for (final text in texts)
        text.runes.fold(0.0, (width, rune) {
              final f = main.isRuneSupported(rune) ? main : fallback;
              return width +
                  f.stringMetrics(String.fromCharCode(rune)).advanceWidth;
            }) *
            _size,
    ];
  }

  static double _max(double a, double b) => a > b ? a : b;
}

/// What decides how many columns the options of a question take.
class OptionMeasure {
  const OptionMeasure({
    required this.width,
    this.multiline = false,
    this.hasImage = false,
  });

  /// Width (pt) of "A. " plus the option on one line.
  final double width;
  final bool multiline;
  final bool hasImage;
}

/// 4 columns when every option fits a quarter of the line, 2 when every one
/// fits half, else 1 (US-20). An option with a picture takes at least half a
/// line; one written on several lines takes a whole line.
int optionColumns(
  List<OptionMeasure> options, {
  required double available,
  required double gap,
}) {
  double cell(int columns) => (available - gap * (columns - 1)) / columns;
  if (options.any((o) => o.multiline)) return 1;
  if (options.every((o) => !o.hasImage && o.width <= cell(4))) return 4;
  if (options.every((o) => o.width <= cell(2))) return 2;
  return 1;
}
