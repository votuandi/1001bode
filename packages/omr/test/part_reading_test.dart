// Đọc phần II và III từ độ tô (US-61-AC1, AC2). Thuần Dart, không cần ảnh.

import 'package:omr/omr.dart';
import 'package:test/test.dart';

/// Phiếu có nhóm trống quanh 0,05 và nhóm tô quanh 0,85.
const _t = FillThreshold(
  threshold: 0.45,
  lowMean: 0.05,
  highMean: 0.85,
  hasMarks: true,
  blankLevel: 0.05,
  blankSpread: 0.01,
);

const _empty = 0.05;
const _filled = 0.85;
const _unsure = 0.4;

/// Độ tô của một cột phần III: [marks] là ký tự tô rõ, [unsure] là ký tự sát
/// ngưỡng. Cột có đúng các ô của SheetLayout.
List<(int, double)> _column(int column, String marks, [String unsure = '']) => [
  for (final b in layoutForParts(
    const SheetPartCounts(shortAnswer: 1),
  ).shortAnswerBlocks.single.bubbles)
    if (b.column == column)
      (
        b.symbol,
        marks.contains(ShortAnswerBubble.symbols[b.symbol])
            ? _filled
            : unsure.contains(ShortAnswerBubble.symbols[b.symbol])
            ? _unsure
            : _empty,
      ),
];

ShortAnswerReading _read(List<String> marks, {Map<int, String>? unsure}) =>
    readShortAnswer(1, [
      for (final (c, m) in marks.indexed) _column(c, m, unsure?[c] ?? ''),
    ], _t);

