import 'dart:io';

import 'package:bode1001/core/pdf/answer_sheet_ops.dart';
import 'package:bode1001/core/pdf/answer_sheet_pdf.dart';
import 'package:bode1001/core/sheet_layout/sheet_layout.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pdf/widgets.dart' as pw;

import 'answer_sheet_test_support.dart';

const _eps = 1e-9;

List<SheetOp> _ops(int n, {String code = '101', String id = 'ABC123'}) =>
    answerSheetOps(
      layout: layoutFor(questionCount: n),
      payload: SheetQrPayload(shortId: id, variantCode: code, questionCount: n),
      texts: viTexts(),
    );

void main() {
  group('US-04-AC2: mọi toạ độ lấy từ SheetLayout', () {
    for (final n in [1, 10, 40, 60]) {
      test('$n câu: ô tròn vẽ đúng tâm, bán kính của layout', () {
        final layout = layoutFor(questionCount: n);
        final circles = {
          for (final op in _ops(n).whereType<StrokeCircleOp>()) op.name: op,
        };
        expect(circles.length, layout.allBubbles.length);
        for (final b in layout.allBubbles) {
          final op = circles[b.name]!;
          expect(op.center, b.center);
          expect(op.radius, b.radius);
        }
      });

      test('$n câu: mọi khung chữ, ô ghi tay, QR là vùng của layout', () {
        final layout = layoutFor(questionCount: n);
        final allowed = <MmRect>{
          for (final c in layout.components) c.rect,
          for (final b in layout.allBubbles) b.bounds,
        };
        for (final op in _ops(n)) {
          final rect = switch (op) {
            TextOp(:final rect) => rect,
            StrokeRectOp(:final rect) => rect,
            UnderlineOp(:final rect) => rect,
            QrOp(:final rect) => rect,
            FillRectsOp() || StrokeCircleOp() || FillCircleOp() => null,
          };
          if (rect != null) {
            expect(allowed, contains(rect), reason: '$op ngoài layout');
          }
        }
      });
    }

    test('marker: lưới 6×6 phủ đúng hình vuông của layout', () {
      final layout = layoutFor(questionCount: 40);
      final fills = {
        for (final op in _ops(40).whereType<FillRectsOp>()) op.name: op,
      };
      expect(fills.length, layout.markers.length);
      for (final m in layout.markers) {
        final cells = fills['marker.${m.id}']!.rects;
        final cell = m.rect.width / ArucoDict4x4.gridSize;
        final expected = ArucoDict4x4.cells(m.id);
        final black = expected.expand((row) => row).where((b) => b).length;
        expect(cells, hasLength(black));
        for (final r in cells) {
          expect(r.left, greaterThanOrEqualTo(m.rect.left - _eps));
          expect(r.top, greaterThanOrEqualTo(m.rect.top - _eps));
          expect(r.right, lessThanOrEqualTo(m.rect.right + _eps));
          expect(r.bottom, lessThanOrEqualTo(m.rect.bottom + _eps));
          expect(r.width, closeTo(cell, _eps));
          expect(r.height, closeTo(cell, _eps));
          final row = ((r.top - m.rect.top) / cell).round();
          final col = ((r.left - m.rect.left) / cell).round();
          expect(expected[row][col], isTrue, reason: 'id ${m.id} ($row,$col)');
        }
        // Viền đen đủ 4 cạnh: góc trên trái và dưới phải trùng góc marker.
        final minLeft = cells
            .map((r) => r.left)
            .reduce((a, b) => a < b ? a : b);
        final maxRight = cells
            .map((r) => r.right)
            .reduce((a, b) => a > b ? a : b);
        final minTop = cells.map((r) => r.top).reduce((a, b) => a < b ? a : b);
        final maxBottom = cells
            .map((r) => r.bottom)
            .reduce((a, b) => a > b ? a : b);
        expect(minLeft, closeTo(m.rect.left, _eps));
        expect(minTop, closeTo(m.rect.top, _eps));
        expect(maxRight, closeTo(m.rect.right, _eps));
        expect(maxBottom, closeTo(m.rect.bottom, _eps));
      }
    });

    test('chữ A–D xám nhạt nằm trong từng ô tròn trả lời', () {
      final layout = layoutFor(questionCount: 40);
      final letters = {
        for (final op in _ops(40).whereType<TextOp>()) op.name: op,
      };
      for (final b in layout.answerBubbles) {
        final op = letters['${b.name}.letter']!;
        expect(op.text, b.choiceLetter);
        expect(op.rect, b.bounds);
        expect(op.gray, greaterThan(0.5), reason: 'phải nhạt');
      }
    });

    test('mã nguồn vẽ không chứa số đo viết cứng', () {
      for (final path in [
        'lib/core/pdf/answer_sheet_ops.dart',
        'lib/core/pdf/answer_sheet_pdf.dart',
      ]) {
        final code = File(path)
            .readAsLinesSync()
            .where((l) => !l.trimLeft().startsWith('//'))
            .join('\n');
        final numbers = RegExp(r'(?<![\w.])\d+(\.\d+)?(?![\w])')
            .allMatches(code)
            .map((m) => m.group(0)!)
            .where((s) => !{'0', '1', '2', '0.0', '1.0'}.contains(s))
            .toList();
        expect(numbers, isEmpty, reason: '$path: $numbers');
      }
    });

    test('QR khác số câu hoặc phiên bản layout bị từ chối', () {
      expect(
        () => answerSheetOps(
          layout: layoutFor(questionCount: 40),
          payload: SheetQrPayload(
            shortId: 'ABC123',
            variantCode: '101',
            questionCount: 41,
          ),
          texts: viTexts(),
        ),
        throwsArgumentError,
      );
    });
  });

  group('US-04-AC3: QR', () {
    test('nội dung đúng định dạng và kiểm được bằng hàm dùng chung', () {
      final qr = _ops(40).whereType<QrOp>().single;
      expect(qr.data, startsWith('1001|v1|ABC123|101|40|'));
      expect(verifySheetQrChecksum(qr.data), isTrue);
      final decoded = SheetQrPayload.decode(qr.data);
      expect(decoded.variantCode, '101');
      expect(decoded.questionCount, 40);
    });

    test('mức sửa lỗi M trở lên', () {
      expect(
        answerSheetQrCorrection.index,
        greaterThanOrEqualTo(pw.BarcodeQRCorrectionLevel.medium.index),
      );
    });

    test('cạnh QR ≥ 20 mm và có vùng trắng ≥ 4 mô-đun quanh QR', () {
      for (final (n, code) in [(1, '1'), (40, '101'), (60, '999')]) {
        final layout = layoutFor(questionCount: n);
        final qr = _ops(n, code: code).whereType<QrOp>().single;
        expect(qr.rect.width, greaterThanOrEqualTo(20));
        expect(qr.rect.height, greaterThanOrEqualTo(20));

        final elements =
            pw.Barcode.qrCode(errorCorrectLevel: answerSheetQrCorrection).make(
              qr.data,
              width: qr.rect.width,
              height: qr.rect.height,
              drawText: false,
            );
        final module = elements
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
        expect(zone.top, greaterThanOrEqualTo(0));
        expect(zone.right, lessThanOrEqualTo(layout.pageWidth));
      }
    });
  });

  group('US-33: phiếu mẫu tô sẵn', () {
    List<SheetOp> filled({String? studentId = '123456'}) => answerSheetOps(
      layout: layoutFor(questionCount: 10),
      payload: SheetQrPayload(
        shortId: 'ABC123',
        variantCode: '102',
        questionCount: 10,
      ),
      texts: viTexts(),
      fill: SheetFill(
        choices: const [0, 1, 2, 3, null, 0, 1, 2, 3, 0],
        studentId: studentId,
      ),
    );

    test('tô đúng ô của layout: câu, SBD và mã đề', () {
      final layout = layoutFor(questionCount: 10);
      final fills = {
        for (final op in filled().whereType<FillCircleOp>()) op.name: op,
      };
      final expected = <String>{
        for (final (q, c) in [
          (1, 'A'),
          (2, 'B'),
          (3, 'C'),
          (4, 'D'),
          (6, 'A'),
          (7, 'B'),
          (8, 'C'),
          (9, 'D'),
          (10, 'A'),
        ])
          'answer.q$q.$c.fill',
        for (final (c, d) in '123456'.split('').indexed)
          '${layout.studentIdGrid.name}.c$c.d$d.fill',
        for (final (c, d) in '102'.split('').indexed)
          '${layout.variantCodeGrid.name}.c$c.d$d.fill',
      };
      expect(fills.keys.toSet(), expected);
      for (final b in layout.allBubbles) {
        final op = fills['${b.name}.fill'];
        if (op == null) continue;
        expect(op.center, b.center);
        expect(op.radius, b.radius);
      }
    });

    test('ô đã tô không in chữ A–D, ô trống vẫn in', () {
      final names = {for (final op in filled().whereType<TextOp>()) op.name};
      expect(names, isNot(contains('answer.q1.A.letter')));
      expect(names, contains('answer.q1.B.letter'));
      expect(names, contains('answer.q5.A.letter'));
    });

    test('không có fill thì phiếu trống như cũ', () {
      expect(_ops(10).whereType<FillCircleOp>(), isEmpty);
    });

    test('SBD sai số cột hoặc quá nhiều câu bị từ chối', () {
      expect(() => filled(studentId: '12'), throwsArgumentError);
      expect(
        () => answerSheetOps(
          layout: layoutFor(questionCount: 2),
          payload: SheetQrPayload(
            shortId: 'ABC123',
            variantCode: '101',
            questionCount: 2,
          ),
          texts: viTexts(),
          fill: const SheetFill(choices: [0, 1, 2]),
        ),
        throwsArgumentError,
      );
    });

    test('PDF phiếu mẫu dựng được', () async {
      final bytes = await buildAnswerSheetPdf(
        layout: layoutFor(questionCount: 10),
        payload: SheetQrPayload(
          shortId: 'ABC123',
          variantCode: '101',
          questionCount: 10,
        ),
        texts: viTexts(),
        fonts: await AnswerSheetFonts.load(),
        fill: const SheetFill(choices: [0, 1, 2, 3, 0, 1, 2, 3, 0, 1]),
      );
      expect(bytes.length, greaterThan(1000));
    });
  });
}
