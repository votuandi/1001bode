import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/exam_parts.dart' show SheetPart;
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
    final tableWidth = width - 2 * marginPx - questionColumnPx;
    final columnWidth = math.min(maxColumnPx, tableWidth / codeCount);
    final pageCount = (questionCount / maxRows(codeCount)).ceil();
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

  /// Most rows a page of [codeCount] codes holds under the table header.
  static int maxRows(int codeCount) {
    final height = codeCount > maxPortraitCodes ? a4ShortPx : a4LongPx;
    final tableHeight = height - 2 * marginPx - headerPx - footerPx;
    return (tableHeight / rowPx).floor() - 1;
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
    this.part = _noPart,
    this.cell = _letterOnly,
  });

  static String _noPart(SheetPart part) =>
      throw UnsupportedError('Labels without part names');
  static String _letterOnly(AnswerCell cell) => switch (cell) {
    LetterCell(:final letter) => letter,
    _ => throw UnsupportedError('Labels for letters only'),
  };

  /// "Bảng đáp án – `tên bộ đề`".
  final String title;
  final String subtitle;

  /// Header of the question column ("Câu").
  final String questionHeader;

  /// "Trang 1/2" for page index and count.
  final String Function(int page, int total) page;

  /// "Phần II" above the rows of a part; needed for a "3 phần" set, as is
  /// [cell].
  final String Function(SheetPart part) part;

  /// Text of an answer.
  final String Function(AnswerCell cell) cell;
}

/// Codes on one page of a "3 phần" table: "Đ S Đ S" and "0,5 / 0,50" need
/// wider columns than a letter, so more codes go to more pages.
const partCodesPerPage = 8;

/// A row of the image; the heading of [section] when [row] is null.
typedef _Row = ({AnswerTableSection section, int? row});

/// PNG pages of [table], one per [AnswerTableImageLayout.pages]; those of a
/// "3 phần" set for every [partCodesPerPage] codes in turn.
Future<List<Uint8List>> renderAnswerTablePngs(
  AnswerTable table,
  AnswerTableImageLabels labels, {
  BodeColorTokens colors = BodeColorTokens.light,
}) async {
  final total = table.codes.length;
  final perPage = table.hasParts ? partCodesPerPage : math.max(1, total);
  final pages = [
    for (var c = 0; c < total; c += perPage)
      ..._pagesOf(table.columns(c, math.min(c + perPage, total))),
  ];
  final pngs = <Uint8List>[];
  for (final (index, page) in pages.indexed) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    _paintPage(
      canvas,
      page.table,
      page.layout,
      page.rows,
      labels,
      colors,
      index,
      pages.length,
    );
    final picture = recorder.endRecording();
    final image = await picture.toImage(
      page.layout.widthPx.toInt(),
      page.layout.heightPx.toInt(),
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

Iterable<({AnswerTable table, AnswerTableImageLayout layout, List<_Row> rows})>
_pagesOf(AnswerTable table) {
  final codes = table.codes.length;
  if (!table.hasParts) {
    final [section] = table.sections;
    final layout = AnswerTableImageLayout.plan(
      questionCount: section.questionCount,
      codeCount: codes,
    );
    return [
      for (final (:start, :end) in layout.pages)
        (
          table: table,
          layout: layout,
          rows: [for (var r = start; r < end; r++) (section: section, row: r)],
        ),
    ];
  }
  // As few pages as possible, then as even as they get.
  var perPage = AnswerTableImageLayout.maxRows(codes);
  var pages = _partPages(table, perPage);
  while (perPage > 2) {
    final evener = _partPages(table, --perPage);
    if (evener.length > pages.length) break;
    pages = evener;
  }
  final layout = AnswerTableImageLayout.plan(
    questionCount: table.questionCount,
    codeCount: codes,
  );
  return [for (final rows in pages) (table: table, layout: layout, rows: rows)];
}

/// Rows of a "3 phần" [table], at most [perPage] to a page. Numbers start
/// over in each part, so a page that goes on with a part repeats its heading,
/// and a heading is never the last row of a page.
List<List<_Row>> _partPages(AnswerTable table, int perPage) {
  final pages = <List<_Row>>[[]];
  for (final section in table.sections) {
    final _Row heading = (section: section, row: null);
    if (pages.last.length + 2 > perPage) pages.add([]);
    pages.last.add(heading);
    for (var r = 0; r < section.questionCount; r++) {
      if (pages.last.length == perPage) pages.add([heading]);
      pages.last.add((section: section, row: r));
    }
  }
  return pages;
}

void _paintPage(
  Canvas canvas,
  AnswerTable table,
  AnswerTableImageLayout layout,
  List<_Row> rows,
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
    bool shrink = false,
  }) {
    TextPainter painterAt(double size) => TextPainter(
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
      ellipsis: shrink ? null : '…',
    );
    var painter = painterAt(size);
    final room = centerIn ?? width - 2 * margin;
    if (shrink) {
      // An answer is never cut short: a long one is written smaller.
      painter.layout();
      final fit = (room - AnswerTableImageLayout.mm(1)) / painter.width;
      if (fit < 1) {
        painter.dispose();
        painter = painterAt(size * fit);
      }
    }
    painter.layout(maxWidth: shrink ? double.infinity : room);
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
  final rowCount = rows.length + 1;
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
  for (final (i, (:section, :row)) in rows.indexed) {
    final y = top + (i + 1) * rowH + rowH / 2;
    if (row == null) {
      canvas.drawRect(
        Rect.fromLTWH(margin, y - rowH / 2, tableW, rowH),
        Paint()..color = colors.primaryTint,
      );
    }
    text(
      row == null ? labels.part(section.part!) : '${row + 1}',
      Offset(margin, y),
      size: AnswerTableImageLayout.headerTextPx,
      weight: row == null ? FontWeight.w700 : FontWeight.w600,
      centerIn: qCol,
      shrink: row == null,
    );
    if (row == null) continue;
    for (var c = 0; c < table.codes.length; c++) {
      text(
        labels.cell(section.cell(row, c)),
        Offset(margin + qCol + c * colW, y),
        size: AnswerTableImageLayout.letterPx,
        weight: FontWeight.w700,
        centerIn: colW,
        shrink: true,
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
