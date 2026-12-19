/// "Bộ đề mẫu – Toán 10" made by onboarding (US-33): ten questions shuffled
/// into two variants, and the answers pre-filled on its sample sheet so the
/// teacher can try grading before writing a set.
///
/// The questions are seed data like the default tag groups: once created
/// they are ordinary rows the teacher may delete.
library;

import 'variant_plan.dart';

/// One sample question: content, options A–D and the correct one.
class SampleQuestion {
  const SampleQuestion(this.content, this.options, this.correct);

  final String content;
  final List<String> options;

  /// Index 0–3 of the correct option in [options].
  final int correct;
}

/// Subject and grade of the sample set.
const sampleSubject = 'Toán';
const sampleGrade = 10;

const sampleQuestions = [
  SampleQuestion('Cho tập hợp A = {1; 2; 3; 4}. Tập A có bao nhiêu phần tử?', [
    '3',
    '4',
    '5',
    '6',
  ], 1),
  SampleQuestion('Mệnh đề phủ định của "∀x ∈ ℝ, x² ≥ 0" là', [
    '∀x ∈ ℝ, x² < 0',
    '∃x ∈ ℝ, x² ≥ 0',
    '∃x ∈ ℝ, x² < 0',
    '∀x ∈ ℝ, x² ≤ 0',
  ], 2),
  SampleQuestion('Cho A = (1; 5] và B = [3; 7). Tập A ∩ B là', [
    '[3; 5]',
    '(1; 7)',
    '(1; 3]',
    '(5; 7)',
  ], 0),
  SampleQuestion('Tập xác định của hàm số y = √(x − 2) là', [
    '(2; +∞)',
    '(−∞; 2]',
    'ℝ',
    '[2; +∞)',
  ], 3),
  SampleQuestion('Đỉnh của parabol y = x² − 4x + 3 là', [
    'I(2; −1)',
    'I(−2; 15)',
    'I(4; 3)',
    'I(1; 0)',
  ], 0),
  SampleQuestion('Hàm số y = −2x + 5 là hàm số', [
    'Đồng biến trên ℝ',
    'Nghịch biến trên ℝ',
    'Không đổi trên ℝ',
    'Chỉ đồng biến khi x > 0',
  ], 1),
  SampleQuestion('Tập nghiệm của bất phương trình x² − 5x + 6 < 0 là', [
    '(−∞; 2)',
    '(3; +∞)',
    '(2; 3)',
    '[2; 3]',
  ], 2),
  SampleQuestion('Giá trị của sin 30° là', ['1/2', '√3/2', '√2/2', '1'], 0),
  SampleQuestion('Tam giác ABC có a = 5, b = 6, c = 7. Giá trị cos C là', [
    '1/2',
    '1/5',
    '19/35',
    '0',
  ], 1),
  SampleQuestion('Cho hình bình hành ABCD. Vectơ AB + AD bằng vectơ', [
    'AC',
    'BD',
    'CA',
    'DB',
  ], 0),
];

/// Two variants, 101 and 102, from a fixed seed so every install gets the
/// same sample.
const sampleShuffleSettings = ShuffleSettings(count: 2, startCode: 101);
const sampleShuffleSeed = 20261219;

/// Variant of the pre-filled sample sheet.
const sampleSheetVariantCode = 101;

/// "Số báo danh" filled on the sample sheet.
const sampleStudentCode = '123456';

/// Printed questions (0-based) answered wrong on the sample sheet, so
/// grading it gives 8/10 as the hint says.
const sampleWrongQuestions = {3, 7};

/// Correct answers on the sample sheet.
int get sampleCorrectCount =>
    sampleQuestions.length - sampleWrongQuestions.length;

/// Choices (0–3) filled on the sample sheet of a variant whose stored answer
/// key is [answerKey]: the key, except one option further on for
/// [sampleWrongQuestions].
List<int> sampleSheetChoices(List<int> answerKey) => [
  for (final (i, key) in answerKey.indexed)
    sampleWrongQuestions.contains(i) ? (key + 1) % 4 : key,
];
