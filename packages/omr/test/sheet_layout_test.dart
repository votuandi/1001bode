import 'dart:convert';
import 'dart:io';

import 'package:omr/omr.dart';
import 'package:test/test.dart';

const _eps = 1e-9;

void main() {
  group('US-03-AC1: phạm vi số câu', () {
    test('chấp nhận mọi số câu từ 1 đến 60', () {
      for (var n = 1; n <= 60; n++) {
        final layout = layoutFor(questionCount: n);
        expect(layout.questionCount, n);
        expect(layout.answerBubbles.length, 4 * n);
      }
    });

    test('0 câu và số âm ném SheetLayoutException tooFewQuestions', () {
      for (final n in [0, -1]) {
        expect(
          () => layoutFor(questionCount: n),
          throwsA(
            isA<SheetLayoutException>()
                .having(
                  (e) => e.kind,
                  'kind',
                  SheetLayoutErrorKind.tooFewQuestions,
                )
                .having((e) => e.value, 'value', n),
          ),
        );
      }
    });

    test('61 câu ném SheetLayoutException tooManyQuestions', () {
      expect(
        () => layoutFor(questionCount: 61),
        throwsA(
          isA<SheetLayoutException>()
              .having(
                (e) => e.kind,
                'kind',
                SheetLayoutErrorKind.tooManyQuestions,
              )
              .having((e) => e.toString(), 'message', contains('60')),
        ),
      );
    });

    test('phiên bản không hỗ trợ ném unsupportedVersion', () {
      expect(
        () => layoutFor(questionCount: 10, version: 2),
        throwsA(
          isA<SheetLayoutException>().having(
            (e) => e.kind,
            'kind',
            SheetLayoutErrorKind.unsupportedVersion,
          ),
        ),
      );
    });

    test('số khối trả lời là ceil(n / 10)', () {
      expect(layoutFor(questionCount: 1).answerBlocks.length, 1);
      expect(layoutFor(questionCount: 10).answerBlocks.length, 1);
      expect(layoutFor(questionCount: 11).answerBlocks.length, 2);
      expect(layoutFor(questionCount: 40).answerBlocks.length, 4);
      expect(layoutFor(questionCount: 60).answerBlocks.length, 6);
    });
  });

  group('US-03-AC2: không giao nhau, nằm trong lề in', () {
    for (var n = 1; n <= 60; n++) {
      test('$n câu', () {
        final layout = layoutFor(questionCount: n);
        final components = layout.components;
        final printable = layout.printableArea;

        expect(printable.left, closeTo(10, _eps));
        expect(printable.top, closeTo(10, _eps));
        expect(printable.right, closeTo(200, _eps));
        expect(printable.bottom, closeTo(287, _eps));

        for (final c in components) {
          expect(
            printable.containsRect(c.rect),
            isTrue,
            reason: '${c.name} ${c.rect} nằm ngoài lề in 10 mm',
          );
          expect(c.rect.width, greaterThan(0), reason: c.name);
          expect(c.rect.height, greaterThan(0), reason: c.name);
        }

        for (var i = 0; i < components.length; i++) {
          for (var j = i + 1; j < components.length; j++) {
            final a = components[i];
            final b = components[j];
            expect(
              a.rect.intersects(b.rect),
              isFalse,
              reason: '${a.name} ${a.rect} giao ${b.name} ${b.rect}',
            );
          }
        }
      });
    }

    test('MmRect.intersects coi chạm cạnh là không giao', () {
      const a = MmRect(left: 0, top: 0, width: 10, height: 10);
      const touching = MmRect(left: 10, top: 0, width: 5, height: 5);
      const overlapping = MmRect(left: 9, top: 9, width: 5, height: 5);
      expect(a.intersects(touching), isFalse);
      expect(a.intersects(overlapping), isTrue);
    });

    test('mọi ô tròn đều có tên trong danh sách thành phần', () {
      final layout = layoutFor(questionCount: 60);
      final names = layout.components.map((c) => c.name).toSet();
      expect(names.length, layout.components.length, reason: 'tên trùng');
      expect(names, contains('answer.q60.D'));
      expect(names, contains('studentId.c5.d9'));
      expect(names, contains('variantCode.c2.d0'));
      expect(
        names,
        containsAll(['marker.0', 'marker.1', 'marker.2', 'marker.3']),
      );
      expect(names, containsAll(['qr', 'nameField', 'classField']));
    });
  });

  group('US-03-AC3: số ô tròn', () {
    test('= 4 × số câu + 60 + 30 với mọi n', () {
      for (var n = 1; n <= 60; n++) {
        final layout = layoutFor(questionCount: n);
        expect(layout.allBubbles.length, 4 * n + 60 + 30, reason: '$n câu');
        expect(layout.studentIdGrid.bubbles.length, 60);
        expect(layout.variantCodeGrid.bubbles.length, 30);
      }
    });

    test('mỗi câu có đúng 4 ô A–D, đánh số liền 1..n', () {
      final layout = layoutFor(questionCount: 37);
      for (var q = 1; q <= 37; q++) {
        final bubbles = layout.bubblesForQuestion(q);
        expect(bubbles.map((b) => b.choice), [0, 1, 2, 3]);
        expect(bubbles.every((b) => b.question == q), isTrue);
      }
      expect(layout.answerBlocks.last.firstQuestion, 31);
      expect(layout.answerBlocks.last.questionCount, 7);
    });

    test('lưới SBD 6 cột × 10 hàng, mã đề 3 cột × 10 hàng, đủ chữ số', () {
      final layout = layoutFor(questionCount: 1);
      for (final (grid, cols) in [
        (layout.studentIdGrid, 6),
        (layout.variantCodeGrid, 3),
      ]) {
        expect(grid.columns, cols);
        expect(grid.writeInBoxes.length, cols);
        expect(grid.rowLabels.length, 10);
        for (var c = 0; c < cols; c++) {
          final column = grid.bubbles.where((b) => b.column == c).toList();
          expect(column.map((b) => b.digit), List.generate(10, (d) => d));
          // Cùng cột: cùng x, y tăng dần theo chữ số.
          expect(column.map((b) => b.center.x).toSet().length, 1);
        }
      }
    });

    test('4 marker ArUco ID 0–3 ở 4 góc, cạnh 10 mm', () {
      final layout = layoutFor(questionCount: 10);
      final byId = {for (final m in layout.markers) m.id: m};
      expect(byId.keys.toList()..sort(), [0, 1, 2, 3]);
      for (final m in layout.markers) {
        expect(m.rect.width, closeTo(10, _eps));
        expect(m.rect.height, closeTo(10, _eps));
      }
      expect(byId[0]!.corner, MarkerCorner.topLeft);
      expect(byId[1]!.corner, MarkerCorner.topRight);
      expect(byId[2]!.corner, MarkerCorner.bottomRight);
      expect(byId[3]!.corner, MarkerCorner.bottomLeft);
      expect(byId[0]!.rect.left, lessThan(byId[1]!.rect.left));
      expect(byId[0]!.rect.top, lessThan(byId[3]!.rect.top));
      expect(byId[2]!.rect.right, closeTo(200, _eps));
      expect(byId[2]!.rect.bottom, closeTo(287, _eps));
    });
  });

  group('US-03-AC4: kích thước ô và hằng số', () {
    test('đường kính ~5 mm, khoảng cách tâm ~7 mm', () {
      expect(SheetV1.bubbleDiameter, closeTo(5, 0.5));
      expect(SheetV1.bubblePitch, closeTo(7, 0.5));
      final layout = layoutFor(questionCount: 60);
      for (final b in layout.allBubbles) {
        expect(b.radius * 2, closeTo(SheetV1.bubbleDiameter, _eps));
      }
      final q1 = layout.bubblesForQuestion(1);
      final q2 = layout.bubblesForQuestion(2);
      expect(
        q1[1].center.x - q1[0].center.x,
        closeTo(SheetV1.bubblePitch, _eps),
      );
      expect(
        q2[0].center.y - q1[0].center.y,
        closeTo(SheetV1.bubblePitch, _eps),
      );
      final sbd = layout.studentIdGrid.bubbles;
      expect(
        sbd[1].center.y - sbd[0].center.y,
        closeTo(SheetV1.bubblePitch, _eps),
      );
    });

    test('mã nguồn layout không chứa số đo ngoài tệp hằng số', () {
      // Tệp hằng số duy nhất là sheet_constants.dart; tệp dựng layout chỉ được
      // dùng 0, 1, 2 (đếm, chia đôi) và không có số thập phân.
      final source = File('lib/src/sheet_layout/layout_v1.dart')
          .readAsStringSync();
      final code = source
          .split('\n')
          .where((l) => !l.trimLeft().startsWith('//'))
          .join('\n');
      final numbers = RegExp(r'(?<![\w.])\d+(\.\d+)?(?![\w])')
          .allMatches(code)
          .map((m) => m.group(0)!)
          .where((s) => !{'0', '1', '2'}.contains(s))
          .toList();
      expect(numbers, isEmpty, reason: 'số đo viết cứng: $numbers');
    });
  });

  group('US-03-AC5: version và tất định', () {
    test('layout mang trường version = 1', () {
      final layout = layoutFor(questionCount: 20);
      expect(layout.version, 1);
      expect(layout.toJson()['version'], 1);
      expect(SheetLayout.supportedVersions, contains(1));
    });

    test('cùng input luôn ra cùng output', () {
      for (final n in [1, 10, 33, 60]) {
        final a = jsonEncode(layoutFor(questionCount: n).toJson());
        final b = jsonEncode(layoutFor(questionCount: n, version: 1).toJson());
        expect(a, b);
      }
    });

    test('v1 khớp ảnh chụp đã chốt (đổi bố cục phải tăng version)', () {
      for (final n in [1, 60]) {
        final file = File('test/goldens/sheet_layout_v1_q$n.json');
        final actual = const JsonEncoder.withIndent('  ')
            .convert(layoutFor(questionCount: n).toJson());
        if (Platform.environment['UPDATE_GOLDENS'] == '1') {
          file
            ..createSync(recursive: true)
            ..writeAsStringSync('$actual\n');
        }
        expect(actual, file.readAsStringSync().trimRight());
      }
    });
  });
}
