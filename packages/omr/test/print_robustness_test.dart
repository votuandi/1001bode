// US-22-AC2: phiếu in co tới 5% ("Vừa trang") hoặc photo 2 lần vẫn chấm đúng.
//
// Ảnh ở đây là ảnh tổng hợp vẽ từ SheetLayout rồi giả lập in co, photo và
// chụp. Chúng kiểm rằng bộ chấm không phụ thuộc kích thước tuyệt đối của
// phiếu và chịu được suy giảm điển hình của máy photo. Kết luận trên giấy
// thật nằm trong `docs/print-test.md` (chủ dự án đo).

import 'dart:math' as math;

import 'package:dartcv4/dartcv.dart' as cv;
import 'package:omr/omr.dart';
import 'package:test/test.dart';

import 'support/synthetic_sheet.dart';

const _questionCount = 40;
final _layout = layoutFor(questionCount: _questionCount);
final _payload = SheetQrPayload(
  shortId: 'PRT022',
  variantCode: '132',
  questionCount: _questionCount,
);

Map<int, int> _answers(int seed) {
  final rng = math.Random(seed);
  return {
    for (var q = 1; q <= _questionCount; q++)
      if (rng.nextInt(8) != 0) q: rng.nextInt(4),
  };
}

/// Vẽ phiếu, áp các bước in/photo [steps] lần lượt, chụp, chấm.
ScanResult _scan({
  required SheetMarks marks,
  List<cv.Mat Function(cv.Mat)> steps = const [],
  double tiltDeg = 8,
  double rotationDeg = 2,
}) {
  var page = renderSheet(
    layout: _layout,
    qrText: _payload.encode(),
    marks: marks,
  );
  try {
    for (final step in steps) {
      final next = step(page);
      page.dispose();
      page = next;
    }
    return scanImage(
      photograph(page, tiltDeg: tiltDeg, rotationDeg: rotationDeg),
      includeWarpedImage: false,
    );
  } finally {
    page.dispose();
  }
}

/// Mọi câu, SBD và mã đề đọc đúng, không câu nào "cần xem lại".
void _expectExact(ScanResult result, Map<int, int> answers, String sbd) {
  expect(result, isA<ScanSuccess>(), reason: '$result');
  final r = result as ScanSuccess;
  expect(r.payload, _payload);
  expect(r.variantCode, '132');
  expect(r.variantCodeSource, VariantCodeSource.qr);
  expect(r.studentId.status, DigitFieldStatus.complete);
  expect(r.studentId.value, sbd);
  expect(r.questions, hasLength(_questionCount));
  for (final q in r.questions) {
    final expected = answers[q.question];
    if (expected == null) {
      expect(q.status, MarkStatus.blank, reason: 'câu ${q.question}');
    } else {
      expect(q.status, MarkStatus.marked, reason: 'câu ${q.question}');
      expect(q.choice, expected, reason: 'câu ${q.question}');
    }
  }
}

cv.Mat Function(cv.Mat) _shrink(double sx, [double? sy]) =>
    (p) => shrinkOnPage(p, scaleX: sx, scaleY: sy);

cv.Mat Function(cv.Mat) _copy(int seed, {double scale = 0.99}) =>
    (p) => photocopy(
      p,
      seed: seed,
      scale: scale,
      rotationDeg: seed.isEven ? 0.4 : -0.5,
      shiftMm: seed.isEven ? (1.0, -0.8) : (-1.2, 1.5),
    );

