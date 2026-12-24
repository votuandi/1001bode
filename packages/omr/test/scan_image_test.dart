// Bộ chấm trên ảnh tổng hợp vẽ từ SheetLayout. Kiểm luồng xử lý và mã lỗi
// trên máy dev; độ chính xác trên ảnh chụp thật thuộc bộ hồi quy US-06.

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:dartcv4/dartcv.dart' as cv;
import 'package:omr/omr.dart';
import 'package:test/test.dart';

import 'support/synthetic_sheet.dart';

const _questionCount = 20;
final _layout = layoutFor(questionCount: _questionCount);
final _payload = SheetQrPayload(
  shortId: 'ABC123',
  variantCode: '101',
  questionCount: _questionCount,
);

/// Đáp án tô theo seed; khoảng 1/7 số câu bỏ trống.
Map<int, int> _answers(int seed, {int questionCount = _questionCount}) {
  final rng = math.Random(seed);
  return {
    for (var q = 1; q <= questionCount; q++)
      if (rng.nextInt(7) != 0) q: rng.nextInt(4),
  };
}

Uint8List _photo({
  SheetLayout? layout,
  String? qrText,
  bool noQr = false,
  SheetMarks marks = const SheetMarks(),
  void Function(cv.Mat page)? edit,
  List<int>? markerIds,
  double rotationDeg = 0,
  double tiltDeg = 0,
  double yawDeg = 0,
  double blurSigma = 0,
  double lightFalloff = 0.3,
  int width = 1500,
  int height = 2000,
}) {
  final page = renderSheet(
    layout: layout ?? _layout,
    qrText: noQr ? null : (qrText ?? _payload.encode()),
    marks: marks,
    markerIds: markerIds,
  );
  try {
    edit?.call(page);
    return photograph(
      page,
      rotationDeg: rotationDeg,
      tiltDeg: tiltDeg,
      yawDeg: yawDeg,
      blurSigma: blurSigma,
      lightFalloff: lightFalloff,
      width: width,
      height: height,
    );
  } finally {
    page.dispose();
  }
}

ScanSuccess _expectSuccess(ScanResult r) {
  expect(r, isA<ScanSuccess>(), reason: '$r');
  return r as ScanSuccess;
}

