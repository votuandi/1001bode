// Chấm ảnh phiếu 3 phần (US-61) trên ảnh TỔNG HỢP vẽ từ SheetLayout v2. Chỉ
// kiểm luồng xử lý; độ chính xác trên ảnh chụp thật thuộc `docs/gates.md`.

import 'dart:typed_data';

import 'package:omr/omr.dart';
import 'package:test/test.dart';

import 'support/synthetic_sheet.dart';

const _shortId = 'ABC234';
const _counts = SheetPartCounts(
  multipleChoice: 12,
  trueFalse: 4,
  shortAnswer: 6,
);

String _qr({
  String shortId = _shortId,
  String code = '101',
  SheetPartCounts counts = _counts,
}) => SheetQrPayload.threeParts(
  shortId: shortId,
  variantCode: code,
  partCounts: counts,
).encode();

/// Tên ô của các ký tự [columns] ở câu [q] phần III.
Map<String, int> _short(int q, List<String> columns, {int gray = 35}) => {
  for (final (c, marks) in columns.indexed)
    for (final m in marks.split(''))
      'shortAnswer.q$q.c$c.s${ShortAnswerBubble.symbols.indexOf(m)}': gray,
};

Map<String, int> _statement(int q, String s, bool isTrue, {int gray = 35}) => {
  'trueFalse.q$q.$s.$isTrue': gray,
};

final _marks = SheetMarks(
  answers: const {1: 0, 2: 1, 3: 2, 12: 3},
  extraMarks: const {
    5: [0, 2],
  },
  studentId: '012345',
  named: {
    // Câu 1 phần II: Đúng, Sai, trống, tô cả hai.
    ..._statement(1, 'a', true),
    ..._statement(1, 'b', false),
    ..._statement(1, 'd', true),
    ..._statement(1, 'd', false),
    // Câu 2: ý a tô rõ, ý b tẩy dở.
    ..._statement(2, 'a', false),
    ..._statement(2, 'b', true, gray: 175),
    ..._short(1, ['', '0', ',', '5']),
    ..._short(2, ['-', '1', '', '']),
    // Tô hai ô trong một cột; cột trống ở giữa; không viết được.
    ..._short(3, ['1', '23', '', '']),
    ..._short(4, ['1', '', '2', '']),
    ..._short(5, ['', ',', '5', '']),
  },
);

