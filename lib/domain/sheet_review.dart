/// Reviewing and fixing one graded sheet by hand (US-27, C05). The machine
/// result stays as graded; the teacher's answers and student number are
/// saved apart, and the score always follows the answers on screen.
library;

import 'grading.dart';
import 'scoring.dart';
import 'submission.dart';

/// Digits of a student number on the answer sheet (SheetLayout v1).
const studentCodeDigits = 6;

/// Why a typed student number cannot be saved.
enum StudentCodeProblem {
  /// Not exactly [studentCodeDigits] digits.
  format,

  /// Another sheet of the exam set already has it.
  taken,
}

/// [code] is empty (no student number) or [studentCodeDigits] digits that
/// no other sheet of the set uses ([taken]).
StudentCodeProblem? studentCodeProblem(String code, Set<String> taken) {
  if (code.isEmpty) return null;
  if (code.length != studentCodeDigits || !RegExp(r'^\d+$').hasMatch(code)) {
    return StudentCodeProblem.format;
  }
  return taken.contains(code) ? StudentCodeProblem.taken : null;
}

/// What the review screen writes back. Never touches the machine result.
class SheetReviewSave {
  const SheetReviewSave({
    required this.studentCode,
    required this.manualAnswers,
    required this.score,
    required this.correctCount,
    required this.status,
  });

  final String? studentCode;

  /// Null when the answers are the machine's.
  final List<SheetAnswer>? manualAnswers;
  final double score;
  final int correctCount;
  final SubmissionStatus status;
}

/// The review screen's state: the machine result, what is saved, and what
/// is on screen.
class ReviewDraft {
  const ReviewDraft._({
    required this.answerKey,
    required this.maxScore,
    required this.rounding,
    required this.machineAnswers,
    required this.machineStudentCode,
    required this.machineStatus,
    required this.savedAnswers,
    required this.savedStudentCode,
    required this.savedStatus,
    required this.savedScore,
    required this.answers,
    required this.studentCode,
  });

  /// Opens [submission] graded against [answerKey] of its variant.
  factory ReviewDraft.open({
    required Submission submission,
    required List<int> answerKey,
    required double maxScore,
    required ScoreRounding rounding,
  }) {
    List<SheetAnswer> fit(List<SheetAnswer> list) => List.unmodifiable([
      for (var i = 0; i < answerKey.length; i++)
        i < list.length ? list[i] : const SheetAnswer(),
    ]);
    final machine = fit(submission.machineAnswers ?? const []);
    final saved = submission.manualAnswers == null
        ? machine
        : fit(submission.manualAnswers!);
    return ReviewDraft._(
      answerKey: List.unmodifiable(answerKey),
      maxScore: maxScore,
      rounding: rounding,
      machineAnswers: machine,
      machineStudentCode: submission.machineStudentCode ?? '',
      machineStatus: submission.machineStatus ?? SubmissionStatus.needsReview,
      savedAnswers: saved,
      savedStudentCode: submission.studentCode ?? '',
      savedStatus: submission.status,
      savedScore: submission.score,
      answers: saved,
      studentCode: submission.studentCode ?? '',
    );
  }

  final List<int> answerKey;
  final double maxScore;
  final ScoreRounding rounding;

  final List<SheetAnswer> machineAnswers;

  /// '' when the reader found none.
  final String machineStudentCode;
  final SubmissionStatus machineStatus;

  final List<SheetAnswer> savedAnswers;
  final String savedStudentCode;
  final SubmissionStatus savedStatus;
  final double? savedScore;

  /// Answers on screen, one per question of the variant.
  final List<SheetAnswer> answers;

  /// Student number on screen; '' for none.
  final String studentCode;

  ReviewDraft _copy({List<SheetAnswer>? answers, String? studentCode}) =>
      ReviewDraft._(
        answerKey: answerKey,
        maxScore: maxScore,
        rounding: rounding,
        machineAnswers: machineAnswers,
        machineStudentCode: machineStudentCode,
        machineStatus: machineStatus,
        savedAnswers: savedAnswers,
        savedStudentCode: savedStudentCode,
        savedStatus: savedStatus,
        savedScore: savedScore,
        answers: answers ?? this.answers,
        studentCode: studentCode ?? this.studentCode,
      );

  /// Tapping [option] (0–3) of question [index] (0-based): selects it, or
  /// leaves the question blank when it was already the choice.
  ReviewDraft choose(int index, int option) {
    final current = answers[index];
    final next = current.choice == option && !current.needsReview
        ? const SheetAnswer()
        : SheetAnswer(choice: option);
    return _copy(answers: List.unmodifiable([...answers]..[index] = next));
  }

  ReviewDraft withStudentCode(String code) => _copy(studentCode: code);

  /// "Khôi phục kết quả máy": answers and student number as read.
  ReviewDraft restoreMachine() =>
      _copy(answers: machineAnswers, studentCode: machineStudentCode);

  /// Score of the answers on screen.
  SheetGrade get grade => gradeSheet(
    answers: answers,
    answerKey: answerKey,
    maxScore: maxScore,
    rounding: rounding,
  );

  /// Questions (0-based) the reader was unsure of, shown first.
  List<int> get reviewQuestions => [
    for (var i = 0; i < machineAnswers.length; i++)
      if (machineAnswers[i].needsReview) i,
  ];

  /// Questions (0-based) still unsure on screen: the teacher has not chosen
  /// an option or blank for them. While any is left the sheet stays "cần xem
  /// lại" (AGENTS.md rule 2).
  List<int> get unresolvedQuestions => [
    for (var i = 0; i < answers.length; i++)
      if (answers[i].needsReview) i,
  ];

  /// Something on screen is not saved yet.
  bool get isDirty =>
      studentCode != savedStudentCode || !_same(answers, savedAnswers);

  /// The screen shows something other than the machine result.
  bool get differsFromMachine =>
      studentCode != machineStudentCode || !_same(answers, machineAnswers);

  /// "Xác nhận đúng": a sheet to review whose machine reading is right.
  /// Never while a question is still unsure: confirming would count it wrong
  /// with no sign left.
  bool get canConfirm =>
      savedStatus == SubmissionStatus.needsReview &&
      !isDirty &&
      unresolvedQuestions.isEmpty;

  /// What to store for the answers and student number on screen. The sheet
  /// stays "cần xem lại" while [unresolvedQuestions] is not empty.
  SheetReviewSave save() {
    final g = grade;
    final fromMachine = !differsFromMachine;
    return SheetReviewSave(
      studentCode: studentCode.isEmpty ? null : studentCode,
      manualAnswers: _same(answers, machineAnswers) ? null : answers,
      score: g.score,
      correctCount: g.correctCount,
      status: unresolvedQuestions.isNotEmpty
          ? SubmissionStatus.needsReview
          : fromMachine
          ? machineStatus
          : SubmissionStatus.edited,
    );
  }

  /// Keeps the saved result and marks it as checked ("Tự động"). Throws
  /// [StateError] unless [canConfirm].
  SheetReviewSave confirm() {
    if (!canConfirm) throw StateError('sheet cannot be confirmed');
    final g = grade;
    return SheetReviewSave(
      studentCode: savedStudentCode.isEmpty ? null : savedStudentCode,
      manualAnswers: _same(savedAnswers, machineAnswers) ? null : savedAnswers,
      score: g.score,
      correctCount: g.correctCount,
      status: SubmissionStatus.auto,
    );
  }

  static bool _same(List<SheetAnswer> a, List<SheetAnswer> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
