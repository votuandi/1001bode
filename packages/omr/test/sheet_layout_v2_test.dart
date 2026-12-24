import 'dart:convert';
import 'dart:io';

import 'package:omr/omr.dart';
import 'package:test/test.dart';

const _eps = 1e-9;
const _full = SheetPartCounts(multipleChoice: 40, trueFalse: 8, shortAnswer: 6);

SheetLayout _layout(int p1, int p2, int p3) => layoutForParts(
  SheetPartCounts(multipleChoice: p1, trueFalse: p2, shortAnswer: p3),
);

Iterable<SheetPartCounts> _allCounts() sync* {
  for (var a = 0; a <= 40; a++) {
    for (var b = 0; b <= 8; b++) {
      for (var c = 0; c <= 6; c++) {
        if (a + b + c == 0) continue;
        yield SheetPartCounts(multipleChoice: a, trueFalse: b, shortAnswer: c);
      }
    }
  }
}

/// Cặp thành phần đầu tiên giao nhau; quét theo cạnh trên để đủ nhanh cho mọi
/// tổ hợp.
String? _firstOverlap(List<LayoutComponent> components) {
  final sorted = [...components]
    ..sort((a, b) => a.rect.top.compareTo(b.rect.top));
  for (var i = 0; i < sorted.length; i++) {
    final a = sorted[i];
    for (var j = i + 1; j < sorted.length; j++) {
      final b = sorted[j];
      if (b.rect.top >= a.rect.bottom) break;
      if (a.rect.intersects(b.rect)) {
        return '${a.name} ${a.rect} giao ${b.name} ${b.rect}';
      }
    }
  }
  return null;
}