void main() {
  group('US-61-AC1: mỗi ý phần II', () {
    for (final (name, fills, status, isTrue) in [
      ('Đúng', [_filled, _empty], MarkStatus.marked, true),
      ('Sai', [_empty, _filled], MarkStatus.marked, false),
      ('bỏ trống', [_empty, _empty], MarkStatus.blank, null),
      ('tô nhiều', [_filled, _filled], MarkStatus.multiple, null),
      ('một ô sát ngưỡng', [_unsure, _empty], MarkStatus.needsReview, null),
      ('tô kèm vết mờ', [_filled, _unsure], MarkStatus.needsReview, null),
    ]) {
      test(name, () {
        final r = readStatement(2, fills, _t);
        expect(r.statement, 2);
        expect(r.status, status);
        expect(r.isTrue, isTrue);
        expect(r.fills, fills);
      });
    }
  });

  group('US-61-AC2: phần III', () {
    for (final (marks, value) in [
      (['1', '2', '3', '4'], '1234'),
      (['5', '', '', ''], '5'),
      (['', '', '', '5'], '5'),
      (['', '0', ',', '5'], '0,5'),
      (['0', ',', '5', ''], '0,5'),
      (['-', '1', ',', '5'], '-1,5'),
      (['', '1', '2', ''], '12'),
      (['0', '0', '0', ''], '000'),
    ]) {
      test('${marks.map((m) => m.isEmpty ? '·' : m).join()} → $value', () {
        final r = _read(marks);
        expect(r.status, ShortAnswerStatus.complete);
        expect(r.value, value);
      });
    }

    test('mọi cột trống là bỏ trống', () {
      final r = _read(['', '', '', '']);
      expect(r.status, ShortAnswerStatus.blank);
      expect(r.value, isNull);
    });

    for (final (why, marks) in [
      ('cột trống ở giữa', ['1', '', '2', '']),
      ('hai cột trống ở giữa', ['1', '', '', '2']),
      ('dấu trừ cách số', ['-', '', '5', '']),
      ('tô nhiều ô ở một cột', ['1', '23', '', '']),
      ('tô nhiều ô ở cột cuối', ['1', '2', '3', '45']),
      ('bắt đầu bằng dấu phẩy', ['', ',', '5', '']),
      ('kết thúc bằng dấu phẩy', ['', '1', ',', '']),
      ('hai dấu phẩy', ['1', ',', ',', '5']),
      ('chỉ có dấu trừ', ['-', '', '', '']),
      ('dấu trừ rồi dấu phẩy', ['-', ',', '5', '']),
    ]) {
      test('$why → cần xem lại, không đoán', () {
        final r = _read(marks);
        expect(r.status, ShortAnswerStatus.needsReview);
        expect(r.value, isNull);
      });
    }

    test('ô sát ngưỡng ở bất kỳ cột nào → cần xem lại', () {
      for (var c = 0; c < 4; c++) {
        // Cột sát ngưỡng ở đầu hay cuối không phải là cột trống.
        final alone = [for (var i = 0; i < 4; i++) i == c ? '' : '${i + 1}'];
        final r = _read(alone, unsure: {c: '7'});
        expect(r.status, ShortAnswerStatus.needsReview, reason: 'cột $c');
        expect(r.value, isNull);
        expect(r.columns[c].status, MarkStatus.needsReview);
      }
      final beside = _read(['1', '2', '', ''], unsure: {1: '7'});
      expect(beside.status, ShortAnswerStatus.needsReview);
    });

    group('vết rất nhạt, dưới mức trống của phiếu', () {
      List<List<(int, double)>> columns(
        List<String> marks,
        int column,
        double Function(int symbol) fill,
      ) => [
        for (final (c, m) in marks.indexed)
          if (c == column)
            [for (final (s, _) in _column(c, '')) (s, fill(s))]
          else
            _column(c, m),
      ];

      test('ở cột đầu, cột cuối hay câu bỏ trống → cần xem lại', () {
        for (final (marks, column) in [
          (['1', '2', '', ''], 2),
          (['', '1', '2', ''], 0),
          (['', '', '', ''], 3),
        ]) {
          final r = readShortAnswer(
            1,
            columns(marks, column, (s) => s == 5 ? _empty + 0.06 : _empty),
            _t,
          );
          expect(r.status, ShortAnswerStatus.needsReview, reason: '$marks');
          expect(r.value, isNull);
          expect(r.columns[column].status, MarkStatus.needsReview);
        }
      });

      test('nhiễu giấy hay bóng tối dần qua cột vẫn là trống', () {
        for (final fill in <double Function(int)>[
          (s) => _empty + (s == 5 ? 0.03 : 0),
          (s) => _empty + s * 0.006,
        ]) {
          final r = readShortAnswer(
            1,
            columns(['1', '2', '', ''], 2, fill),
            _t,
          );
          expect(r.value, '12');
        }
      });
    });

    test('mọi tổ hợp cột: chỉ ra đáp số khi liền nhau và viết được', () {
      final perColumn = [
        for (var c = 0; c < 4; c++)
          [
            '',
            for (final (s, _) in _column(c, '')) ShortAnswerBubble.symbols[s],
          ],
      ];
      var complete = 0;
      for (final a in perColumn[0]) {
        for (final b in perColumn[1]) {
          for (final c in perColumn[2]) {
            for (final d in perColumn[3]) {
              final r = _read([a, b, c, d]);
              final spaced = [a, b, c, d].map((s) => s.isEmpty ? ' ' : s);
              final text = spaced.join().trim();
              final want = text.isEmpty
                  ? ShortAnswerStatus.blank
                  : RegExp(r'^-?\d+(,\d+)?$').hasMatch(text)
                  ? ShortAnswerStatus.complete
                  : ShortAnswerStatus.needsReview;
              if (r.status != want) fail('"$text": ${r.status}, muốn $want');
              if (want == ShortAnswerStatus.complete) {
                complete++;
                if (r.value != text) fail('"$text" đọc ra ${r.value}');
              }
            }
          }
        }
      }
      expect(complete, greaterThan(10000));
    });

    test('giữ ký tự và độ tô từng cột để xem lại', () {
      final r = _read(['-', '4', '', '']);
      expect(r.columns, hasLength(4));
      expect(r.columns[0].symbol, 10);
      expect(r.columns[1].symbol, 4);
      expect(r.columns[2].status, MarkStatus.blank);
      // Cột đầu có dấu trừ, cột hai có dấu phẩy, cột cuối chỉ có chữ số.
      expect(r.columns.map((c) => c.fills.length), [11, 11, 11, 10]);
    });
  });
}
