/// So kết quả chấm một ảnh với kết quả mong đợi. Thuần Dart.
library;

import '../scan/fill_classifier.dart';
import '../scan/scan_result.dart';
import '../sheet_layout/sheet_layout.dart';
import 'fixture.dart';

/// Kết luận cho một câu.
enum QuestionOutcome {
  /// Đọc đúng như mong đợi.
  correct,

  /// Bộ chấm báo "cần xem lại" cho một câu rõ ràng: chưa đúng nhưng giáo viên
  /// được cảnh báo.
  review,

  /// Bộ chấm ra một kết quả chắc chắn khác mong đợi, không cảnh báo.
  silentError,

  /// Ảnh không chấm được (mã lỗi): giáo viên được báo, câu không có kết quả.
  notRead,
}

/// Kết luận cho một ô tô.
enum BubbleOutcome {
  correct,

  /// Ô sát ngưỡng ("cần xem lại").
  uncertain,

  /// Ô đọc chắc chắn sai (tô thành trống hoặc trống thành tô).
  wrong,

  /// Ảnh không chấm được.
  notRead,
}

class QuestionEvaluation {
  const QuestionEvaluation({
    required this.question,
    required this.expected,
    required this.read,
    required this.outcome,
  });

  final int question;
  final ExpectedAnswer expected;

  /// Mô tả kết quả đọc: `A`, `""`, `nhiều`, `xem lại`, hoặc `—` khi không
  /// chấm được.
  final String read;
  final QuestionOutcome outcome;
}

class BubbleEvaluation {
  const BubbleEvaluation({
    required this.bubble,
    required this.expectedFilled,
    required this.outcome,
  });

  final AnswerBubble bubble;
  final bool expectedFilled;
  final BubbleOutcome outcome;
}

/// Kết luận cho một trường chữ số (SBD) hoặc mã đề.
enum FieldOutcome { correct, review, silentError, notRead }

class PhotoEvaluation {
  const PhotoEvaluation({
    required this.fixture,
    required this.questions,
    required this.bubbles,
    required this.studentId,
    required this.variantCode,
    required this.scanError,
    required this.elapsedMs,
  });

  final PhotoFixture fixture;
  final List<QuestionEvaluation> questions;

  /// Các ô đáp án được tính vào tỉ lệ ô đọc đúng. Câu mơ hồ (`?`) không có ô
  /// nào được tính vì không có trạng thái đúng cho từng ô.
  final List<BubbleEvaluation> bubbles;
  final FieldOutcome studentId;
  final FieldOutcome variantCode;

  /// Mã lỗi khi ảnh không chấm được.
  final ScanErrorCode? scanError;
  final int elapsedMs;

  int count(QuestionOutcome o) => questions.where((q) => q.outcome == o).length;

  int countBubbles(BubbleOutcome o) =>
      bubbles.where((b) => b.outcome == o).length;

  /// Lỗi im lặng của cả phiếu: câu, SBD và mã đề.
  int get silentErrors =>
      count(QuestionOutcome.silentError) +
      (studentId == FieldOutcome.silentError ? 1 : 0) +
      (variantCode == FieldOutcome.silentError ? 1 : 0);

  /// Bộ chấm báo "cần xem lại" cho nội dung rõ ràng của phiếu (câu, SBD hoặc
  /// mã đề): giáo viên phải mở phiếu ra sửa. Không tính ảnh không chấm được.
  bool get needsTeacherReview =>
      scanError == null &&
      (count(QuestionOutcome.review) > 0 ||
          studentId == FieldOutcome.review ||
          variantCode == FieldOutcome.review);

  /// Phiếu đọc đúng hoàn toàn: mọi câu, SBD và mã đề đúng, không cần xem lại.
  bool get fullyCorrect =>
      scanError == null &&
      questions.every((q) => q.outcome == QuestionOutcome.correct) &&
      studentId == FieldOutcome.correct &&
      variantCode == FieldOutcome.correct;
}

/// So [result] với [fixture].
PhotoEvaluation evaluatePhoto(PhotoFixture fixture, ScanResult result) {
  final sheet = fixture.sheet;
  final layout = layoutFor(questionCount: sheet.questionCount);
  switch (result) {
    case ScanFailure(:final error, :final elapsedMs):
      return PhotoEvaluation(
        fixture: fixture,
        questions: [
          for (var q = 1; q <= sheet.questionCount; q++)
            QuestionEvaluation(
              question: q,
              expected: sheet.answers[q]!,
              read: '—',
              outcome: QuestionOutcome.notRead,
            ),
        ],
        bubbles: [
          for (var q = 1; q <= sheet.questionCount; q++)
            if (sheet.answers[q] is! AmbiguousAnswer)
              for (final b in layout.bubblesForQuestion(q))
                BubbleEvaluation(
                  bubble: b,
                  expectedFilled: sheet.answers[q]!.filled.contains(b.choice),
                  outcome: BubbleOutcome.notRead,
                ),
        ],
        studentId: FieldOutcome.notRead,
        variantCode: FieldOutcome.notRead,
        scanError: error,
        elapsedMs: elapsedMs,
      );
    case ScanSuccess():
      return _evaluateSuccess(fixture, result);
  }
}

