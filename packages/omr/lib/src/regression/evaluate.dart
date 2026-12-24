/// So kết quả chấm một ảnh với kết quả mong đợi. Thuần Dart.
library;

import '../scan/fill_classifier.dart';
import '../scan/part_reading.dart';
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

/// Một câu A–D, một ý phần II hoặc một câu phần III.
class QuestionEvaluation {
  const QuestionEvaluation({
    required this.part,
    required this.label,
    required this.expected,
    required this.read,
    required this.outcome,
  });

  /// Câu của phiếu v1 tính vào phần I.
  final SheetPart part;

  /// Tên câu hoặc ý, xem [ExpectedSheet.label].
  final String label;

  /// Mô tả vết tô mong đợi: `A`, `Đ`, `""`, `-1,5`; cột phần III không thành
  /// đáp số thì ghi từng cột, ví dụ `1|23||`.
  final String expected;

  /// Mô tả kết quả đọc: `A`, `Đ`, `0,5`, `""`, `nhiều`, `xem lại`, hoặc `—`
  /// khi không chấm được.
  final String read;
  final QuestionOutcome outcome;
}

class BubbleEvaluation {
  const BubbleEvaluation({
    required this.bubble,
    required this.expectedFilled,
    required this.outcome,
  });

  final Bubble bubble;
  final bool expectedFilled;
  final BubbleOutcome outcome;

  /// Phần có ô này; ô của phiếu v1 tính vào phần I.
  SheetPart get part => switch (bubble) {
    TrueFalseBubble() => SheetPart.trueFalse,
    ShortAnswerBubble() => SheetPart.shortAnswer,
    AnswerBubble() || DigitBubble() => SheetPart.multipleChoice,
  };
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

  /// Các ô đáp án được tính vào tỉ lệ ô đọc đúng. Câu, ý hoặc cột mơ hồ (`?`)
  /// không có ô nào được tính vì không có trạng thái đúng cho từng ô.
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
  final layout = sheet.layout;
  final read = result is ScanSuccess ? result : null;
  final classes = <String, FillClass>{
    for (final b in read?.bubbles ?? const <BubbleReading>[])
      b.bubble.name: b.fillClass,
  };
  final items = <QuestionEvaluation>[];
  final bubbles = <BubbleEvaluation>[];

  /// Tính các ô của một nhóm [group] (ô, chỉ số); trả về `true` khi có ô đọc
  /// chắc chắn ngược với mong đợi (trống thành tô, tô thành trống).
  bool addBubbles(ExpectedAnswer expected, List<(Bubble, int)> group) {
    var anyWrong = false;
    for (final (bubble, index) in group) {
      final want = expected.filled.contains(index);
      final outcome = switch (classes[bubble.name]) {
        null => BubbleOutcome.notRead,
        FillClass.uncertain => BubbleOutcome.uncertain,
        FillClass.filled => want ? BubbleOutcome.correct : BubbleOutcome.wrong,
        FillClass.empty => want ? BubbleOutcome.wrong : BubbleOutcome.correct,
      };
      anyWrong |= outcome == BubbleOutcome.wrong;
      // Nhóm cố ý mơ hồ không có trạng thái đúng cho từng ô.
      if (expected is! AmbiguousAnswer) {
        bubbles.add(
          BubbleEvaluation(
            bubble: bubble,
            expectedFilled: want,
            outcome: outcome,
          ),
        );
      }
    }
    return anyWrong;
  }

  void addItem(
    SheetPart part,
    String label,
    ExpectedAnswer expected,
    String symbols,
    List<(Bubble, int)> group,
    MarkStatus? status,
    int? index,
  ) {
    final anyWrong = addBubbles(expected, group);
    items.add(
      QuestionEvaluation(
        part: part,
        label: label,
        expected: expected.codeIn(symbols),
        read: switch (status) {
          // Ảnh không chấm được, hoặc bộ chấm đọc ít câu hơn phiếu.
          null => _notRead,
          MarkStatus.needsReview => _review,
          MarkStatus.blank => '',
          MarkStatus.marked => symbols[index!],
          MarkStatus.multiple => 'nhiều',
        },
        outcome: _judge(expected, status, index, anyWrongBubble: anyWrong),
      ),
    );
  }

