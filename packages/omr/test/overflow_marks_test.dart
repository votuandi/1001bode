// Tô tràn ra ngoài viền ô so với bóng đổ (US-61, review vòng 1), trên ảnh
// TỔNG HỢP. Vết tô đậm tràn viền trên giấy sáng phải đọc được; ô tối vì bóng
// thì không bao giờ thành kết quả chắc chắn.

import 'dart:typed_data';

import 'package:dartcv4/dartcv.dart' as cv;
import 'package:omr/omr.dart';
import 'package:test/test.dart';

import 'support/synthetic_sheet.dart';

const _counts = SheetPartCounts(
  multipleChoice: 40,
  trueFalse: 8,
  shortAnswer: 6,
);
final _v1 = layoutFor(questionCount: 40);
final _v2 = layoutForParts(_counts);

String _qr(SheetLayout layout) => layout.version == SheetV1.version
    ? SheetQrPayload(
        shortId: 'ABC234',
        variantCode: '101',
        questionCount: 40,
      ).encode()
    : SheetQrPayload.threeParts(
        shortId: 'ABC234',
        variantCode: '101',
        partCounts: _counts,
      ).encode();

/// Đáp số phần III của câu [q]: bốn chữ số khác nhau.
String _short(int q) => [for (var c = 0; c < 4; c++) (q + c * 3) % 10].join();

/// Câu I.q tô ô `choice(q)`, phần II xen kẽ Đúng/Sai, phần III đủ bốn cột.
SheetMarks _marks(
  SheetLayout layout, {
  required int gray,
  required double radius,
  int Function(int q)? choice,
}) => SheetMarks(
  answers: {for (var q = 1; q <= 40; q++) q: (choice ?? (q) => q % 4)(q)},
  studentId: '012345',
  gray: gray,
  radiusFraction: radius,
  named: {
    for (final block in layout.trueFalseBlocks)
      for (final (s, letter) in TrueFalseBubble.statementLetters.indexed)
        'trueFalse.q${block.question}.$letter.${s.isEven}': gray,
    for (final block in layout.shortAnswerBlocks)
      for (var c = 0; c < 4; c++)
        'shortAnswer.q${block.question}.c$c.s${_short(block.question)[c]}':
            gray,
  },
);

ScanSuccess _scan(
  SheetLayout layout,
  SheetMarks marks, {
  void Function(cv.Mat page)? shade,
}) {
  final page = renderSheet(layout: layout, qrText: _qr(layout), marks: marks);
  final Uint8List photo;
  try {
    shade?.call(page);
    photo = photograph(page, tiltDeg: 10, seed: 7);
  } finally {
    page.dispose();
  }
  final r = scanImage(photo, includeWarpedImage: false);
  if (r is! ScanSuccess) fail('expected success, got $r');
  return r;
}

/// Làm tối vùng [rect] (mm) còn `1 - strength`, mép sắc: bóng hẹp mà bước
/// cân bằng sáng không bù được.
void Function(cv.Mat) _shadow(MmRect rect, double strength) => (page) {
  final region = page.region(
    cv.Rect(
      (rect.left * 8).round(),
      (rect.top * 8).round(),
      (rect.width * 8).round(),
      (rect.height * 8).round(),
    ),
  );
  final dark = region.convertTo(cv.MatType.CV_8UC1, alpha: 1 - strength);
  dark.copyTo(region);
  dark.dispose();
  region.dispose();
};

void main() {
  group('tô tràn viền trên giấy sáng đọc như tô trong ô', () {
    for (final layout in [_v1, _v2]) {
      for (final radius in [1.35, 1.5, 1.8]) {
        for (final gray in [35, 90, 130, 170, 195]) {
          test('v${layout.version}, r=$radius, xám $gray', () {
            final r = _scan(layout, _marks(layout, gray: gray, radius: radius));
            expect(r.studentId.value, '012345');
            expect(
              [for (final q in r.questions) q.choice],
              [for (var q = 1; q <= 40; q++) q % 4],
            );
            expect(
              [
                for (final q in r.trueFalse)
                  for (final s in q.statements) s.isTrue,
              ],
              [
                for (final _ in layout.trueFalseBlocks) ...[
                  true, false, true, false, //
                ],
              ],
            );
            expect(
              [for (final q in r.shortAnswers) q.value],
              [for (final b in layout.shortAnswerBlocks) _short(b.question)],
            );
          });
        }
      }
    }
  });

  test('hai câu liền nhau cùng đáp án, vết tràn dính nhau', () {
    for (final layout in [_v1, _v2]) {
      for (final radius in [1.35, 1.5]) {
        final r = _scan(
          layout,
          _marks(layout, gray: 90, radius: radius, choice: (_) => 1),
        );
        expect(
          [for (final q in r.questions) q.choice],
          everyElement(1),
          reason: 'v${layout.version} r=$radius',
        );
      }
    }
  });

  test('vết tràn lấp sang ô bên cạnh: không bao giờ chắc chắn sai', () {
    for (final layout in [_v1, _v2]) {
      for (final radius in [2.0, 2.3, 2.6, 3.0]) {
        for (final gray in [35, 130, 195]) {
          final r = _scan(layout, _marks(layout, gray: gray, radius: radius));
          for (final q in r.questions) {
            if (q.status != MarkStatus.marked) continue;
            expect(q.choice, q.question % 4, reason: 'r=$radius xám $gray');
          }
          for (final (i, q) in r.shortAnswers.indexed) {
            if (q.status != ShortAnswerStatus.complete) continue;
            expect(q.value, _short(i + 1), reason: 'r=$radius xám $gray');
          }
        }
      }
    }
  });

  group('ô tối vì bóng hẹp trên phiếu tô nhạt', () {
    // Phiếu tô nhạt, câu 1–10 bỏ trống rồi phủ bóng: ô nào trong 10 câu đó
    // đọc thành "đã tô" là lỗi im lặng.
    void expectNoSilent(
      SheetLayout layout,
      String name,
      MmRect Function(Bubble b) rect,
    ) {
      final base = _marks(layout, gray: 180, radius: 0.92);
      final marks = SheetMarks(
        answers: {
          for (final e in base.answers.entries)
            if (e.key > 10) e.key: e.value,
        },
        studentId: '012345',
        gray: 180,
      );
      final target = layout.bubblesForQuestion(5)[1];
      for (final strength in [0.2, 0.3, 0.45]) {
        final r = _scan(layout, marks, shade: _shadow(rect(target), strength));
        expect(
          [
            for (final q in r.questions.take(10))
              if (q.status == MarkStatus.marked) q.question,
          ],
          isEmpty,
          reason: 'v${layout.version} $name $strength',
        );
      }
    }

    MmRect box(Bubble b, double l, double t, double r, double bottom) =>
        MmRect.fromLTRB(
          b.center.x + l * b.radius,
          b.center.y + t * b.radius,
          b.center.x + r * b.radius,
          b.center.y + bottom * b.radius,
        );

    for (final layout in [_v1, _v2]) {
      for (final w in [0.95, 1.1, 1.25, 1.35, 1.45, 1.6, 1.8, 2.2]) {
        test('v${layout.version}, nửa bề rộng $w', () {
          expectNoSilent(layout, 'dải dọc', (b) => box(b, -w, -9, w, 9));
          expectNoSilent(layout, 'dải ngang', (b) => box(b, -9, -w, 9, w));
          expectNoSilent(layout, 'đầu bút', (b) => box(b, -w, -w, w, 9));
          expectNoSilent(layout, 'góc bóng', (b) => box(b, -w, -w, 9, 9));
        });
      }
    }
  });
}