void _expectAnswers(ScanSuccess r, Map<int, int> answers) {
  expect(r.questions, hasLength(r.layout.questionCount));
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

void main() {
  group('US-05-AC1: ảnh rõ, đủ sáng, nghiêng ≤ 30°', () {
    // 10 ảnh: nghiêng trước/sau và trái/phải tới 30°, xoay nhẹ trong mặt
    // phẳng, ánh sáng lệch, nhiễu, JPEG.
    final poses = <(double tilt, double yaw, double rot)>[
      (0, 0, 0),
      (10, 0, 3),
      (20, 0, -4),
      (30, 0, 0),
      (-30, 0, 2),
      (0, 20, -2),
      (0, -30, 5),
      (15, 15, -6),
      (-20, 20, 8),
      (25, -15, -8),
    ];
    for (final (i, (tilt, yaw, rot)) in poses.indexed) {
      test('ảnh ${i + 1}: nghiêng $tilt°, lệch $yaw°, xoay $rot°', () {
        final answers = _answers(i);
        final r = _expectSuccess(
          scanImage(
            _photo(
              marks: SheetMarks(answers: answers, studentId: '012345'),
              tiltDeg: tilt,
              yawDeg: yaw,
              rotationDeg: rot,
            ),
          ),
        );
        expect(r.payload, _payload);
        expect(r.variantCode, '101');
        expect(r.variantCodeSource, VariantCodeSource.qr);
        expect(r.studentId.status, DigitFieldStatus.complete);
        expect(r.studentId.value, '012345');
        _expectAnswers(r, answers);
        expect(r.needsReview, isFalse);
        expect(r.warpedImage, isNotNull);
      });
    }

    test('phiếu 60 câu đọc đủ 60 câu', () {
      final layout = layoutFor(questionCount: 60);
      final payload = SheetQrPayload(
        shortId: 'XYZ789',
        variantCode: '7',
        questionCount: 60,
      );
      final answers = _answers(99, questionCount: 60);
      final r = _expectSuccess(
        scanImage(
          _photo(
            layout: layout,
            qrText: payload.encode(),
            marks: SheetMarks(answers: answers, studentId: '999999'),
            tiltDeg: 15,
          ),
        ),
      );
      expect(r.payload, payload);
      _expectAnswers(r, answers);
    });
  });

  group('US-05-AC2: phiếu xoay vẫn đọc đúng nhờ ID marker', () {
    for (final rot in [90.0, 180.0, 270.0, -90.0]) {
      test('xoay $rot°', () {
        final answers = _answers(rot.round());
        final r = _expectSuccess(
          scanImage(
            _photo(
              marks: SheetMarks(answers: answers, studentId: '543210'),
              rotationDeg: rot,
              tiltDeg: 10,
            ),
          ),
        );
        expect(r.payload, _payload);
        expect(r.studentId.value, '543210');
        _expectAnswers(r, answers);
      });
    }
  });

  group('US-05-AC3: mã lỗi rõ ràng, không trả kết quả câu', () {
    test('che một marker → MARKER_NOT_FOUND kèm ID marker thiếu', () {
      final r = scanImage(
        _photo(
          marks: SheetMarks(answers: _answers(1)),
          edit: (page) => coverRect(page, _layout.markers[2].rect),
        ),
      );
      expect(r, isA<ScanFailure>());
      final f = r as ScanFailure;
      expect(f.error, ScanErrorCode.markerNotFound);
      expect(f.error.code, 'MARKER_NOT_FOUND');
      expect(f.missingMarkerIds, [2]);
    });

    test('ngón tay tối che marker → MARKER_NOT_FOUND', () {
      final r = scanImage(
        _photo(
          edit: (page) => coverRect(page, _layout.markers[0].rect, gray: 70),
        ),
      );
      expect((r as ScanFailure).error, ScanErrorCode.markerNotFound);
      expect(r.missingMarkerIds, [0]);
    });

    test('ảnh không có phiếu → MARKER_NOT_FOUND', () {
      final r = scanImage(generateBlankImage(width: 1200, height: 1600));
      expect((r as ScanFailure).error, ScanErrorCode.markerNotFound);
      expect(r.missingMarkerIds, [0, 1, 2, 3]);
    });

    test('QR sai checksum → QR_INVALID, không chấm theo mã đề đoán', () {
      final good = _payload.encode();
      final bad = '${good.substring(0, good.length - 4)}0000';
      final r = scanImage(
        _photo(
          qrText: bad,
          marks: SheetMarks(answers: _answers(2), variantGrid: '101'),
        ),
      );
      expect((r as ScanFailure).error, ScanErrorCode.qrInvalid);
      expect(r.error.code, 'QR_INVALID');
    });

    test('QR không phải của ứng dụng → QR_INVALID', () {
      final r = scanImage(_photo(qrText: 'https://example.com'));
      expect((r as ScanFailure).error, ScanErrorCode.qrInvalid);
    });

    test('không có QR và lưới mã đề trống → QR_INVALID', () {
      final r = scanImage(
        _photo(noQr: true, marks: SheetMarks(answers: _answers(3))),
      );
      expect((r as ScanFailure).error, ScanErrorCode.qrInvalid);
    });

    test('QR phiên bản bố cục lạ (checksum đúng) → LAYOUT_UNKNOWN', () {
      const body = '1001|v9|ABC123|101|20';
      final r = scanImage(_photo(qrText: '$body|${sheetQrChecksum(body)}'));
      expect((r as ScanFailure).error, ScanErrorCode.layoutUnknown);
      expect(r.error.code, 'LAYOUT_UNKNOWN');
    });

    group('phiếu 3 phần (v2) chưa chấm được → LAYOUT_UNKNOWN', () {
      const counts = SheetPartCounts(
        multipleChoice: 12,
        trueFalse: 4,
        shortAnswer: 6,
      );
      final v2 = layoutForParts(counts);
      final qr = SheetQrPayload.threeParts(
        shortId: 'ABC123',
        variantCode: '101',
        partCounts: counts,
      ).encode();
      void expectRefused(Uint8List photo) {
        final r = scanImage(photo);
        expect(r, isA<ScanFailure>());
        expect((r as ScanFailure).error, ScanErrorCode.layoutUnknown);
      }

      test('QR đọc được', () => expectRefused(_photo(layout: v2, qrText: qr)));

      test('QR hỏng, lưới mã đề trống', () {
        expectRefused(_photo(layout: v2, noQr: true));
      });

      // Đọc theo toạ độ v1 thì 444 thành 333, 555 thành 444, 999 thành 777.
      for (final code in ['101', '444', '555', '999']) {
        test('QR hỏng, lưới mã đề tô $code', () {
          expectRefused(
            _photo(
              layout: v2,
              noQr: true,
              marks: SheetMarks(studentId: '444555', variantGrid: code),
            ),
          );
        });
      }

      test('phiếu xoay ngược, QR hỏng', () {
        expectRefused(
          _photo(
            layout: v2,
            noQr: true,
            marks: const SheetMarks(variantGrid: '444'),
            rotationDeg: 180,
          ),
        );
      });

      test('QR v2 trên phiếu mang marker v1', () {
        expectRefused(_photo(qrText: qr));
      });
    });

    test('QR số câu ngoài 1–60 (checksum đúng) → LAYOUT_UNKNOWN', () {
      const body = '1001|v1|ABC123|101|75';
      final r = scanImage(_photo(qrText: '$body|${sheetQrChecksum(body)}'));
      expect((r as ScanFailure).error, ScanErrorCode.layoutUnknown);
    });

    test('marker không thuộc bộ ID của phiếu → LAYOUT_UNKNOWN', () {
      final r = scanImage(_photo(markerIds: [10, 11, 12, 13]));
      expect((r as ScanFailure).error, ScanErrorCode.layoutUnknown);
    });

    test('ảnh mờ (marker vẫn tìm thấy) → IMAGE_TOO_BLURRY', () {
      final r = scanImage(
        _photo(marks: SheetMarks(answers: _answers(4)), blurSigma: 2.6),
      );
      expect((r as ScanFailure).error, ScanErrorCode.imageTooBlurry);
      expect(r.error.code, 'IMAGE_TOO_BLURRY');
    });

    test('ảnh mờ đến mức mất marker → IMAGE_TOO_BLURRY', () {
      final r = scanImage(
        _photo(marks: SheetMarks(answers: _answers(5)), blurSigma: 4),
      );
      expect((r as ScanFailure).error, ScanErrorCode.imageTooBlurry);
      final r2 = scanImage(_photo(blurSigma: 12));
      expect((r2 as ScanFailure).error, ScanErrorCode.imageTooBlurry);
    });

    test('bytes không phải ảnh → IMAGE_UNREADABLE, không ném lỗi', () {
      final r = scanImage(Uint8List.fromList(List.filled(64, 7)));
      expect((r as ScanFailure).error, ScanErrorCode.imageUnreadable);
      expect(
        (scanImage(Uint8List(0)) as ScanFailure).error,
        ScanErrorCode.imageUnreadable,
      );
    });

    test('ảnh hơi mờ nhưng còn đọc được không bị từ chối', () {
      final answers = _answers(6);
      final r = _expectSuccess(
        scanImage(_photo(marks: SheetMarks(answers: answers), blurSigma: 1)),
      );
      _expectAnswers(r, answers);
    });
  });

  group('QR hỏng: dự phòng bằng lưới mã đề', () {
    test('không có QR, lưới mã đề tô 101 → mã đề từ lưới, cần xem lại', () {
      final answers = _answers(7);
      final r = _expectSuccess(
        scanImage(
          _photo(
            noQr: true,
            marks: SheetMarks(answers: answers, variantGrid: '101'),
          ),
        ),
      );
      expect(r.payload, isNull);
      expect(r.variantCode, '101');
      expect(r.variantCodeSource, VariantCodeSource.grid);
      expect(r.needsReview, isTrue);
      // Không có QR thì không biết số câu: đọc đủ 60, phiên gọi cắt theo CSDL.
      expect(r.questions, hasLength(SheetV1.maxQuestions));
      for (final q in r.questions.take(_questionCount)) {
        expect(q.choice, answers[q.question], reason: 'câu ${q.question}');
      }
      for (final q in r.questions.skip(_questionCount)) {
        expect(q.status, MarkStatus.blank);
      }
    });
  });

  group('US-05-AC4: ngưỡng tô Otsu theo từng phiếu', () {
    test('bút chì nhạt và bút bi đậm đều đọc đúng, ngưỡng khác nhau', () {
      final answers = _answers(8);
      ScanSuccess scan(int gray) => _expectSuccess(
        scanImage(
          _photo(
            marks: SheetMarks(answers: answers, gray: gray, studentId: '1234'),
            tiltDeg: 15,
          ),
        ),
      );
      final pen = scan(30);
      final pencil = scan(140);
      _expectAnswers(pen, answers);
      _expectAnswers(pencil, answers);
      expect(pencil.threshold.threshold, lessThan(pen.threshold.threshold));
      // Một ô tô bút chì trên phiếu này nằm dưới vùng "chắc chắn tô" của
      // phiếu bút bi: một hằng số chung không đọc đúng cả hai phiếu.
      final pencilFill = pencil.questions
          .firstWhere((q) => q.choice != null)
          .fills
          .reduce(math.max);
      expect(classifyFill(pencilFill, pen.threshold), isNot(FillClass.filled));
    });

    test('SBD thiếu chữ số giữa → cần xem lại', () {
      final page = renderSheet(
        layout: _layout,
        qrText: _payload.encode(),
        marks: const SheetMarks(answers: {1: 0}, studentId: '12'),
      );
      // Tô thêm cột 4 (chữ số thứ 4), bỏ trống cột 3.
      final bubble = _layout.studentIdGrid.bubbles.firstWhere(
        (b) => b.column == 3 && b.digit == 5,
      );
      coverRect(
        page,
        MmRect.centered(
          bubble.center,
          bubble.radius * 1.6,
          bubble.radius * 1.6,
        ),
        gray: 35,
      );
      final r = _expectSuccess(scanImage(photograph(page)));
      page.dispose();
      expect(r.studentId.status, DigitFieldStatus.needsReview);
      expect(r.studentId.value, isNull);
      expect(r.needsReview, isTrue);
    });

    test('tô nhiều ô → tô nhiều; tẩy chưa sạch → cần xem lại', () {
      final r = _expectSuccess(
        scanImage(
          _photo(
            marks: const SheetMarks(
              answers: {1: 0, 2: 1, 3: 2, 4: 3},
              extraMarks: {
                2: [3],
              },
              faint: {3: 0},
            ),
          ),
        ),
      );
      expect(r.questions[0].status, MarkStatus.marked);
      expect(r.questions[1].status, MarkStatus.multiple);
      expect(r.questions[1].choice, isNull);
      expect(r.questions[2].status, MarkStatus.needsReview);
      expect(r.questions[2].choice, isNull);
      expect(r.questions[3].choice, 3);
      expect(r.questions[4].status, MarkStatus.blank);
      expect(r.needsReview, isTrue);
    });

    test('phiếu không tô ô nào → mọi câu trống, không đoán', () {
      final r = _expectSuccess(scanImage(_photo()));
      expect(r.threshold.hasMarks, isFalse);
      expect(r.questions.every((q) => q.status == MarkStatus.blank), isTrue);
      expect(r.studentId.status, DigitFieldStatus.empty);
    });
  });

  group('vết rõ hơn mức ô trống không bị bỏ qua (review round 1)', () {
    void cross(cv.Mat page, Bubble b) {
      const ppm = 8.0;
      final r = b.radius * 0.8;
      for (final (dx, dy) in [(1.0, 1.0), (1.0, -1.0)]) {
        final p1 = cv.Point(
          ((b.center.x - r * dx) * ppm).round(),
          ((b.center.y - r * dy) * ppm).round(),
        );
        final p2 = cv.Point(
          ((b.center.x + r * dx) * ppm).round(),
          ((b.center.y + r * dy) * ppm).round(),
        );
        // Bút bi mảnh ~0,4 mm.
        cv.line(page, p1, p2, cv.Scalar.all(40), thickness: 3);
        p1.dispose();
        p2.dispose();
      }
    }

    test('đánh X bằng bút mảnh cạnh các ô tô đậm → cần xem lại, không trống '
        'và không chấm ô đậm cùng câu', () {
      final answers = {for (var q = 1; q <= 18; q++) q: q % 4};
      final r = _expectSuccess(
        scanImage(
          _photo(
            marks: SheetMarks(answers: answers, studentId: '123456'),
            edit: (page) {
              cross(page, _layout.bubblesForQuestion(19)[2]);
              // Câu 5 đã tô đậm ô B (5 % 4 = 1), thêm X ở ô D.
              cross(page, _layout.bubblesForQuestion(5)[3]);
            },
          ),
        ),
      );
      expect(r.questions[18].status, MarkStatus.needsReview);
      expect(r.questions[4].status, MarkStatus.needsReview);
      expect(r.questions[4].choice, isNull);
      expect(r.questions[19].status, MarkStatus.blank);
      expect(r.needsReview, isTrue);
    });

    test('cả phiếu tô rất nhạt (xám 210) → cần xem lại, không ra 0 điểm im '
        'lặng', () {
      final answers = _answers(11);
      final r = _expectSuccess(
        scanImage(
          _photo(
            marks: SheetMarks(answers: answers, gray: 210, studentId: '123456'),
          ),
        ),
      );
      for (final q in r.questions) {
        if (answers.containsKey(q.question)) {
          expect(q.status, MarkStatus.needsReview, reason: 'câu ${q.question}');
        }
      }
      expect(r.studentId.status, DigitFieldStatus.needsReview);
      expect(r.needsReview, isTrue);
    });
  });

  test('US-05-AC5 (máy dev): ảnh 12 MP xử lý ≤ 1,5 giây', () {
    final answers = _answers(9);
    final bytes = _photo(
      marks: SheetMarks(answers: answers, studentId: '000111'),
      tiltDeg: 20,
      width: 3000,
      height: 4000,
    );
    // Lần đầu nạp thư viện native; đo lần thứ hai.
    scanImage(bytes, includeWarpedImage: false);
    final r = _expectSuccess(scanImage(bytes));
    _expectAnswers(r, answers);
    // ignore: avoid_print
    print('scanImage 12 MP: ${r.elapsedMs} ms');
    expect(r.elapsedMs, lessThanOrEqualTo(1500));
  }, tags: ['perf']);
}
