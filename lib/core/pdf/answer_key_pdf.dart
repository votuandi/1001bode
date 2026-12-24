import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'exam_paper_pdf.dart';

/// Answers of the questions numbered from 1 together: the whole set, or one
/// part of a "3 phần" set (US-60).
class AnswerKeySection {
  const AnswerKeySection({
    required this.questionHeader,
    this.title,
    required this.columns,
  });

  /// "Phần II · Đúng/Sai" above the table; null for a "4 đáp án" set.
  final String? title;

  /// Heading of the question column, on every page the table goes on to:
  /// "Câu", or "Phần II" as numbers start over in each part.
  final String questionHeader;

  /// `columns[column][row]`: answer to printed question `row + 1` in variant
  /// `codes[column]`.
  final List<List<String>> columns;
}

/// The teacher's answer key (US-21): a row per printed question, a column
/// per variant, read from the stored answer keys only.
class AnswerKeyDoc {
  const AnswerKeyDoc({
    required this.title,
    required this.subtitle,
    required this.codes,
    required this.sections,
    required this.footer,
    this.note,
  });

  /// "Đáp án – Kiểm tra 15 phút".
  final String title;

  /// "Toán · Lớp 10 · 4 mã đề"; may be empty.
  final String subtitle;

  final List<int> codes;
  final List<AnswerKeySection> sections;

  /// "Trang 1/2".
  final String Function(int page, int pages) footer;

  /// Printed under the tables, e.g. what "*" means (US-28); none when null.
  final String? note;
}

/// Room (pt) the title of a section, its header and some rows need.
const _sectionStart = 40 * PdfPageFormat.mm;

/// Codes side by side in one table; more codes continue in the next table.
const answerKeyCodesPerTable = 8;

/// A4 answer key; returns the bytes and the page count.
Future<(Uint8List, int)> buildAnswerKeyPdf(
  AnswerKeyDoc key,
  ExamPaperPdfFonts fonts, {
  bool compress = true,
}) async {
  for (final section in key.sections) {
    if (section.columns.length != key.codes.length ||
        section.columns.any((c) => c.length != section.columns.first.length)) {
      throw ArgumentError('Answer keys have different lengths');
    }
  }
  final doc = pw.Document(compress: compress);
  const cell = pw.EdgeInsets.symmetric(horizontal: 4, vertical: 3);
  final border = pw.TableBorder.all(color: PdfColors.grey600, width: 0.5);
  final boldStyle = pw.TextStyle(
    font: fonts.bold,
    fontWeight: pw.FontWeight.bold,
  );

  pw.Widget table(AnswerKeySection section, int from) {
    final rows = section.columns.first.length;
    final to = (from + answerKeyCodesPerTable).clamp(0, key.codes.length);
    pw.Widget text(String s, {bool bold = false}) => pw.Padding(
      padding: cell,
      child: pw.Text(
        s,
        textAlign: pw.TextAlign.center,
        style: bold ? boldStyle : null,
      ),
    );
    return pw.Table(
      border: border,
      defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
      children: [
        pw.TableRow(
          repeat: true,
          decoration: const pw.BoxDecoration(color: PdfColors.grey200),
          children: [
            text(section.questionHeader, bold: true),
            for (var c = from; c < to; c++) text('${key.codes[c]}', bold: true),
          ],
        ),
        for (var r = 0; r < rows; r++)
          pw.TableRow(
            children: [
              text('${r + 1}'),
              for (var c = from; c < to; c++) text(section.columns[c][r]),
            ],
          ),
      ],
    );
  }

  doc.addPage(
    pw.MultiPage(
      pageTheme: pw.PageTheme(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.symmetric(
          horizontal: ExamPaperGeometry.marginX * PdfPageFormat.mm,
          vertical: ExamPaperGeometry.marginTop * PdfPageFormat.mm,
        ),
        theme:
            pw.ThemeData.withFont(
              base: fonts.regular,
              bold: fonts.bold,
              fontFallback: [fonts.math],
            ).copyWith(
              defaultTextStyle: pw.TextStyle(font: fonts.regular, fontSize: 11),
            ),
      ),
      maxPages: 100,
      footer: (context) => pw.Container(
        alignment: pw.Alignment.center,
        margin: const pw.EdgeInsets.only(top: 3 * PdfPageFormat.mm),
        child: pw.Text(
          key.footer(context.pageNumber, context.pagesCount),
          style: const pw.TextStyle(fontSize: 9),
        ),
      ),
      build: (context) => [
        pw.Text(key.title, style: boldStyle.copyWith(fontSize: 15)),
        if (key.subtitle.isNotEmpty) ...[
          pw.SizedBox(height: 2),
          pw.Text(key.subtitle),
        ],
        pw.SizedBox(height: 10),
        for (final (s, section) in key.sections.indexed)
          for (
            var from = 0;
            from < key.codes.length;
            from += answerKeyCodesPerTable
          ) ...[
            if (section.title case final title?) ...[
              // Never a title or header without a row under it.
              pw.NewPage(freeSpace: _sectionStart),
              if (s > 0 || from > 0) pw.SizedBox(height: 12),
              pw.Text(title, style: boldStyle.copyWith(fontSize: 12)),
              pw.SizedBox(height: 4),
            ] else if (from > 0)
              pw.SizedBox(height: 12),
            table(section, from),
          ],
        if (key.note case final note?) ...[
          pw.SizedBox(height: 8),
          pw.Text(note, style: const pw.TextStyle(fontSize: 10)),
        ],
      ],
    ),
  );
  final pages = doc.document.pdfPageList.pages.length;
  return (await doc.save(), pages);
}
