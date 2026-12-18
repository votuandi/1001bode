import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/variant_preview.dart';

/// Pages of the shared answer-table image (US-18-AC3): A4 at [dpi], text
/// sized in points so it stays readable when the PNG is printed on A4.
///
/// Up to [maxPortraitCodes] codes fit a portrait page; more turn the page to
/// landscape so a column never gets narrower than [minColumnMm]. Questions
/// that do not fit one page are spread evenly over several.
class AnswerTableImageLayout {
  AnswerTableImageLayout._({
    required this.landscape,
    required this.pages,
    required this.columnWidth,
  });

  factory AnswerTableImageLayout.plan({
    required int questionCount,
    required int codeCount,
  }) {
    if (questionCount < 1 || codeCount < 1) {
      throw ArgumentError('An answer table needs questions and codes');
    }
    final landscape = codeCount > maxPortraitCodes;
    final width = landscape ? a4LongPx : a4ShortPx;
    final height = landscape ? a4ShortPx : a4LongPx;
    final tableWidth = width - 2 * marginPx - questionColumnPx;
    final columnWidth = math.min(maxColumnPx, tableWidth / codeCount);
    final tableHeight = height - 2 * marginPx - headerPx - footerPx;
    // One row is the header of the table.
    final maxRows = (tableHeight / rowPx).floor() - 1;
    final pageCount = (questionCount / maxRows).ceil();
    final perPage = (questionCount / pageCount).ceil();
    return AnswerTableImageLayout._(
      landscape: landscape,
      columnWidth: columnWidth,
      pages: [
        for (var start = 0; start < questionCount; start += perPage)
          (start: start, end: math.min(start + perPage, questionCount)),
      ],
    );
  }

  /// Resolution of the PNG.
  static const dpi = 200;

  static double mm(double value) => value / 25.4 * dpi;
  static double pt(double value) => value / 72 * dpi;

  static final a4ShortPx = mm(210).roundToDouble();
  static final a4LongPx = mm(297).roundToDouble();
  static final marginPx = mm(15);
  static final headerPx = mm(16);
  static final footerPx = mm(8);
  static final rowPx = mm(7);
  static final questionColumnPx = mm(16);
  static final maxColumnPx = mm(24);
  static const minColumnMm = 8.0;
  static const maxPortraitCodes = 12;

  /// Answer letters and code headers; at least 10 pt on paper.
  static final letterPx = pt(14);
  static final headerTextPx = pt(11);
  static final titlePx = pt(15);
  static final smallPx = pt(10);

  final bool landscape;

  /// Rows of each page: printed questions `start` ≤ i < `end` (0-based).
  final List<({int start, int end})> pages;

  /// Width of one code column, in pixels.
  final double columnWidth;

  double get widthPx => landscape ? a4LongPx : a4ShortPx;
  double get heightPx => landscape ? a4ShortPx : a4LongPx;
}

/// Text drawn on the image; the screen passes localized strings.
class AnswerTableImageLabels {
  const AnswerTableImageLabels({
    required this.title,
    required this.subtitle,
    required this.questionHeader,
    required this.page,
  });

  /// "Bảng đáp án – <tên bộ đề>".
  final String title;
  final String subtitle;

  /// Header of the question column ("Câu").
  final String questionHeader;

  /// "Trang 1/2" for page index and count.
  final String Function(int page, int total) page;
}

/// PNG pages of [table], one per [AnswerTableImageLayout.pages].
Future<List<Uint8List>> renderAnswerTablePngs(
  AnswerTable table,
  AnswerTableImageLabels labels, {
  BodeColorTokens colors = BodeColorTokens.light,
}) async {
  final layout = AnswerTableImageLayout.plan(
    questionCount: table.questionCount,
    codeCount: table.codes.length,
  );
  final pngs = <Uint8List>[];
  for (final (index, rows) in layout.pages.indexed) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    _paintPage(
      canvas,
      table,
      layout,
      rows,
      labels,
      colors,
      index,
      layout.pages.length,
    );
    final picture = recorder.endRecording();
    final image = await picture.toImage(
      layout.widthPx.toInt(),
      layout.heightPx.toInt(),
    );
    picture.dispose();
    try {
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) throw StateError('Could not encode the answer table');
      pngs.add(data.buffer.asUint8List());
    } finally {
      image.dispose();
    }
  }
  return pngs;
}