void main() {
  group('US-22-AC2: phiếu co tới 5% vẫn chấm đúng', () {
    final cases = <(String, double, double?)>[
      ('co đều 3%', 0.97, null),
      ('co đều 5%', 0.95, null),
      ('co ngang 5%, dọc 3%', 0.95, 0.97),
      ('co ngang 2%, dọc 5%', 0.98, 0.95),
    ];
    for (final (i, (name, sx, sy)) in cases.indexed) {
      test(name, () {
        final answers = _answers(100 + i);
        _expectExact(
          _scan(
            marks: SheetMarks(answers: answers, studentId: '204816'),
            steps: [_shrink(sx, sy)],
          ),
          answers,
          '204816',
        );
      });
    }
  });

  group('US-22-AC2: photo 2 lần vẫn chấm đúng', () {
    test('bút bi, photo 2 lần', () {
      final answers = _answers(200);
      _expectExact(
        _scan(
          marks: SheetMarks(answers: answers, studentId: '730159'),
          steps: [_copy(1), _copy(2, scale: 1.005)],
        ),
        answers,
        '730159',
      );
    });

    test('bút chì, photo 2 lần', () {
      final answers = _answers(201);
      _expectExact(
        _scan(
          marks: SheetMarks(answers: answers, studentId: '048263', gray: 120),
          steps: [_copy(3), _copy(4)],
        ),
        answers,
        '048263',
      );
    });

    // Máy photo chỉnh rất đậm (tương phản ×1,6 mỗi lần, nền xám, nhiều hạt):
    // trên ảnh tổng hợp, ArUco mặc định có thể mất marker. Yêu cầu tối thiểu
    // ở đây: chấm đúng hoàn toàn hoặc từ chối rõ ràng, không lỗi im lặng.
    // Ngưỡng hiện tại và việc cần làm ghi ở docs/print-test.md (rủi ro R1).
    test('máy photo rất đậm: đúng hoàn toàn hoặc từ chối, không đoán', () {
      final answers = _answers(203);
      cv.Mat harsh(cv.Mat p, int seed) => photocopy(
        p,
        seed: seed,
        scale: 1.01,
        rotationDeg: seed.isEven ? 0.8 : -0.7,
        shiftMm: (2, -2),
        blurSigmaMm: 0.2,
        gain: 1.6,
        paperGray: 225,
        tonerNoise: 10,
        speckleDensity: 1.5e-3,
      );
      final r = _scan(
        marks: SheetMarks(answers: answers, studentId: '660042', gray: 120),
        steps: [(p) => harsh(p, 11), (p) => harsh(p, 12)],
      );
      if (r is ScanFailure) {
        expect(r.error, ScanErrorCode.markerNotFound, reason: '$r');
      } else {
        _expectExact(r, answers, '660042');
      }
    });

    test('phiếu trắng photo 2 lần rồi mới tô (phiếu phát cho học sinh)', () {
      // Giáo viên photo phiếu trắng, học sinh tô lên bản photo. Hai lần photo
      // ở đây chỉ làm suy giảm tông (không lệch hình) để vết tô trùng ô.
      final answers = _answers(202);
      var blank = renderSheet(layout: _layout, qrText: _payload.encode());
      for (final seed in [5, 6]) {
        final next = photocopy(
          blank,
          seed: seed,
          scale: 1,
          rotationDeg: 0,
          shiftMm: (0, 0),
        );
        blank.dispose();
        blank = next;
      }
      final layer = _marksLayer(
        SheetMarks(answers: answers, studentId: '551177'),
      );
      final page = cv.min(blank, layer);
      try {
        _expectExact(
          scanImage(photograph(page, tiltDeg: -6), includeWarpedImage: false),
          answers,
          '551177',
        );
      } finally {
        for (final m in [blank, layer, page]) {
          m.dispose();
        }
      }
    });
  });

  group('US-22-AC2: co 5% rồi photo 2 lần', () {
    test('Vừa trang 95% và photo 2 lần', () {
      final answers = _answers(300);
      _expectExact(
        _scan(
          marks: SheetMarks(answers: answers, studentId: '902468'),
          steps: [_shrink(0.95), _copy(7), _copy(8, scale: 0.995)],
          tiltDeg: 12,
          rotationDeg: -3,
        ),
        answers,
        '902468',
      );
    });

    test('tô nhiều ô và bỏ trống vẫn báo đúng, không lỗi im lặng', () {
      final answers = _answers(301)..remove(5);
      final r = _scan(
        marks: SheetMarks(
          answers: answers,
          extraMarks: const {
            12: [2],
          },
          studentId: '135790',
        ),
        steps: [_shrink(0.95), _copy(9), _copy(10)],
      );
      expect(r, isA<ScanSuccess>(), reason: '$r');
      final s = r as ScanSuccess;
      expect(s.questions[4].status, MarkStatus.blank);
      final q12 = s.questions[11];
      if (answers[12] == 2) {
        expect(q12.status, MarkStatus.marked);
        expect(q12.choice, 2);
      } else {
        expect(q12.status, MarkStatus.multiple);
        expect(q12.choice, isNull);
      }
    });
  });
}

/// Ảnh chỉ có vết tô [marks] trên nền trắng, cùng khổ với phiếu.
cv.Mat _marksLayer(SheetMarks marks) {
  final plain = renderSheet(layout: _layout, qrText: null);
  final marked = renderSheet(layout: _layout, qrText: null, marks: marks);
  final diff = cv.absDiff(plain, marked);
  // 255 ở chỗ hai ảnh giống nhau, 0 ở vết tô.
  final (_, keep) = cv.threshold(diff, 20, 255, cv.THRESH_BINARY_INV);
  final layer = cv.max(marked, keep);
  for (final m in [plain, marked, diff, keep]) {
    m.dispose();
  }
  return layer;
}
