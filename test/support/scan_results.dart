import 'package:bode1001/domain/grading.dart';
import 'package:bode1001/domain/submission.dart';
import 'package:bode1001/features/grading/live_scan_session.dart';
import 'package:omr/omr.dart';

/// A read sheet with no answers and no picture, for camera tests.
ScanSuccess fakeScanSuccess({
  String code = '102',
  VariantCodeSource source = VariantCodeSource.qr,
  String? student = '012345',
}) {
  final layout = layoutFor(questionCount: 2);
  return ScanSuccess(
    payload: null,
    variantCode: code,
    variantCodeSource: source,
    layout: layout,
    questions: const [],
    studentId: DigitFieldReading(
      status: student == null
          ? DigitFieldStatus.empty
          : DigitFieldStatus.complete,
      value: student,
      columns: const [],
    ),
    variantCodeGrid: const DigitFieldReading(
      status: DigitFieldStatus.complete,
      value: '102',
      columns: [],
    ),
    bubbles: const [],
    threshold: const FillThreshold(
      threshold: 0.5,
      lowMean: 0.1,
      highMean: 0.9,
      hasMarks: true,
      blankLevel: 0.1,
      blankSpread: 0.01,
    ),
    pxPerMm: 8,
    warpedWidth: 1,
    warpedHeight: 1,
    warpedImage: null,
    elapsedMs: 1,
  );
}

/// A saved sheet of [read] graded with [outcomes].
CaptureGraded fakeGraded({
  ScanSuccess? read,
  List<AnswerOutcome> outcomes = const [
    AnswerOutcome.correct,
    AnswerOutcome.wrong,
  ],
  double score = 5,
  double maxScore = 10,
  SubmissionStatus status = SubmissionStatus.auto,
  String id = 's1',
}) {
  final r = read ?? fakeScanSuccess();
  return CaptureGraded(
    read: r,
    grade: SheetGrade(outcomes: outcomes, score: score, maxScore: maxScore),
    submission: Submission(
      id: id,
      variantId: 'v1',
      studentCode: r.studentId.value,
      rawMarks: const [],
      score: score,
      correctCount: outcomes.where((o) => o == AnswerOutcome.correct).length,
      status: status,
      scannedAt: DateTime(2026, 12, 19),
    ),
  );
}