Uint8List _photo({
  SheetPartCounts counts = _counts,
  String? qrText,
  bool noQr = false,
  SheetMarks? marks,
  List<int>? markerIds,
  double rotationDeg = 0,
}) {
  final page = renderSheet(
    layout: layoutForParts(counts),
    qrText: noQr ? null : (qrText ?? _qr(counts: counts)),
    marks: marks ?? _marks,
    markerIds: markerIds,
  );
  try {
    return photograph(page, tiltDeg: 10, rotationDeg: rotationDeg);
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

void _expectParts(ScanSuccess r) {
  expect(r.layout.version, SheetV2.version);
  expect(r.layout.partCounts, _counts);
  expect(r.studentId.value, '012345');

  expect(r.questions, hasLength(12));
  expect(
    {for (final q in r.questions) q.question: q.choiceLetter},
    {
      for (var q = 1; q <= 12; q++)
        q: const {1: 'A', 2: 'B', 3: 'C', 12: 'D'}[q],
    },
  );
  expect(r.questions[4].status, MarkStatus.multiple);

  expect(r.trueFalse.map((q) => q.question), [1, 2, 3, 4]);
  expect(r.trueFalse[0].statements.map((s) => (s.status, s.isTrue)), [
    (MarkStatus.marked, true),
    (MarkStatus.marked, false),
    (MarkStatus.blank, null),
    (MarkStatus.multiple, null),
  ]);
  expect(r.trueFalse[1].statements.map((s) => (s.status, s.isTrue)), [
    (MarkStatus.marked, false),
    (MarkStatus.needsReview, null),
    (MarkStatus.blank, null),
    (MarkStatus.blank, null),
  ]);

  expect(r.shortAnswers.map((q) => (q.question, q.status, q.value)), [
    (1, ShortAnswerStatus.complete, '0,5'),
    (2, ShortAnswerStatus.complete, '-1'),
    (3, ShortAnswerStatus.needsReview, null),
    (4, ShortAnswerStatus.needsReview, null),
    (5, ShortAnswerStatus.needsReview, null),
    (6, ShortAnswerStatus.blank, null),
  ]);
  expect(r.reviewReasons, contains(ScanReviewReason.answersNeedReview));
}

void main() {
  test('phiếu 12/4/6: đọc đủ ba phần, chỗ không chắc cần xem lại', () {
    final r = _success(scanImage(_photo()));
    expect(r.variantCode, '101');
    expect(r.variantCodeSource, VariantCodeSource.qr);
    _expectParts(r);
    expect(r.bubbles, hasLength(r.layout.allBubbles.length));
  });

  test('phiếu xoay ngược đọc như phiếu thẳng', () {
    _expectParts(_success(scanImage(_photo(rotationDeg: 180))));
  });

  test('đọc rõ mọi ý và đáp số thì không cần xem lại', () {
    const counts = SheetPartCounts(trueFalse: 1, shortAnswer: 1);
    final r = _success(
      scanImage(
        _photo(
          counts: counts,
          marks: SheetMarks(
            studentId: '012345',
            named: {
              for (final s in TrueFalseBubble.statementLetters)
                ..._statement(1, s, true),
              ..._short(1, ['7', '', '', '']),
            },
          ),
        ),
      ),
    );
    expect(r.questions, isEmpty);
    expect(r.shortAnswers.single.value, '7');
    expect(r.needsReview, isFalse);
  });

  test('cột cuối tô rất nhạt không bị bỏ sót: 125 không thành 12', () {
    for (final gray in [215, 225, 235, 240]) {
      final r = _success(
        scanImage(
          _photo(
            marks: SheetMarks(
              studentId: '012345',
              named: {
                ..._short(1, ['1', '2', '', '']),
                ..._short(1, ['', '', '5', ''], gray: gray),
                ..._short(2, ['1', '2', '', '']),
              },
            ),
          ),
        ),
      );
      final [faint, clean, ...] = r.shortAnswers;
      expect(faint.status, ShortAnswerStatus.needsReview, reason: 'xám $gray');
      expect(clean.value, '12');
    }
  });

  test('phiếu trống: mọi ý và đáp số là bỏ trống', () {
    final r = _success(scanImage(_photo(marks: const SheetMarks())));
    expect(
      r.trueFalse.expand((q) => q.statements).map((s) => s.status).toSet(),
      {MarkStatus.blank},
    );
    expect(r.shortAnswers.map((s) => s.status).toSet(), {
      ShortAnswerStatus.blank,
    });
  });

  test('QR hỏng: đọc theo phiếu v2 đủ câu, mã đề từ lưới', () {
    // Đọc theo toạ độ v1 thì 444 thành 333, 555 thành 444, 999 thành 777.
    for (final code in ['101', '444', '555', '999']) {
      final r = _success(
        scanImage(
          _photo(
            noQr: true,
            marks: SheetMarks(studentId: '444555', variantGrid: code),
          ),
        ),
      );
      expect(r.layout.version, SheetV2.version);
      expect(r.variantCode, code);
      expect(r.studentId.value, '444555');
      expect(r.reviewReasons, contains(ScanReviewReason.variantFromGrid));
    }
  });

  test('bộ dò QR của OpenCV ném lỗi trên trang không QR: vẫn đọc lưới', () {
    // Khoảng 1/100 ảnh không QR làm OpenCV ném lỗi convexHull; các seed này
    // gặp lỗi đó (cả phiếu v1), trước đây thành IMAGE_UNREADABLE.
    const marks = SheetMarks(studentId: '012345', variantGrid: '101');
    for (final (layout, seeds) in [
      (layoutForParts(_counts), [152, 167, 174, 388]),
      (layoutFor(questionCount: 40), [137, 139, 174, 306]),
    ]) {
      final page = renderSheet(layout: layout, qrText: null, marks: marks);
      for (final seed in seeds) {
        final r = scanImage(photograph(page, tiltDeg: 10, seed: seed));
        expect(_success(r).variantCode, '101', reason: 'seed $seed');
      }
      page.dispose();
    }
  });

  test('QR hỏng, lưới mã đề trống → QR_INVALID', () {
    final r = scanImage(_photo(noQr: true, marks: const SheetMarks()));
    expect(_failure(r).error, ScanErrorCode.qrInvalid);
  });

  test('QR và marker khác phiên bản → LAYOUT_UNKNOWN, cả hai chiều', () {
    final v1 = SheetQrPayload(
      shortId: _shortId,
      variantCode: '101',
      questionCount: 20,
    );
    expect(
      _failure(scanImage(_photo(qrText: v1.encode()))).error,
      ScanErrorCode.layoutUnknown,
    );
    expect(
      _failure(scanImage(_photo(markerIds: SheetV1.markerIds))).error,
      ScanErrorCode.layoutUnknown,
    );
  });

  test('thiếu một góc: báo đúng góc của phiếu v2', () {
    final r = _failure(scanImage(_photo(markerIds: [4, 5, 40, 7])));
    expect(r.error, ScanErrorCode.markerNotFound);
    expect(r.missingMarkerIds, [6]);
    expect(markerCornerOf(6), MarkerCorner.bottomRight);
    expect(markerCornerOf(0), MarkerCorner.topLeft);
    expect(markerCornerOf(40), isNull);
  });

  group('ScanPipeline', () {
    const target = ExamSetTarget.threeParts(
      shortId: _shortId,
      variantPartCounts: {101: _counts},
    );
    const fourOption = ExamSetTarget(
      shortId: _shortId,
      variantQuestionCounts: {101: 22},
    );

    test('phiếu của bộ đề 3 phần', () {
      _expectParts(_success(ScanPipeline(target).process(_photo())));
    });

    test('QR hỏng: phiên bản và số câu từng phần lấy từ bộ đề', () {
      final r = _success(
        ScanPipeline(target).process(
          _photo(
            noQr: true,
            marks: SheetMarks(
              answers: _marks.answers,
              extraMarks: _marks.extraMarks,
              studentId: _marks.studentId,
              variantGrid: '101',
              named: _marks.named,
            ),
          ),
        ),
      );
      _expectParts(r);
      expect(r.variantCodeSource, VariantCodeSource.grid);
      expect(r.bubbles, hasLength(r.layout.allBubbles.length));
    });

    test('QR hỏng, có vết tô ngoài số câu của một phần → từ chối', () {
      for (final extra in [
        _statement(5, 'c', true),
        _short(6, ['', '', '1', '']),
        {'answer.q11.B': 35},
      ]) {
        const small = ExamSetTarget.threeParts(
          shortId: _shortId,
          variantPartCounts: {
            101: SheetPartCounts(
              multipleChoice: 10,
              trueFalse: 4,
              shortAnswer: 5,
            ),
          },
        );
        final photo = _photo(
          counts: const SheetPartCounts(
            multipleChoice: 40,
            trueFalse: 8,
            shortAnswer: 6,
          ),
          noQr: true,
          marks: SheetMarks(
            studentId: '012345',
            variantGrid: '101',
            named: extra,
          ),
        );
        expect(
          _failure(ScanPipeline(small).process(photo)).error,
          ScanErrorCode.questionCountMismatch,
          reason: '$extra',
        );
      }
    });

    test('số câu một phần khác mã đề → từ chối dù tổng bằng nhau', () {
      const swapped = SheetPartCounts(
        multipleChoice: 12,
        trueFalse: 6,
        shortAnswer: 4,
      );
      for (final code in ['101', '']) {
        final r = ScanPipeline(target).process(
          _photo(
            counts: swapped,
            qrText: _qr(counts: swapped, code: code),
            marks: const SheetMarks(studentId: '012345'),
          ),
        );
        expect(_failure(r).error, ScanErrorCode.questionCountMismatch);
      }
    });

    test('phiếu dùng chung: mã đề từ lưới; thiếu mã thì giữ vết tô', () {
      final read = _success(
        ScanPipeline(target).process(
          _photo(
            qrText: _qr(code: ''),
            marks: SheetMarks(
              studentId: '012345',
              variantGrid: '101',
              named: _short(1, ['8', '', '', '']),
            ),
          ),
        ),
      );
      expect(read.variantCode, '101');
      expect(read.needsReview, isFalse);
      final none = _success(
        ScanPipeline(target).process(_photo(qrText: _qr(code: ''))),
      );
      expect(none.variantCode, isEmpty);
      _expectParts(none);
    });

    test('phiếu khác loại với bộ đề đang chấm không bao giờ được chấm', () {
      final gridOnly = SheetMarks(studentId: '012345', variantGrid: '101');
      // Phiếu v2 cho bộ đề 4 đáp án, QR đọc được hoặc hỏng.
      for (final photo in [
        _photo(marks: gridOnly),
        _photo(noQr: true, marks: gridOnly),
      ]) {
        expect(
          _failure(ScanPipeline(fourOption).process(photo)).error,
          ScanErrorCode.layoutUnknown,
        );
      }
      // Phiếu v1 hỏng QR cho bộ đề 3 phần.
      final page = renderSheet(
        layout: layoutFor(questionCount: 22),
        qrText: null,
        marks: gridOnly,
      );
      final v1 = photograph(page);
      page.dispose();
      expect(
        _failure(ScanPipeline(target).process(v1)).error,
        ScanErrorCode.layoutUnknown,
      );
    });

    test('phiếu của bộ đề khác → WRONG_EXAM_SET', () {
      final r = _failure(
        ScanPipeline(fourOption)
            .process(_photo(qrText: _qr(shortId: 'ZZZ999'))),
      );
      expect(r.error, ScanErrorCode.wrongExamSet);
      expect(r.foreignShortId, 'ZZZ999');
    });
  });
}