void main() {
  group('US-55-AC1: mọi tổ hợp 40/8/6 vừa một trang A4', () {
    test('trong lề in 10 mm, không thành phần nào giao nhau', () {
      var checked = 0;
      for (final counts in _allCounts()) {
        final layout = layoutForParts(counts);
        final printable = layout.printableArea;
        expect(layout.pageWidth, 210);
        expect(layout.pageHeight, 297);
        expect(
          printable,
          const MmRect(left: 10, top: 10, width: 190, height: 277),
        );
        final components = layout.components;
        for (final c in components) {
          if (!printable.containsRect(c.rect) ||
              c.rect.width <= 0 ||
              c.rect.height <= 0) {
            fail('$counts: ${c.name} ${c.rect} ngoài lề in hoặc rỗng');
          }
        }
        expect(_firstOverlap(components), isNull, reason: '$counts');
        expect(
          components.map((c) => c.name).toSet().length,
          components.length,
          reason: '$counts: tên trùng',
        );
        expect(
          layout.allBubbles.length,
          4 * counts.multipleChoice +
              8 * counts.trueFalse +
              43 * counts.shortAnswer +
              60 +
              30,
          reason: '$counts',
        );
        checked++;
      }
      expect(checked, 41 * 9 * 7 - 1);
    });

    test('hàm quét giao nhau phát hiện được hai hình đè nhau', () {
      const a = MmRect(left: 0, top: 0, width: 10, height: 10);
      const b = MmRect(left: 9, top: 9, width: 5, height: 5);
      const touching = MmRect(left: 10, top: 0, width: 5, height: 5);
      LayoutComponent c(String n, MmRect r) => LayoutComponent(n, r);
      expect(_firstOverlap([c('b', b), c('a', a)]), isNotNull);
      expect(_firstOverlap([c('a', a), c('t', touching)]), isNull);
    });

    test('phần có 0 câu thì không vẽ', () {
      final noTwo = _layout(12, 0, 6);
      expect(noTwo.trueFalseBlocks, isEmpty);
      expect(noTwo.partTitles.map((t) => t.part), [
        SheetPart.multipleChoice,
        SheetPart.shortAnswer,
      ]);
      expect(
        noTwo.components.where((c) => c.name.startsWith('trueFalse')),
        isEmpty,
      );
      final onlyThree = _layout(0, 0, 1);
      expect(onlyThree.answerBlocks, isEmpty);
      expect(onlyThree.partTitles.single.part, SheetPart.shortAnswer);
    });

    test('ngoài giới hạn báo lỗi nêu phần và số tối đa', () {
      for (final (counts, part, max) in [
        ((41, 8, 6), SheetPart.multipleChoice, 'phần I,'),
        ((40, 9, 6), SheetPart.trueFalse, 'phần II,'),
        ((40, 8, 7), SheetPart.shortAnswer, 'phần III,'),
      ]) {
        expect(
          () => _layout(counts.$1, counts.$2, counts.$3),
          throwsA(
            isA<SheetLayoutException>()
                .having(
                  (e) => e.kind,
                  'kind',
                  SheetLayoutErrorKind.tooManyQuestions,
                )
                .having((e) => e.part, 'part', part)
                .having((e) => '$e', 'message', contains(max))
                .having(
                  (e) => '$e',
                  'message',
                  contains('${part.maxQuestions}'),
                ),
          ),
        );
      }
      for (final (a, b, c) in [(0, 0, 0), (-1, 4, 6), (12, -1, 6)]) {
        expect(
          () => _layout(a, b, c),
          throwsA(
            isA<SheetLayoutException>().having(
              (e) => e.kind,
              'kind',
              SheetLayoutErrorKind.tooFewQuestions,
            ),
          ),
        );
      }
    });

    test('ô có vị trí cố định, không phụ thuộc số câu', () {
      final full = {
        for (final c in layoutForParts(_full).components) c.name: c.rect,
      };
      for (final counts in _allCounts()) {
        for (final c in layoutForParts(counts).components) {
          if (full[c.name] != c.rect) fail('$counts: ${c.name}');
        }
      }
    });
  });

  group('cấu trúc ba phần', () {
    test('phần I: 4 ô A–D mỗi câu, đánh số liền', () {
      final layout = _layout(37, 8, 6);
      expect(layout.questionCount, 51);
      expect(layout.multipleChoiceCount, 37);
      for (var q = 1; q <= 37; q++) {
        expect(layout.bubblesForQuestion(q).map((b) => b.choice), [0, 1, 2, 3]);
      }
      expect(() => layout.bubblesForQuestion(38), throwsRangeError);
    });

    test('phần II: 4 hàng a–d, ô Đúng bên trái ô Sai', () {
      final blocks = layoutForParts(_full).trueFalseBlocks;
      expect(blocks.map((b) => b.question), [1, 2, 3, 4, 5, 6, 7, 8]);
      for (final block in blocks) {
        expect(block.bubbles, hasLength(8));
        for (var s = 0; s < 4; s++) {
          final row = block.bubbles.where((b) => b.statement == s).toList();
          expect(row.map((b) => b.isTrue), [true, false]);
          expect(row[0].center.x, lessThan(row[1].center.x));
          expect(row[0].center.y, row[1].center.y);
          expect(
            block.statementLabels[s].center.y,
            closeTo(row[0].center.y, _eps),
          );
          for (final (i, b) in row.indexed) {
            expect(block.choiceLabels[i].center.x, closeTo(b.center.x, _eps));
          }
        }
      }
    });

    test('phần III: dấu trừ chỉ ở cột đầu, dấu phẩy chỉ ở hai cột giữa', () {
      final blocks = layoutForParts(_full).shortAnswerBlocks;
      expect(blocks, hasLength(6));
      for (final block in blocks) {
        List<int> columnsOf(String symbol) => [
          for (final b in block.bubbles)
            if (ShortAnswerBubble.symbols[b.symbol] == symbol) b.column,
        ];
        expect(columnsOf('-'), [0]);
        expect(columnsOf(','), [1, 2]);
        for (var d = 0; d <= 9; d++) {
          expect(columnsOf('$d'), [0, 1, 2, 3], reason: '$d');
        }
        expect(block.writeInBoxes, hasLength(4));
        // Nhãn hàng nằm đúng hàng của ký tự đó.
        final labelY = {
          for (final l in block.rowLabels) l.symbol: l.rect.center.y,
        };
        expect(labelY, hasLength(12));
        for (final b in block.bubbles) {
          expect(labelY[b.symbol], closeTo(b.center.y, _eps));
          expect(
            block.writeInBoxes[b.column].center.x,
            closeTo(b.center.x, _eps),
          );
        }
      }
    });
  });

  group('US-55-AC2: cỡ ô và tệp hằng số', () {
    test('đường kính ô không nhỏ hơn 4 mm, các ô cách nhau ít nhất 1 mm', () {
      final bubbles = layoutForParts(_full).allBubbles;
      for (final b in bubbles) {
        expect(b.radius * 2, greaterThanOrEqualTo(4));
      }
      for (var i = 0; i < bubbles.length; i++) {
        for (var j = i + 1; j < bubbles.length; j++) {
          final a = bubbles[i];
          final b = bubbles[j];
          final dx = a.center.x - b.center.x;
          final dy = a.center.y - b.center.y;
          final min = a.radius + b.radius + 1;
          if (dx * dx + dy * dy < min * min - _eps) {
            fail('${a.name} quá sát ${b.name}');
          }
        }
      }
    });

    test('mã dựng layout không chứa số đo ngoài tệp hằng số', () {
      for (final path in ['layout_v2.dart', 'layout_shared.dart']) {
        final code = File('lib/src/sheet_layout/$path')
            .readAsLinesSync()
            .where((l) => !l.trimLeft().startsWith('//'))
            .join('\n');
        final numbers = RegExp(r'(?<![\w.])\d+(\.\d+)?(?![\w])')
            .allMatches(code)
            .map((m) => m.group(0)!)
            .where((s) => !{'0', '1', '2'}.contains(s))
            .toList();
        expect(numbers, isEmpty, reason: '$path: $numbers');
      }
    });

    test('khổ giấy, vị trí marker và QR trùng v1; ID marker khác hẳn v1', () {
      final v1 = layoutFor(questionCount: SheetV1.maxQuestions);
      final v2 = layoutForParts(_full);
      expect(v2.pageWidth, v1.pageWidth);
      expect(v2.pageHeight, v1.pageHeight);
      expect(v2.qr, v1.qr);
      expect(v2.markers.map((m) => m.corner), v1.markers.map((m) => m.corner));
      expect(v2.markers.map((m) => m.rect), v1.markers.map((m) => m.rect));
      // Nhận ra phiên bản phiếu cả khi QR hỏng.
      expect(v1.markers.map((m) => m.id), [0, 1, 2, 3]);
      expect(v2.markers.map((m) => m.id), [4, 5, 6, 7]);
    });
  });

  test('v2 khớp ảnh chụp đã chốt (đổi bố cục phải tăng version)', () {
    expect(layoutForParts(_full).version, 2);
    expect(SheetLayout.supportedVersions, {1, 2});
    final file = File('test/goldens/sheet_layout_v2_40_8_6.json');
    final actual = const JsonEncoder.withIndent('  ')
        .convert(layoutForParts(_full).toJson());
    if (Platform.environment['UPDATE_GOLDENS'] == '1') {
      file.writeAsStringSync('$actual\n');
    }
    expect(actual, file.readAsStringSync().trimRight());
  });
}
