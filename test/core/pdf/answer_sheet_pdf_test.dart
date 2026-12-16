import 'dart:convert';
import 'dart:typed_data';

import 'package:bode1001/core/pdf/answer_sheet_ops.dart';
import 'package:bode1001/core/pdf/answer_sheet_pdf.dart';
import 'package:bode1001/core/pdf/sheet_pdf_style.dart';
import 'package:bode1001/core/sheet_layout/sheet_layout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'answer_sheet_test_support.dart';
import 'pdf_text_runs.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AnswerSheetFonts fonts;
  setUpAll(() async => fonts = await AnswerSheetFonts.load());

  Future<Uint8List> build(int n) => buildAnswerSheetPdf(
    layout: layoutFor(questionCount: n),
    payload: SheetQrPayload(
      shortId: 'ABC123',
      variantCode: '101',
      questionCount: n,
    ),
    texts: viTexts(),
    fonts: fonts,
  );

  group('US-04-AC1: tiếng Việt đúng dấu', () {
    test('font nhúng có glyph cho mọi ký tự in trên phiếu', () {
      final parsers = {
        SheetTextWeight.regular: PdfTtfFontParser(fonts.regular),
        SheetTextWeight.bold: PdfTtfFontParser(fonts.bold),
      };
      final ops = answerSheetOps(
        layout: layoutFor(questionCount: 60),
        payload: SheetQrPayload(
          shortId: 'ABC123',
          variantCode: '101',
          questionCount: 60,
        ),
        texts: viTexts(),
      ).whereType<TextOp>();
      // Có dấu tiếng Việt thật trong phiếu, không chỉ ASCII.
      expect(ops.map((o) => o.text).join(), contains('ọ'));
      for (final op in ops) {
        for (final rune in op.text.runes) {
          if (rune == 0x0A || rune == 0x20) continue;
          expect(
            parsers[op.weight]!.hasGlyph(rune),
            isTrue,
            reason: '${op.name}: thiếu glyph U+${rune.toRadixString(16)}',
          );
        }
      }
    });

    test('font có đủ chữ tiếng Việt kể cả chữ hoa và dấu chồng', () {
      const sample =
          'ăâđêôơưĂÂĐÊÔƠƯ ạảãáàặẳẵắằậẩẫấầẹẻẽéèệểễếềịỉĩíì'
          'ọỏõóòộổỗốồợởỡớờụủũúùựửữứừỵỷỹýỳ ỸẠỆĐ';
      for (final font in [fonts.regular, fonts.bold]) {
        final parser = PdfTtfFontParser(font);
        for (final rune in sample.runes) {
          if (rune == 0x20) continue;
          expect(
            parser.hasGlyph(rune),
            isTrue,
            reason: 'U+${rune.toRadixString(16)}',
          );
        }
      }
    });

    test('chữ trên phiếu ở dạng dựng sẵn (NFC), không dấu rời', () {
      final texts = viTexts();
      for (final s in [
        texts.title,
        texts.name,
        texts.className,
        texts.studentId,
        texts.variantCode,
        texts.instructions,
      ]) {
        expect(
          s.runes.where((r) => r >= 0x0300 && r <= 0x036F),
          isEmpty,
          reason: s,
        );
      }
    });

    test('PDF nhúng Be Vietnam Pro, không dùng Helvetica', () async {
      final text = latin1.decode(await build(40));
      expect(text, contains('FontFile2'));
      expect(text, contains('BeVietnamPro'));
      expect(text, isNot(contains('Helvetica')));
    });
  });

  group('bố cục chữ đọc từ PDF đã dựng', () {
    for (final n in [10, 40, 60]) {
      test(
        '$n câu: tiêu đề trên hướng dẫn, chữ "Mã đề" trên số mã đề',
        () async {
          final layout = layoutFor(questionCount: n);
          final pdf = await buildAnswerSheetPdf(
            layout: layout,
            payload: SheetQrPayload(
              shortId: 'ABC123',
              variantCode: '101',
              questionCount: n,
            ),
            texts: viTexts(),
            fonts: fonts,
            compress: false,
          );
          final runs = readTextRuns(pdf, layout.pageHeight);

          bool inside(PdfTextRun r, MmRect rect) =>
              r.xMm >= rect.left - 0.01 &&
              r.xMm <= rect.right + 0.01 &&
              r.baselineMm >= rect.top &&
              r.baselineMm <= rect.bottom;
          List<PdfTextRun> select(MmRect rect, double size) =>
              runs.where((r) => r.size == size && inside(r, rect)).toList();

          final title = select(layout.instructions, SheetPdfStyle.titleSize);
          final body = select(
            layout.instructions,
            SheetPdfStyle.instructionSize,
          );
          expect(title, isNotEmpty);
          expect(body, isNotEmpty);
          final titleBottom = title
              .map((r) => r.baselineMm)
              .reduce((a, b) => a > b ? a : b);
          final bodyTop = body
              .map((r) => r.baselineMm)
              .reduce((a, b) => a < b ? a : b);
          expect(titleBottom, lessThan(bodyTop), reason: 'tiêu đề phải ở trên');
          // Tiêu đề sát mép trên vùng hướng dẫn (dòng đầu tiên).
          expect(
            titleBottom - layout.instructions.top,
            lessThan(SheetPdfStyle.titleSize * 1.5 / PdfPageFormat.mm),
          );

          final label = layout.variantCodeLabel;
          final caption = select(label, SheetPdfStyle.variantCaptionSize);
          final code = select(label, SheetPdfStyle.variantCodeSize);
          expect(caption, isNotEmpty);
          expect(code, hasLength(1));
          for (final c in caption) {
            expect(c.baselineMm, lessThan(code.single.baselineMm));
            expect(c.baselineMm, lessThan(label.center.y));
          }
          expect(code.single.baselineMm, greaterThan(label.center.y));
        },
      );
    }
  });

  group('US-04-AC4: đúng khổ A4 để in 100%', () {
    test('một trang, MediaBox đúng 210 × 297 mm', () async {
      final text = latin1.decode(await build(40));
      final boxes = RegExp(r'/MediaBox\s*\[\s*0 0 ([\d.]+) ([\d.]+)\s*\]')
          .allMatches(text)
          .toList();
      expect(boxes, hasLength(1));
      final w = double.parse(boxes.single.group(1)!) / PdfPageFormat.mm;
      final h = double.parse(boxes.single.group(2)!) / PdfPageFormat.mm;
      expect(w, closeTo(210, 0.01));
      expect(h, closeTo(297, 0.01));
    });

    for (final n in [1, 60]) {
      test('dựng được phiếu $n câu', () async {
        final bytes = await build(n);
        expect(bytes.length, greaterThan(1000));
        expect(latin1.decode(bytes.sublist(0, 5)), '%PDF-');
      });
    }
  });
}

/// Đọc bảng cmap của font nhúng.
class PdfTtfFontParser {
  PdfTtfFontParser(pw.Font font)
    : _parser = TtfParser((font as pw.TtfFont).data);

  final TtfParser _parser;

  bool hasGlyph(int rune) => (_parser.charToGlyphIndexMap[rune] ?? 0) != 0;
}
