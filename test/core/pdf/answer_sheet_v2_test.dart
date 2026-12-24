import 'dart:convert';
import 'dart:io';

import 'package:bode1001/core/pdf/answer_sheet_ops.dart';
import 'package:bode1001/core/pdf/answer_sheet_pdf.dart';
import 'package:bode1001/core/sheet_layout/sheet_layout.dart';
import 'package:bode1001/domain/short_answer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'answer_sheet_test_support.dart';

const _small = SheetPartCounts(
  multipleChoice: 12,
  trueFalse: 4,
  shortAnswer: 6,
);
const _full = SheetPartCounts(multipleChoice: 40, trueFalse: 8, shortAnswer: 6);

SheetQrPayload _payload(SheetPartCounts counts) => SheetQrPayload.threeParts(
  shortId: 'ABC123',
  variantCode: '101',
  partCounts: counts,
);

List<SheetOp> _ops(SheetPartCounts counts) => answerSheetOps(
  layout: layoutForParts(counts),
  payload: _payload(counts),
  texts: viTexts(),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AnswerSheetFonts fonts;
  setUpAll(() async => fonts = await AnswerSheetFonts.load());

  test('ký tự và số cột phần III khớp quy tắc đáp số của US-54', () {
    expect(ShortAnswerBubble.symbols, shortAnswerSymbols);
    expect(SheetV2.shortAnswerColumns, maxShortAnswerLength);
  });

  for (final counts in [_small, _full]) {
    test('$counts: mọi ô tròn, khung, chữ lấy đúng vị trí của layout', () {
      final layout = layoutForParts(counts);
      final ops = _ops(counts);
      final circles = {
        for (final op in ops.whereType<StrokeCircleOp>()) op.name: op,
      };
      expect(circles.length, layout.allBubbles.length);
      for (final b in layout.allBubbles) {
        expect(circles[b.name]!.center, b.center);
        expect(circles[b.name]!.radius, b.radius);
      }
      final rects = {
        for (final op in ops)
          ...switch (op) {
            TextOp(:final rect) ||
            StrokeRectOp(:final rect) ||
            UnderlineOp(:final rect) ||
            QrOp(:final rect) => [rect],
            FillRectsOp() || StrokeCircleOp() || FillCircleOp() => <MmRect>[],
          },
      };
      final components = {for (final c in layout.components) c.rect};
      expect(rects.difference(components), isEmpty);
      // Chiều ngược lại: không thành phần nào của layout bị bỏ quên.
      final drawn = {
        ...rects,
        for (final m in layout.markers) m.rect,
        for (final b in layout.allBubbles) b.bounds,
      };
      expect(components.difference(drawn), isEmpty);
    });

    test('$counts: chữ một dòng không tràn khung, đủ dấu tiếng Việt', () {
      final doc = PdfDocument();
      PdfTtfFont ttf(pw.Font font) =>
          PdfTtfFont(doc, (font as pw.TtfFont).data);
      final byWeight = {
        SheetTextWeight.regular: ttf(fonts.regular),
        SheetTextWeight.bold: ttf(fonts.bold),
      };
      final texts = _ops(counts).whereType<TextOp>().toList();
      expect(texts.map((t) => t.text), contains('Đúng'));
      for (final op in texts) {
        final font = byWeight[op.weight]!;
        for (final rune in op.text.runes) {
          if (rune == 0x0A || rune == 0x20) continue;
          expect(
            font.font.charToGlyphIndexMap[rune] ?? 0,
            isNot(0),
            reason: '${op.name}: thiếu glyph U+${rune.toRadixString(16)}',
          );
        }
        for (final line in op.text.split('\n')) {
          final width =
              font.stringMetrics(line).advanceWidth *
              op.size /
              PdfPageFormat.mm;
          expect(
            width,
            lessThanOrEqualTo(op.rect.width),
            reason: '${op.name}: "$line"',
          );
        }
      }
    });

    test('$counts: PDF một trang A4, nhúng Be Vietnam Pro', () async {
      final bytes = await buildAnswerSheetPdf(
        layout: layoutForParts(counts),
        payload: _payload(counts),
        texts: viTexts(),
        fonts: fonts,
      );
      final out = Platform.environment['SHEET_PDF_DIR'];
      if (out != null) {
        File('$out/${'$counts'.replaceAll('/', '_')}.pdf')
            .writeAsBytesSync(bytes);
      }
      final text = latin1.decode(bytes);
      final box = RegExp(r'/MediaBox\s*\[\s*0 0 ([\d.]+) ([\d.]+)\s*\]')
          .allMatches(text)
          .single;
      expect(
        double.parse(box.group(1)!) / PdfPageFormat.mm,
        closeTo(210, 0.01),
      );
      expect(
        double.parse(box.group(2)!) / PdfPageFormat.mm,
        closeTo(297, 0.01),
      );
      expect(text, contains('BeVietnamPro'));
      expect(text, isNot(contains('Helvetica')));
    });
  }

  test('QR v2 có vùng trắng ≥ 4 mô-đun', () {
    final layout = layoutForParts(_full);
    final qr = _ops(_full).whereType<QrOp>().single;
    expect(SheetQrPayload.decode(qr.data), _payload(_full));
    final module = pw.Barcode.qrCode(errorCorrectLevel: answerSheetQrCorrection)
        .make(
          qr.data,
          width: qr.rect.width,
          height: qr.rect.height,
          drawText: false,
        )
        .where((e) => e.width > 0)
        .map((e) => e.width)
        .reduce((a, b) => a < b ? a : b);
    final quiet = module * 4;
    final zone = MmRect.fromLTRB(
      qr.rect.left - quiet,
      qr.rect.top - quiet,
      qr.rect.right + quiet,
      qr.rect.bottom + quiet,
    );
    for (final c in layout.components) {
      if (c.name == 'qr') continue;
      expect(zone.intersects(c.rect), isFalse, reason: c.name);
    }
  });

  test('phần 0 câu không in tiêu đề', () {
    const counts = SheetPartCounts(multipleChoice: 12, shortAnswer: 2);
    final names = _ops(counts).whereType<TextOp>().map((o) => o.name);
    expect(names, contains('multipleChoice.title'));
    expect(names, contains('shortAnswer.title'));
    expect(names.where((n) => n.startsWith('trueFalse')), isEmpty);
  });

  test('QR khác số câu từng phần hoặc khác phiên bản bị từ chối', () {
    // Cùng tổng 22 câu nhưng chia khác nhau.
    const other = SheetPartCounts(
      multipleChoice: 13,
      trueFalse: 3,
      shortAnswer: 6,
    );
    expect(other.total, _small.total);
    for (final payload in [
      _payload(other),
      SheetQrPayload(shortId: 'ABC123', variantCode: '101', questionCount: 22),
    ]) {
      expect(
        () => answerSheetOps(
          layout: layoutForParts(_small),
          payload: payload,
          texts: viTexts(),
        ),
        throwsArgumentError,
      );
    }
  });
}