PhotoEvaluation _evaluateSuccess(PhotoFixture fixture, ScanSuccess r) {
  final sheet = fixture.sheet;
  final classes = <(int, int), FillClass>{
    for (final b in r.bubbles)
      if (b.bubble case AnswerBubble(:final question, :final choice))
        (question, choice): b.fillClass,
  };
  final readings = {for (final q in r.questions) q.question: q};

  final questions = <QuestionEvaluation>[];
  final bubbles = <BubbleEvaluation>[];
  final layout = layoutFor(questionCount: sheet.questionCount);
  for (var q = 1; q <= sheet.questionCount; q++) {
    final expected = sheet.answers[q]!;
    final reading = readings[q];
    // Ô đọc chắc chắn ngược với mong đợi (trống thành tô, tô thành trống).
    final anyWrongBubble = [
      for (var c = 0; c < 4; c++)
        switch (classes[(q, c)]) {
          FillClass.filled => !expected.filled.contains(c),
          FillClass.empty => expected.filled.contains(c),
          _ => false,
        },
    ].any((w) => w);
    final (String read, QuestionOutcome outcome) = switch (reading?.status) {
      // Bộ chấm (không có QR) đọc ít câu hơn phiếu: câu thiếu là chưa đọc,
      // phiên gọi sẽ cắt theo số câu của mã đề.
      null => ('—', QuestionOutcome.notRead),
      MarkStatus.needsReview => (
        'xem lại',
        expected is AmbiguousAnswer
            ? QuestionOutcome.correct
            : QuestionOutcome.review,
      ),
      MarkStatus.blank => (
        '',
        expected is BlankAnswer
            ? QuestionOutcome.correct
            : QuestionOutcome.silentError,
      ),
      MarkStatus.marked => (
        reading!.choiceLetter!,
        expected is SingleAnswer && expected.choice == reading.choice
            ? QuestionOutcome.correct
            : QuestionOutcome.silentError,
      ),
      // Câu tô nhiều luôn không có điểm, dù ô nào tô: đúng khi mong đợi là
      // tô nhiều và không ô nào đọc ngược. Ô tô sát ngưỡng ("xem lại") trong
      // câu tô nhiều không đổi kết quả chấm, đã tính vào tỉ lệ ô (US-31).
      MarkStatus.multiple => (
        'nhiều',
        expected is MultipleAnswer && !anyWrongBubble
            ? QuestionOutcome.correct
            : QuestionOutcome.silentError,
      ),
    };
    questions.add(
      QuestionEvaluation(
        question: q,
        expected: expected,
        read: read,
        outcome: outcome,
      ),
    );
    if (expected is AmbiguousAnswer) continue;
    for (final b in layout.bubblesForQuestion(q)) {
      final want = expected.filled.contains(b.choice);
      final got = classes[(q, b.choice)];
      final bubbleOutcome = switch (got) {
        null => BubbleOutcome.notRead,
        FillClass.uncertain => BubbleOutcome.uncertain,
        FillClass.filled => want ? BubbleOutcome.correct : BubbleOutcome.wrong,
        FillClass.empty => want ? BubbleOutcome.wrong : BubbleOutcome.correct,
      };
      bubbles.add(
        BubbleEvaluation(
          bubble: b,
          expectedFilled: want,
          outcome: bubbleOutcome,
        ),
      );
    }
  }

  final expectedSid = sheet.studentId;
  final studentId = switch (r.studentId.status) {
    DigitFieldStatus.needsReview => FieldOutcome.review,
    // Bộ chấm không báo "cần xem lại" khi SBD trống, nên SBD đã tô mà đọc
    // ra trống là mất SBD không cảnh báo: lỗi im lặng.
    DigitFieldStatus.empty =>
      expectedSid == null ? FieldOutcome.correct : FieldOutcome.silentError,
    DigitFieldStatus.complete =>
      r.studentId.value == expectedSid
          ? FieldOutcome.correct
          : FieldOutcome.silentError,
  };
  final variantCode = r.variantCode == sheet.variantCode
      ? (r.variantCodeSource == VariantCodeSource.qr
            ? FieldOutcome.correct
            : FieldOutcome.review)
      : (r.variantCodeSource == VariantCodeSource.qr
            ? FieldOutcome.silentError
            // Mã đề từ lưới tô tay luôn được báo "cần xem lại".
            : FieldOutcome.review);

  return PhotoEvaluation(
    fixture: fixture,
    questions: questions,
    bubbles: bubbles,
    studentId: studentId,
    variantCode: variantCode,
    scanError: null,
    elapsedMs: r.elapsedMs,
  );
}