  final questions = {
    for (final q in read?.questions ?? const <QuestionReading>[]) q.question: q,
  };
  for (var q = 1; q <= sheet.counts.multipleChoice; q++) {
    addItem(
      SheetPart.multipleChoice,
      sheet.label(SheetPart.multipleChoice, q),
      sheet.answers[q]!,
      AnswerBubble.choiceLetters.join(),
      [for (final b in layout.bubblesForQuestion(q)) (b, b.choice)],
      questions[q]?.status,
      questions[q]?.choice,
    );
  }

  final statements = {
    for (final q in read?.trueFalse ?? const <TrueFalseReading>[])
      for (final s in q.statements) (q.question, s.statement): s,
  };
  for (final block in layout.trueFalseBlocks) {
    final q = block.question;
    for (final (s, expected) in sheet.trueFalse[q - 1].indexed) {
      final reading = statements[(q, s)];
      addItem(
        SheetPart.trueFalse,
        sheet.label(SheetPart.trueFalse, q, s),
        expected,
        statementSymbols,
        [
          for (final b in block.bubbles)
            if (b.statement == s) (b, b.isTrue ? 0 : 1),
        ],
        reading?.status,
        switch (reading?.isTrue) {
          null => null,
          true => 0,
          false => 1,
        },
      );
    }
  }

  final shortAnswers = {
    for (final q in read?.shortAnswers ?? const <ShortAnswerReading>[])
      q.question: q,
  };
  for (final block in layout.shortAnswerBlocks) {
    final columns = sheet.shortAnswers[block.question - 1];
    for (final (c, expected) in columns.indexed) {
      addBubbles(expected, [
        for (final b in block.bubbles)
          if (b.column == c) (b, b.symbol),
      ]);
    }
    final (wantStatus, wantValue) = expectedShortAnswer(columns);
    final reading = shortAnswers[block.question];
    items.add(
      QuestionEvaluation(
        part: SheetPart.shortAnswer,
        label: sheet.label(SheetPart.shortAnswer, block.question),
        expected: switch (wantStatus) {
          ShortAnswerStatus.complete => wantValue!,
          ShortAnswerStatus.blank => '',
          ShortAnswerStatus.needsReview => [
            for (final c in columns) c.codeIn(ShortAnswerBubble.symbols),
          ].join('|'),
        },
        read: switch (reading?.status) {
          null => _notRead,
          ShortAnswerStatus.needsReview => _review,
          ShortAnswerStatus.blank => '',
          ShortAnswerStatus.complete => reading!.value!,
        },
        outcome: switch (reading?.status) {
          null => QuestionOutcome.notRead,
          final got when got == wantStatus && reading!.value == wantValue =>
            QuestionOutcome.correct,
          ShortAnswerStatus.needsReview => QuestionOutcome.review,
          _ => QuestionOutcome.silentError,
        },
      ),
    );
  }

  final (studentId, variantCode) = read == null
      ? (FieldOutcome.notRead, FieldOutcome.notRead)
      : _evaluateFields(sheet, read);
  return PhotoEvaluation(
    fixture: fixture,
    questions: items,
    bubbles: bubbles,
    studentId: studentId,
    variantCode: variantCode,
    scanError: result is ScanFailure ? result.error : null,
    elapsedMs: result.elapsedMs,
  );
}

const _notRead = '—';
const _review = 'xem lại';

/// Kết luận cho một nhóm ô đọc ra [status], ô [index].
QuestionOutcome _judge(
  ExpectedAnswer expected,
  MarkStatus? status,
  int? index, {
  required bool anyWrongBubble,
}) {
  QuestionOutcome sure(bool ok) =>
      ok ? QuestionOutcome.correct : QuestionOutcome.silentError;
  return switch (status) {
    null => QuestionOutcome.notRead,
    MarkStatus.needsReview =>
      expected is AmbiguousAnswer
          ? QuestionOutcome.correct
          : QuestionOutcome.review,
    MarkStatus.blank => sure(expected is BlankAnswer),
    MarkStatus.marked => sure(
      expected is SingleAnswer && expected.choice == index,
    ),
    // Câu hay ý tô nhiều luôn không có điểm, dù ô nào tô: đúng khi mong đợi
    // là tô nhiều và không ô nào đọc ngược. Ô tô sát ngưỡng ("xem lại") trong
    // câu tô nhiều không đổi kết quả chấm, đã tính vào tỉ lệ ô (US-31).
    MarkStatus.multiple => sure(expected is MultipleAnswer && !anyWrongBubble),
  };
}

(FieldOutcome studentId, FieldOutcome variantCode) _evaluateFields(
  ExpectedSheet sheet,
  ScanSuccess r,
) {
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

  return (studentId, variantCode);
}
