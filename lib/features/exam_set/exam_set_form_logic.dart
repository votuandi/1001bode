/// Input rules of the exam-set form (US-10), kept out of the widget so they
/// can be tested without a screen.
library;

import '../../domain/exam_parts.dart';

const minQuestionCount = 1;
const maxQuestionCount = 60;
const maxMaxScore = 100.0;
const minDurationMin = 1;
const maxDurationMin = 300;

/// Grades of THCS and THPT the "Lớp" picker offers.
const gradeOptions = [6, 7, 8, 9, 10, 11, 12];

enum QuestionCountError { missing, tooFew, tooMany }

enum MaxScoreError { missing, outOfRange }

enum DurationError { outOfRange }

/// A number typed with a decimal comma or point; null when it is not one.
double? parseDecimal(String text) =>
    double.tryParse(text.trim().replaceAll(',', '.'));

/// Whole number; null when [text] is empty or not an integer.
int? parseWhole(String text) => int.tryParse(text.trim());

QuestionCountError? validateQuestionCount(String text) {
  final value = parseWhole(text);
  if (value == null) return QuestionCountError.missing;
  if (value < minQuestionCount) return QuestionCountError.tooFew;
  if (value > maxQuestionCount) return QuestionCountError.tooMany;
  return null;
}

MaxScoreError? validateMaxScore(String text) {
  final value = parseDecimal(text);
  if (value == null) return MaxScoreError.missing;
  if (value <= 0 || value > maxMaxScore) return MaxScoreError.outOfRange;
  return null;
}

enum PartCountError { missing, tooMany }

/// Questions of [part]: 0 leaves the part out, the answer sheet sets the most
/// (US-58-AC2).
PartCountError? validatePartCount(SheetPart part, String text) {
  final value = parseWhole(text);
  if (value == null) return PartCountError.missing;
  return value > part.maxQuestions ? PartCountError.tooMany : null;
}

/// Points of one question: 0,01–100 with at most two decimals, so what the
/// screens show is exactly what is added up.
MaxScoreError? validatePartPoints(String text) {
  final error = validateMaxScore(text);
  if (error != null) return error;
  final cents = parseDecimal(text)! * 100;
  return (cents - cents.roundToDouble()).abs() > 1e-6
      ? MaxScoreError.outOfRange
      : null;
}

enum PartTotalsError { empty, tooManyPoints }

PartTotalsError? validatePartTotals(PartStructure parts) {
  if (parts.counts.total == 0) return PartTotalsError.empty;
  return parts.points.maxScore(parts.counts) > maxMaxScore
      ? PartTotalsError.tooManyPoints
      : null;
}

/// The duration is optional; when given it is 1–300 whole minutes.
DurationError? validateDuration(String text) {
  if (text.trim().isEmpty) return null;
  final value = parseWhole(text);
  if (value == null || value < minDurationMin || value > maxDurationMin) {
    return DurationError.outOfRange;
  }
  return null;
}