void _paintPage(
  Canvas canvas,
  AnswerTable table,
  AnswerTableImageLayout layout,
  ({int start, int end}) rows,
  AnswerTableImageLabels labels,
  BodeColorTokens colors,
  int pageIndex,
  int pageCount,
) {
  final width = layout.widthPx;
  final height = layout.heightPx;
  final margin = AnswerTableImageLayout.marginPx;
  canvas.drawRect(
    Rect.fromLTWH(0, 0, width, height),
    Paint()..color = colors.surface,
  );

  void text(
    String value,
    Offset at, {
    required double size,
    FontWeight weight = FontWeight.w400,
    Color? color,
    double? centerIn,
    double? maxWidth,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: value,
        style: TextStyle(
          fontFamily: bodeFontFamily,
          fontSize: size,
          fontWeight: weight,
          color: color ?? colors.text,
          height: 1.2,
        ),
      ),
      textDirection: TextDirection.ltr,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: maxWidth ?? centerIn ?? width - 2 * margin);
    final dx = centerIn == null ? 0.0 : (centerIn - painter.width) / 2;
    painter.paint(canvas, at + Offset(dx, -painter.height / 2));
    painter.dispose();
  }

  // Title block.
  text(
    labels.title,
    Offset(margin, margin + AnswerTableImageLayout.titlePx * 0.6),
    size: AnswerTableImageLayout.titlePx,
    weight: FontWeight.w700,
  );
  text(
    labels.subtitle,
    Offset(margin, margin + AnswerTableImageLayout.headerPx * 0.75),
    size: AnswerTableImageLayout.smallPx,
    color: colors.textMuted,
  );

  // Table.
  final top = margin + AnswerTableImageLayout.headerPx;
  final rowH = AnswerTableImageLayout.rowPx;
  final qCol = AnswerTableImageLayout.questionColumnPx;
  final colW = layout.columnWidth;
  final tableW = qCol + colW * table.codes.length;
  final rowCount = rows.end - rows.start + 1;
  final grid = Paint()
    ..color = colors.text
    ..strokeWidth = AnswerTableImageLayout.mm(0.25)
    ..style = PaintingStyle.stroke;

  canvas.drawRect(
    Rect.fromLTWH(margin, top, tableW, rowH),
    Paint()..color = colors.primaryTint,
  );
  text(
    labels.questionHeader,
    Offset(margin, top + rowH / 2),
    size: AnswerTableImageLayout.headerTextPx,
    weight: FontWeight.w700,
    centerIn: qCol,
  );
  for (final (c, code) in table.codes.indexed) {
    text(
      '$code',
      Offset(margin + qCol + c * colW, top + rowH / 2),
      size: AnswerTableImageLayout.headerTextPx,
      weight: FontWeight.w700,
      color: colors.primary,
      centerIn: colW,
    );
  }
  for (var r = rows.start; r < rows.end; r++) {
    final y = top + (r - rows.start + 1) * rowH + rowH / 2;
    text(
      '${r + 1}',
      Offset(margin, y),
      size: AnswerTableImageLayout.headerTextPx,
      weight: FontWeight.w600,
      centerIn: qCol,
    );
    for (var c = 0; c < table.codes.length; c++) {
      text(
        table.letter(r, c),
        Offset(margin + qCol + c * colW, y),
        size: AnswerTableImageLayout.letterPx,
        weight: FontWeight.w700,
        centerIn: colW,
      );
    }
  }

  // Grid lines: every row, every column, thicker under the header and
  // after the question column.
  for (var i = 0; i <= rowCount; i++) {
    final y = top + i * rowH;
    canvas.drawLine(Offset(margin, y), Offset(margin + tableW, y), grid);
  }
  final bottom = top + rowCount * rowH;
  canvas.drawLine(Offset(margin, top), Offset(margin, bottom), grid);
  for (var c = 0; c <= table.codes.length; c++) {
    final x = margin + qCol + c * colW;
    canvas.drawLine(Offset(x, top), Offset(x, bottom), grid);
  }
  final thick = Paint()
    ..color = colors.text
    ..strokeWidth = AnswerTableImageLayout.mm(0.6);
  canvas
    ..drawLine(
      Offset(margin, top + rowH),
      Offset(margin + tableW, top + rowH),
      thick,
    )
    ..drawLine(
      Offset(margin + qCol, top),
      Offset(margin + qCol, bottom),
      thick,
    );

  if (pageCount > 1) {
    text(
      labels.page(pageIndex + 1, pageCount),
      Offset(margin, height - margin - AnswerTableImageLayout.footerPx / 2),
      size: AnswerTableImageLayout.smallPx,
      color: colors.textMuted,
    );
  }
}
