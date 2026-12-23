// ScanPipeline (US-24): chấm ảnh rồi kiểm phiếu có thuộc bộ đề đang chấm.
// Ảnh tổng hợp vẽ từ SheetLayout; độ chính xác trên ảnh thật thuộc bộ hồi
// quy US-06.

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dartcv4/dartcv.dart' as cv;
import 'package:omr/omr.dart';
import 'package:test/test.dart';

import 'support/synthetic_sheet.dart';

const _shortId = 'ABC234';
const _target = ExamSetTarget(
  shortId: _shortId,
  variantQuestionCounts: {101: 20, 102: 20, 103: 40},
);

String _qr({
  String shortId = _shortId,
  String variant = '102',
  int questionCount = 20,
}) => SheetQrPayload(
  shortId: shortId,
  variantCode: variant,
  questionCount: questionCount,
).encode();

Uint8List _photo({
  int questionCount = 20,
  String? qrText,
  bool noQr = false,
  SheetMarks marks = const SheetMarks(studentId: '012345'),
  void Function(cv.Mat page)? edit,
  int width = 1500,
  int height = 2000,
}) {
  final page = renderSheet(
    layout: layoutFor(questionCount: questionCount),
    qrText: noQr ? null : (qrText ?? _qr(questionCount: questionCount)),
    marks: marks,
  );
  try {
    edit?.call(page);
    return photograph(page, tiltDeg: 10, width: width, height: height);
  } finally {
    page.dispose();
  }
}

ScanSuccess _success(ScanResult r) {
  if (r is! ScanSuccess) fail('expected success, got $r');
  return r;
}

ScanFailure _failure(ScanResult r) {
  if (r is! ScanFailure) fail('expected failure, got $r');
  return r;
}

void main() {
  final pipeline = ScanPipeline(_target);

  test('US-44-AC1 shared QR requires grid, ordinary QR keeps its code', () {
    const marks = SheetMarks(studentId: '012345', variantGrid: '101');
    final shared = _success(
      pipeline.process(
        _photo(
          qrText: _qr(variant: ''),
          marks: marks,
        ),
      ),
    );
    expect(shared.variantCode, '101');
    expect(shared.variantCodeSource, VariantCodeSource.grid);
    expect(shared.needsReview, isFalse);
    expect(_success(pipeline.process(_photo(marks: marks))).variantCode, '102');
    expect(
      _failure(
        pipeline.process(
          _photo(
            qrText: _qr(variant: '', shortId: 'XYZ789'),
          ),
        ),
      ).error,
      ScanErrorCode.wrongExamSet,
    );
  });

  test('US-44-AC2 missing and foreign codes require review', () {
    for (final grid in [null, '999']) {
      final read = _success(
        pipeline.process(
          _photo(
            qrText: _qr(variant: ''),
            marks: SheetMarks(studentId: '012345', variantGrid: grid),
          ),
        ),
      );
      expect(read.needsReview, isTrue);
      expect(read.variantCode, isEmpty);
      expect(read.questions, hasLength(20));
    }
  });

  group('mã lỗi bộ đề', () {
    test('phiếu của bộ đề khác: WRONG_EXAM_SET kèm short_id của phiếu', () {
      final f = _failure(
        pipeline.process(_photo(qrText: _qr(shortId: 'XYZ789'))),
      );
      expect(f.error, ScanErrorCode.wrongExamSet);
      expect(f.error.code, 'WRONG_EXAM_SET');
      expect(f.foreignShortId, 'XYZ789');
    });

    test('mã đề không có trong bộ đề: VARIANT_NOT_FOUND', () {
      final f = _failure(pipeline.process(_photo(qrText: _qr(variant: '104'))));
      expect(f.error, ScanErrorCode.variantNotFound);
      expect(f.error.code, 'VARIANT_NOT_FOUND');
    });

    test('mã đề từ lưới tô không có trong bộ đề: VARIANT_NOT_FOUND', () {
      final f = _failure(
        pipeline.process(
          _photo(
            noQr: true,
            marks: const SheetMarks(studentId: '012345', variantGrid: '109'),
          ),
        ),
      );
      expect(f.error, ScanErrorCode.variantNotFound);
    });

    test('QR ghi số câu khác mã đề trong CSDL: QUESTION_COUNT_MISMATCH', () {
      final f = _failure(
        pipeline.process(
          _photo(questionCount: 30, qrText: _qr(questionCount: 30)),
        ),
      );
      expect(f.error, ScanErrorCode.questionCountMismatch);
      expect(f.error.code, 'QUESTION_COUNT_MISMATCH');
    });

    test(
      'không QR, có câu tô ngoài số câu của mã đề: QUESTION_COUNT_MISMATCH',
      () {
        final f = _failure(
          pipeline.process(
            _photo(
              questionCount: 40,
              noQr: true,
              marks: const SheetMarks(
                studentId: '012345',
                variantGrid: '102',
                answers: {1: 0, 35: 2},
              ),
            ),
          ),
        );
        expect(f.error, ScanErrorCode.questionCountMismatch);
      },
    );

    test('mã lỗi US-05 đi qua nguyên vẹn', () {
      final f = _failure(pipeline.process(Uint8List(0)));
      expect(f.error, ScanErrorCode.imageUnreadable);
      final blank = cv.Mat.fromScalar(
        800,
        600,
        cv.MatType.CV_8UC1,
        cv.Scalar.all(255),
      );
      final (_, png) = cv.imencode('.png', blank);
      blank.dispose();
      expect(
        _failure(pipeline.process(png)).error,
        anyOf(ScanErrorCode.markerNotFound, ScanErrorCode.imageTooBlurry),
      );
    });

    test('mỗi mã lỗi có chuỗi ổn định, không trùng', () {
      final codes = ScanErrorCode.values.map((e) => e.code).toList();
      expect(codes.toSet(), hasLength(codes.length));
      expect(
        codes,
        containsAll([
          'MARKER_NOT_FOUND',
          'QR_INVALID',
          'LAYOUT_UNKNOWN',
          'IMAGE_TOO_BLURRY',
          'IMAGE_UNREADABLE',
          'WRONG_EXAM_SET',
          'VARIANT_NOT_FOUND',
          'QUESTION_COUNT_MISMATCH',
        ]),
      );
    });
  });

  group('kết quả chấm', () {
    test(
      'đủ 4 trạng thái mỗi câu: đáp án, bỏ trống, tô nhiều, cần xem lại',
      () {
        final r = _success(
          pipeline.process(
            _photo(
              marks: const SheetMarks(
                studentId: '012345',
                answers: {1: 0, 2: 1, 3: 2, 4: 3, 5: 1, 7: 2},
                extraMarks: {
                  5: [3],
                },
                faint: {6: 2},
              ),
            ),
          ),
        );
        expect(r.variantCode, '102');
        final byQ = {for (final q in r.questions) q.question: q};
        expect(byQ[1]!.status, MarkStatus.marked);
        expect(byQ[1]!.choiceLetter, 'A');
        expect(byQ[4]!.choiceLetter, 'D');
        expect(byQ[8]!.status, MarkStatus.blank);
        expect(byQ[5]!.status, MarkStatus.multiple);
        expect(byQ[5]!.choice, isNull);
        expect(byQ[6]!.status, MarkStatus.needsReview);
        expect(byQ[6]!.choice, isNull);
        expect(r.reviewReasons, contains(ScanReviewReason.answersNeedReview));
      },
    );

    test('raw_marks: độ tô 4 ô của từng câu, đúng số câu của mã đề', () {
      final r = _success(
        pipeline.process(
          _photo(
            marks: const SheetMarks(studentId: '012345', answers: {2: 1}),
          ),
        ),
      );
      expect(r.rawMarks, hasLength(20));
      expect(r.rawMarks.every((m) => m.length == 4), isTrue);
      expect(r.rawMarks[1][1], greaterThan(r.rawMarks[1][0] + 0.3));
      expect(r.rawMarks[1][1], closeTo(r.questions[1].fills[1], 1e-12));
    });

    test('QR bị gạch: đọc mã đề từ lưới tô, cắt theo số câu của mã đề', () {
      final r = _success(
        pipeline.process(
          _photo(
            noQr: true,
            marks: const SheetMarks(
              studentId: '012345',
              variantGrid: '102',
              answers: {1: 3, 20: 0},
            ),
          ),
        ),
      );
      expect(r.variantCode, '102');
      expect(r.variantCodeSource, VariantCodeSource.grid);
      expect(r.reviewReasons, contains(ScanReviewReason.variantFromGrid));
      expect(r.layout.questionCount, 20);
      expect(r.questions, hasLength(20));
      expect(r.rawMarks, hasLength(20));
      expect(r.questions.first.choiceLetter, 'D');
      expect(r.questions.last.choiceLetter, 'A');
      expect(
        r.bubbles.where((b) => b.bubble is AnswerBubble),
        hasLength(20 * 4),
      );
    });

    test('SBD thiếu một cột: cần xem lại, lý do SBD chưa đọc được', () {
      final r = _success(
        pipeline.process(_photo(marks: const SheetMarks(studentId: '01234'))),
      );
      expect(r.studentId.status, DigitFieldStatus.needsReview);
      expect(r.needsReview, isTrue);
      expect(r.reviewReasons, contains(ScanReviewReason.studentIdUnreadable));
    });

    test('SBD bỏ trống: cần xem lại, lý do SBD chưa đọc được', () {
      final r = _success(pipeline.process(_photo(marks: const SheetMarks())));
      expect(r.studentId.status, DigitFieldStatus.empty);
      expect(r.reviewReasons, contains(ScanReviewReason.studentIdUnreadable));
    });

    test('phiếu rõ ràng: không có lý do xem lại', () {
      final r = _success(
        pipeline.process(
          _photo(
            marks: const SheetMarks(studentId: '012345', answers: {1: 1}),
          ),
        ),
      );
      expect(r.reviewReasons, isEmpty);
      expect(r.needsReview, isFalse);
    });

    test('đọc từng ô giống hệt bộ chấm US-05 khi phiếu đúng bộ đề', () {
      for (final seed in [1, 2, 3]) {
        final image = _photo(
          marks: SheetMarks(
            studentId: '01234$seed',
            answers: {for (var q = 1; q <= 20; q++) q: (q * seed) % 4},
          ),
        );
        final a = _success(scanImage(image, includeWarpedImage: false));
        final b = _success(pipeline.process(image));
        expect(b.bubbles.map((x) => x.fill), a.bubbles.map((x) => x.fill));
        expect(
          b.questions.map((q) => (q.status, q.choice)),
          a.questions.map((q) => (q.status, q.choice)),
        );
        expect(b.studentId.value, a.studentId.value);
      }
    });
  });

  test('ảnh 12 MP: chấm được, dùng dưới 200 MB RAM', () async {
    final dir = Directory.systemTemp.createTempSync('omr_memory_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final image = File('${dir.path}/sheet.jpg')
      ..writeAsBytesSync(_photo(width: 3000, height: 4000));
    // Tiến trình riêng: RSS của tiến trình test lẫn bộ nhớ của test khác.
    final run = await Process.run(Platform.resolvedExecutable, [
      'run',
      'test/support/memory_probe.dart',
      image.path,
    ]);
    expect(run.exitCode, 0, reason: '${run.stderr}');
    final line = (run.stdout as String).trim().split('\n').last;
    final probe = (jsonDecode(line) as Map).cast<String, Object?>();
    expect(probe['ok'], isTrue);
    expect(probe['deltaMb'] as num, lessThan(200), reason: line);
  }, timeout: const Timeout(Duration(minutes: 3)));
}
