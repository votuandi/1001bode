import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/answer_fix.dart';
import '../domain/bank_draft.dart';
import '../domain/bank_list.dart';
import '../domain/exam_list.dart';
import '../domain/exam_set.dart';
import '../domain/grading.dart';
import '../domain/question.dart';
import '../domain/question_bank.dart';
import '../domain/submission.dart';
import '../domain/tag.dart';
import '../domain/variant.dart';
import '../domain/variant_parts.dart';
import 'default_tag_groups.dart';
import 'machine_results_backfill.dart';

part 'database.g.dart';

// Tables follow "Mô hình dữ liệu" in docs/01-ke-hoach-san-pham.md. Rows map
// straight onto the immutable classes in lib/domain/, so nothing outside
// lib/data/ sees a Drift type.

@UseRowClass(ExamSet)
@TableIndex(name: 'exam_set_created_at', columns: {#createdAt})
@TableIndex(name: 'exam_set_updated_at', columns: {#updatedAt})
class ExamSets extends Table {
  @override
  String get tableName => 'exam_set';

  TextColumn get id => text()();
  TextColumn get shortId => text().withLength(min: 6, max: 6).unique()();
  TextColumn get title => text()();
  TextColumn get subject => text().nullable()();
  IntColumn get grade => integer().nullable()();
  IntColumn get durationMin => integer().nullable()();
  RealColumn get maxScore => real().withDefault(const Constant(10))();
  RealColumn get roundingStep => real().withDefault(const Constant(0.25))();
  TextColumn get status => textEnum<ExamSetStatus>()();
  DateTimeColumn get createdAt => dateTime()();

  /// v3 (US-09): planned number of questions ("Số câu", set in US-10).
  IntColumn get questionCount => integer().nullable()();

  /// v3 (US-09): last change to the set or its questions; the list sorts by it.
  DateTimeColumn get updatedAt => dateTime()();

  /// v5 (US-19): "Kỳ kiểm tra" printed in the header, e.g. "Kiểm tra 15 phút".
  TextColumn get examPeriod => text().nullable()();

  /// v6 (US-21): when the variants were first exported as PDF ("đã phát
  /// hành"); null until then and again after "Trộn lại toàn bộ".
  DateTimeColumn get publishedAt => dateTime().nullable()();

  /// v10 (US-33): the "Bộ đề mẫu" made by onboarding; deleted like any set
  /// and left out of the free-tier limit (US-43).
  BoolColumn get isSample => boolean().withDefault(const Constant(false))();

  /// v11 (US-34): "Số mã đề" first offered by "Trộn đề", copied from the
  /// defaults in Cài đặt when the set is made; null for older sets (4).
  IntColumn get variantCount => integer().nullable()();

  /// v11 (US-34): exam paper font size, copied from the defaults in Cài đặt
  /// when the set is made; null for older sets (12 pt).
  RealColumn get pdfFontSize => real().nullable()();

  /// v18 (US-54): "4 đáp án" or "3 phần"; older sets are "4 đáp án".
  TextColumn get kind =>
      textEnum<ExamSetKind>().withDefault(Constant(ExamSetKind.mcq4.name))();

  /// v18 (US-54): points per question of each part; null unless "3 phần".
  TextColumn get partPoints =>
      text().nullable().map(const PartPointsConverter())();

  /// v21 (US-58): planned questions of each part; null unless "3 phần".
  TextColumn get partCounts =>
      text().nullable().map(const PartCountsConverter())();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@UseRowClass(Question)
@TableIndex(name: 'question_exam_set', columns: {#examSetId, #position})
@TableIndex(name: 'question_source_bank', columns: {#sourceBankId})
class Questions extends Table {
  @override
  String get tableName => 'question';

  TextColumn get id => text()();
  TextColumn get examSetId =>
      text().references(ExamSets, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get type => text().map(const QuestionTypeConverter())();
  TextColumn get content => text()();
  TextColumn get imagePath => text().nullable()();
  BoolColumn get lockOptionOrder =>
      boolean().withDefault(const Constant(false))();
  TextColumn get groupId => text().nullable()();
  // Immutable passage snapshot on each member, including after delete/undo.
  TextColumn get passage => text().nullable()();
  BoolColumn get shuffleWithinGroup =>
      boolean().withDefault(const Constant(false))();

  /// v2: bank question this was copied from; no foreign key (a copy).
  TextColumn get sourceBankId => text().nullable()();

  /// v4 (US-14): the question stays at [position] in every variant.
  BoolColumn get keepPosition => boolean().withDefault(const Constant(false))();

  /// v4 (US-14): the "lock the answer order" hint was shown for this
  /// question; it is not shown again.
  BoolColumn get optionLockHintDone =>
      boolean().withDefault(const Constant(false))();

  /// v9 (US-28): "Cho điểm câu này với mọi bài".
  BoolColumn get scoreAll => boolean().withDefault(const Constant(false))();

  /// v18 (US-54): accepted answers of a short-answer question, JSON array.
  TextColumn get shortAnswers => text()
      .map(const StringListConverter())
      .withDefault(const Constant('[]'))();

  /// v20 (US-57): typed answers that cannot be accepted, JSON array.
  TextColumn get unfinishedAnswers => text()
      .map(const StringListConverter())
      .withDefault(const Constant('[]'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@UseRowClass(AnswerOption)
class AnswerOptions extends Table {
  @override
  String get tableName => 'option';

  TextColumn get id => text()();
  TextColumn get questionId =>
      text().references(Questions, #id, onDelete: KeyAction.cascade)();
  IntColumn get originalIndex => integer().check(
    const CustomExpression<bool>('original_index BETWEEN 0 AND 3'),
  )();
  TextColumn get content => text()();
  TextColumn get imagePath => text().nullable()();
  BoolColumn get isCorrect => boolean().withDefault(const Constant(false))();

  /// v19 (US-56): Đúng/Sai of a true/false statement not chosen yet.
  BoolColumn get undecided => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {questionId, originalIndex},
  ];
}

@UseRowClass(Variant)
class Variants extends Table {
  @override
  String get tableName => 'variant';

  TextColumn get id => text()();
  TextColumn get examSetId =>
      text().references(ExamSets, #id, onDelete: KeyAction.cascade)();
  IntColumn get code => integer()();
  IntColumn get seed => integer()();
  TextColumn get questionOrder => text().map(const IntListConverter())();
  TextColumn get optionOrders => text().map(const IntMatrixConverter())();
  TextColumn get answerKey => text().map(const IntListConverter())();
  TextColumn get contentHash => text()();

  /// v18 (US-54): Phần II and III as shuffled, with their answers; the
  /// columns above are then Phần I. Null for a "4 đáp án" set.
  TextColumn get trueFalse =>
      text().nullable().map(const TrueFalsePartConverter())();
  TextColumn get shortAnswer =>
      text().nullable().map(const ShortAnswerPartConverter())();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {examSetId, code},
  ];
}

/// Shared sheets without a usable variant have no score or variant FK yet.
class PendingSheets extends Table {
  TextColumn get id => text()();
  TextColumn get examSetId =>
      text().references(ExamSets, #id, onDelete: KeyAction.cascade)();
  TextColumn get studentCode => text().nullable()();
  TextColumn get rawMarks => text().map(const DoubleMatrixConverter())();
  TextColumn get machineAnswers => text().map(const SheetAnswersConverter())();
  TextColumn get imagePath => text().nullable()();
  DateTimeColumn get scannedAt => dateTime()();
  BoolColumn get blankCode => boolean()();

  /// v18 (US-54): Phần II and III, as in [Submissions].
  TextColumn get partMarks =>
      text().nullable().map(const SheetPartMarksConverter())();
  TextColumn get machinePartAnswers =>
      text().nullable().map(const SheetPartAnswersConverter())();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@UseRowClass(Submission)
@TableIndex(name: 'submission_variant', columns: {#variantId})
class Submissions extends Table {
  @override
  String get tableName => 'submission';

  TextColumn get id => text()();
  TextColumn get variantId =>
      text().references(Variants, #id, onDelete: KeyAction.cascade)();
  TextColumn get studentCode => text().nullable()();
  TextColumn get rawMarks => text().map(const DoubleMatrixConverter())();
  RealColumn get score => real().nullable()();
  IntColumn get correctCount => integer().nullable()();
  TextColumn get status => textEnum<SubmissionStatus>()();
  TextColumn get imagePath => text().nullable()();
  DateTimeColumn get scannedAt => dateTime()();

  /// v8 (US-27): the reader's answers, student number and status as graded,
  /// never changed afterwards ("Khôi phục kết quả máy").
  TextColumn get machineAnswers =>
      text().nullable().map(const SheetAnswersConverter())();
  TextColumn get machineStudentCode => text().nullable()();
  TextColumn get machineStatus => textEnum<SubmissionStatus>().nullable()();

  /// v8 (US-27): the teacher's answers; null while none was changed.
  TextColumn get manualAnswers =>
      text().nullable().map(const SheetAnswersConverter())();

  /// v18 (US-54): Phần II and III of a "3 phần" sheet, null on others.
  TextColumn get partMarks =>
      text().nullable().map(const SheetPartMarksConverter())();
  TextColumn get machinePartAnswers =>
      text().nullable().map(const SheetPartAnswersConverter())();
  TextColumn get manualPartAnswers =>
      text().nullable().map(const SheetPartAnswersConverter())();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// v9 (US-28): log of correct answers changed on a locked set.
@UseRowClass(AnswerChange)
@TableIndex(name: 'answer_change_exam_set', columns: {#examSetId, #changedAt})
class AnswerChanges extends Table {
  @override
  String get tableName => 'answer_change';

  TextColumn get id => text()();
  TextColumn get examSetId =>
      text().references(ExamSets, #id, onDelete: KeyAction.cascade)();
  TextColumn get questionId =>
      text().references(Questions, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();

  /// Original option index 0–3, or -1 for "every sheet scores".
  IntColumn get fromAnswer => integer()();
  IntColumn get toAnswer => integer()();
  DateTimeColumn get changedAt => dateTime()();
  IntColumn get regradedCount => integer()();
  IntColumn get changedScoreCount => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

// v2 (US-45): question bank and tags. Bank tables mirror question/option.

@UseRowClass(BankQuestion)
@TableIndex(name: 'bank_question_content_hash', columns: {#contentHash})
class BankQuestions extends Table {
  @override
  String get tableName => 'bank_question';

  TextColumn get id => text()();
  TextColumn get type => text().map(const QuestionTypeConverter())();
  TextColumn get content => text()();
  TextColumn get imagePath => text().nullable()();
  BoolColumn get lockOptionOrder =>
      boolean().withDefault(const Constant(false))();
  TextColumn get contentHash => text()();
  DateTimeColumn get createdAt => dateTime()();

  /// v13 (US-48): last save of the content or answers, for "Mới sửa".
  DateTimeColumn get updatedAt => dateTime()();

  /// v18 (US-54): as [Questions.shortAnswers].
  TextColumn get shortAnswers => text()
      .map(const StringListConverter())
      .withDefault(const Constant('[]'))();

  /// v20 (US-57): as [Questions.unfinishedAnswers].
  TextColumn get unfinishedAnswers => text()
      .map(const StringListConverter())
      .withDefault(const Constant('[]'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@UseRowClass(BankOption)
class BankOptions extends Table {
  @override
  String get tableName => 'bank_option';

  TextColumn get id => text()();
  TextColumn get bankQuestionId =>
      text().references(BankQuestions, #id, onDelete: KeyAction.cascade)();
  IntColumn get originalIndex => integer().check(
    const CustomExpression<bool>('original_index BETWEEN 0 AND 3'),
  )();
  TextColumn get content => text()();
  TextColumn get imagePath => text().nullable()();
  BoolColumn get isCorrect => boolean().withDefault(const Constant(false))();

  /// v19 (US-56): Đúng/Sai of a true/false statement not chosen yet.
  BoolColumn get undecided => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {bankQuestionId, originalIndex},
  ];
}

/// v19 (US-56): what is typed in the bank editor and not saved yet, so that
/// closing the app loses nothing. [id] is the bank question being edited, or
/// `new`. Never counted or listed as a bank question.
@DataClassName('BankDraftRow')
class BankDrafts extends Table {
  @override
  String get tableName => 'bank_draft';

  TextColumn get id => text()();
  TextColumn get draft => text().map(const BankDraftConverter())();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@UseRowClass(TagGroup)
class TagGroups extends Table {
  @override
  String get tableName => 'tag_group';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get color => textEnum<TagColor>()();
  BoolColumn get singleSelect => boolean()();
  BoolColumn get forQuestions => boolean()();
  BoolColumn get forExamSets => boolean()();
  IntColumn get position => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@UseRowClass(Tag)
@TableIndex(name: 'tag_group_position', columns: {#groupId, #position})
class Tags extends Table {
  @override
  String get tableName => 'tag';

  TextColumn get id => text()();
  TextColumn get groupId =>
      text().references(TagGroups, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  IntColumn get position => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Link rows only: deleting a tag or a question removes the link, never the
/// other side.
@TableIndex(name: 'bank_question_tag_tag', columns: {#tagId, #bankQuestionId})
class BankQuestionTags extends Table {
  @override
  String get tableName => 'bank_question_tag';

  TextColumn get bankQuestionId =>
      text().references(BankQuestions, #id, onDelete: KeyAction.cascade)();
  TextColumn get tagId =>
      text().references(Tags, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column<Object>> get primaryKey => {bankQuestionId, tagId};
}

class SchoolClasses extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  @override
  Set<Column<Object>> get primaryKey => {id};
}

class Pupils extends Table {
  TextColumn get classId =>
      text().references(SchoolClasses, #id, onDelete: KeyAction.cascade)();
  TextColumn get studentCode => text()();
  TextColumn get fullName => text()();
  @override
  Set<Column<Object>> get primaryKey => {classId, studentCode};
}

class ExamClasses extends Table {
  TextColumn get examSetId =>
      text().references(ExamSets, #id, onDelete: KeyAction.cascade)();
  TextColumn get classId =>
      text().references(SchoolClasses, #id, onDelete: KeyAction.cascade)();
  @override
  Set<Column<Object>> get primaryKey => {examSetId, classId};
}

@TableIndex(name: 'exam_set_tag_tag', columns: {#tagId, #examSetId})
class ExamSetTags extends Table {
  @override
  String get tableName => 'exam_set_tag';

  TextColumn get examSetId =>
      text().references(ExamSets, #id, onDelete: KeyAction.cascade)();
  TextColumn get tagId =>
      text().references(Tags, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column<Object>> get primaryKey => {examSetId, tagId};
}

/// v5 (US-19): school details printed on every exam (Cài đặt › Thông tin in
/// trên đề). A single row with id 1; blank fields are stored as null.
@DataClassName('PrintHeaderRow')
class PrintHeaders extends Table {
  @override
  String get tableName => 'print_header';

  IntColumn get id => integer()();
  TextColumn get department => text().nullable()();
  TextColumn get school => text().nullable()();
  TextColumn get groupName => text().nullable()();
  TextColumn get schoolYear => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// v7 (US-25): app preferences (Cài đặt › Chấm bài). A single row with id 1;
/// no row means every default.
@DataClassName('AppSettingRow')
class AppSettings extends Table {
  @override
  String get tableName => 'app_setting';

  IntColumn get id => integer()();
  BoolColumn get gradingSound => boolean().withDefault(const Constant(true))();
  BoolColumn get gradingVibration =>
      boolean().withDefault(const Constant(true))();

  /// v10 (US-33): the three intro screens were seen once (finished or
  /// skipped); they no longer open by themselves.
  BoolColumn get onboardingDone =>
      boolean().withDefault(const Constant(false))();

  /// v11 (US-34): "Tự chuyển phiếu tiếp sau 2 giây".
  BoolColumn get gradingAutoAdvance =>
      boolean().withDefault(const Constant(true))();

  /// v11 (US-34): "Mặc định cho bộ đề mới", copied into each new set.
  RealColumn get defaultMaxScore => real().withDefault(const Constant(10))();
  RealColumn get defaultRoundingStep =>
      real().withDefault(const Constant(0.25))();
  IntColumn get defaultVariantCount =>
      integer().withDefault(const Constant(4))();
  RealColumn get defaultPdfFontSize => real().withDefault(const Constant(12))();

  /// v12 (US-35): "Gửi báo lỗi tự động"; on until the teacher turns it off.
  BoolColumn get crashReports => boolean().withDefault(const Constant(true))();

  /// v13 (US-48): filter, sort and grouping of the question bank (K01, K02).
  /// Tag ids as a JSON array; the group is a tag group id, null for none.
  TextColumn get bankFilterTagIds => text().withDefault(const Constant('[]'))();
  TextColumn get bankSort => textEnum<BankSort>().withDefault(
    Constant(BankSort.recentlyEdited.name),
  )();
  TextColumn get bankGroupBy => text().nullable()();

  /// v14 (US-52): independent of the question bank.
  TextColumn get examFilterTagIds => text().withDefault(const Constant('[]'))();
  TextColumn get examSort => textEnum<ExamSort>().withDefault(
    Constant(ExamSort.recentlyEdited.name),
  )();
  TextColumn get examGroupBy => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// JSON array of ints, e.g. an answer key `[2,1,1,0,3]`.
class IntListConverter extends TypeConverter<List<int>, String> {
  const IntListConverter();

  @override
  List<int> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as List<dynamic>).cast<int>().toList();

  @override
  String toSql(List<int> value) => jsonEncode(value);
}

/// JSON array of int arrays, e.g. per-question option orders.
class IntMatrixConverter extends TypeConverter<List<List<int>>, String> {
  const IntMatrixConverter();

  @override
  List<List<int>> fromSql(String fromDb) => [
    for (final row in jsonDecode(fromDb) as List<dynamic>)
      (row as List<dynamic>).cast<int>().toList(),
  ];

  @override
  String toSql(List<List<int>> value) => jsonEncode(value);
}

/// JSON array of number arrays, e.g. per-bubble fill darkness.
class DoubleMatrixConverter extends TypeConverter<List<List<double>>, String> {
  const DoubleMatrixConverter();

  @override
  List<List<double>> fromSql(String fromDb) => [
    for (final row in jsonDecode(fromDb) as List<dynamic>)
      [for (final v in row as List<dynamic>) (v as num).toDouble()],
  ];

  @override
  String toSql(List<List<double>> value) => jsonEncode(value);
}

/// JSON array, one entry per question: 0–3 for the option (A–D), null for
/// blank, -1 for several marks, -2 for unsure.
class SheetAnswersConverter extends TypeConverter<List<SheetAnswer>, String> {
  const SheetAnswersConverter();

  static const _multiple = -1;
  static const _review = -2;

  @override
  List<SheetAnswer> fromSql(String fromDb) =>
      decode(jsonDecode(fromDb) as List<dynamic>);

  @override
  String toSql(List<SheetAnswer> value) => jsonEncode(encode(value));

  static List<SheetAnswer> decode(List<dynamic> json) => [
    for (final v in json)
      switch (v as int?) {
        null => const SheetAnswer(),
        _multiple => const SheetAnswer(multiple: true),
        _review => const SheetAnswer(needsReview: true),
        final choice => SheetAnswer(choice: choice),
      },
  ];

  static List<int?> encode(List<SheetAnswer> value) => [
    for (final a in value)
      a.needsReview
          ? _review
          : a.multiple
          ? _multiple
          : a.choice,
  ];
}

/// Question types under the names of the product plan: `mcq4`, `true_false`,
/// `short_answer`.
class QuestionTypeConverter extends TypeConverter<QuestionType, String> {
  const QuestionTypeConverter();

  @override
  QuestionType fromSql(String fromDb) => switch (fromDb) {
    'mcq4' => QuestionType.mcq4,
    'true_false' => QuestionType.trueFalse,
    'short_answer' => QuestionType.shortAnswer,
    _ => throw FormatException('Unknown question type', fromDb),
  };

  @override
  String toSql(QuestionType value) => switch (value) {
    QuestionType.mcq4 => 'mcq4',
    QuestionType.trueFalse => 'true_false',
    QuestionType.shortAnswer => 'short_answer',
  };
}

/// JSON array of strings, e.g. accepted short answers `["0,5","0,50"]`.
class StringListConverter extends TypeConverter<List<String>, String> {
  const StringListConverter();

  @override
  List<String> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as List<dynamic>).cast<String>().toList();

  @override
  String toSql(List<String> value) => jsonEncode(value);
}

class BankDraftConverter extends TypeConverter<BankDraft, String> {
  const BankDraftConverter();

  @override
  BankDraft fromSql(String fromDb) =>
      BankDraft.fromJson(jsonDecode(fromDb) as Map<String, dynamic>);

  @override
  String toSql(BankDraft value) => jsonEncode(value.toJson());
}

/// Points per question of Phần I, II, III: `[0.25,1.0,0.5]`.
class PartPointsConverter extends TypeConverter<PartPoints, String> {
  const PartPointsConverter();

  @override
  PartPoints fromSql(String fromDb) {
    final [part1, part2, part3] = (jsonDecode(fromDb) as List<dynamic>)
        .cast<num>();
    return PartPoints(
      part1: part1.toDouble(),
      part2: part2.toDouble(),
      part3: part3.toDouble(),
    );
  }

  @override
  String toSql(PartPoints value) =>
      jsonEncode([value.part1, value.part2, value.part3]);
}

/// Planned questions of Phần I, II, III: `[12,4,6]`.
class PartCountsConverter extends TypeConverter<SheetPartCounts, String> {
  const PartCountsConverter();

  @override
  SheetPartCounts fromSql(String fromDb) {
    final [part1, part2, part3] = (jsonDecode(fromDb) as List<dynamic>)
        .cast<int>();
    return SheetPartCounts(
      multipleChoice: part1,
      trueFalse: part2,
      shortAnswer: part3,
    );
  }

  @override
  String toSql(SheetPartCounts value) =>
      jsonEncode([for (final part in SheetPart.values) value.of(part)]);
}

List<List<T>> _matrix<T>(Object? json) => [
  for (final row in json! as List<dynamic>)
    (row as List<dynamic>).cast<T>().toList(),
];

/// JSON object: question order, statement orders and answers of Phần II.
class TrueFalsePartConverter extends TypeConverter<TrueFalsePart, String> {
  const TrueFalsePartConverter();

  @override
  TrueFalsePart fromSql(String fromDb) {
    final json = jsonDecode(fromDb) as Map<String, dynamic>;
    return TrueFalsePart(
      questionOrder: (json['question_order'] as List<dynamic>)
          .cast<int>()
          .toList(),
      statementOrders: _matrix<int>(json['statement_orders']),
      answerKey: _matrix<bool>(json['answer_key']),
    );
  }

  @override
  String toSql(TrueFalsePart value) => jsonEncode({
    'question_order': value.questionOrder,
    'statement_orders': value.statementOrders,
    'answer_key': value.answerKey,
  });
}

/// JSON object: question order and accepted answers of Phần III.
class ShortAnswerPartConverter extends TypeConverter<ShortAnswerPart, String> {
  const ShortAnswerPartConverter();

  @override
  ShortAnswerPart fromSql(String fromDb) {
    final json = jsonDecode(fromDb) as Map<String, dynamic>;
    return ShortAnswerPart(
      questionOrder: (json['question_order'] as List<dynamic>)
          .cast<int>()
          .toList(),
      answerKey: _matrix<String>(json['answer_key']),
    );
  }

  @override
  String toSql(ShortAnswerPart value) => jsonEncode({
    'question_order': value.questionOrder,
    'answer_key': value.answerKey,
  });
}

/// JSON object with the bubble darkness of Phần II and III.
class SheetPartMarksConverter extends TypeConverter<SheetPartMarks, String> {
  const SheetPartMarksConverter();

  @override
  SheetPartMarks fromSql(String fromDb) {
    final json = jsonDecode(fromDb) as Map<String, dynamic>;
    List<List<List<double>>> part(String key) => [
      for (final question in json[key] as List<dynamic>)
        [
          for (final group in _matrix<num>(question))
            [for (final v in group) v.toDouble()],
        ],
    ];
    return SheetPartMarks(
      trueFalse: part('true_false'),
      shortAnswer: part('short_answer'),
    );
  }

  @override
  String toSql(SheetPartMarks value) => jsonEncode({
    'true_false': value.trueFalse,
    'short_answer': value.shortAnswer,
  });
}

/// JSON object with the answers of Phần II and III, each coded as in
/// [SheetAnswersConverter].
class SheetPartAnswersConverter
    extends TypeConverter<SheetPartAnswers, String> {
  const SheetPartAnswersConverter();

  @override
  SheetPartAnswers fromSql(String fromDb) {
    final json = jsonDecode(fromDb) as Map<String, dynamic>;
    List<List<SheetAnswer>> part(String key) => [
      for (final question in json[key] as List<dynamic>)
        SheetAnswersConverter.decode(question as List<dynamic>),
    ];
    return SheetPartAnswers(
      trueFalse: part('true_false'),
      shortAnswer: part('short_answer'),
    );
  }

  @override
  String toSql(SheetPartAnswers value) => jsonEncode({
    'true_false': value.trueFalse.map(SheetAnswersConverter.encode).toList(),
    'short_answer': value.shortAnswer
        .map(SheetAnswersConverter.encode)
        .toList(),
  });
}

@DriftDatabase(
  tables: [
    ExamSets,
    Questions,
    AnswerOptions,
    Variants,
    Submissions,
    PendingSheets,
    BankQuestions,
    BankOptions,
    BankDrafts,
    TagGroups,
    Tags,
    BankQuestionTags,
    ExamSetTags,
    PrintHeaders,
    AppSettings,
    SchoolClasses,
    Pupils,
    ExamClasses,
    AnswerChanges,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Opens [executor], or the app's database file when omitted.
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  static const fileName = 'bode1001';

  @override
  int get schemaVersion => 21;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await seedDefaultTagGroups(this);
    },
    // Each new version: bump schemaVersion, add an `if (from < n)` step,
    // then freeze the new schema and regenerate the test helpers:
    //   dart run drift_dev schema dump lib/data/database.dart test/data/drift_schemas/
    //   dart run drift_dev schema generate test/data/drift_schemas/ test/data/migrations/generated/
    // and add a case to test/data/migration_test.dart.
    onUpgrade: (m, from, to) async {
      // Table rebuilds below must not cascade; SQLite ignores this pragma
      // inside a transaction, and foreign keys are already off then.
      await customStatement('PRAGMA foreign_keys = OFF');
      if (from < 2) {
        // US-45: question bank and tags.
        await m.addColumn(questions, questions.sourceBankId);
        await m.createTable(bankQuestions);
        await m.createTable(bankOptions);
        await m.createTable(tagGroups);
        await m.createTable(tags);
        await m.createTable(bankQuestionTags);
        await m.createTable(examSetTags);
        await m.createIndex(bankQuestionContentHash);
        await m.createIndex(tagGroupPosition);
        await m.createIndex(bankQuestionTagTag);
        await m.createIndex(examSetTagTag);
        await seedDefaultTagGroups(this);
      }
      if (from < 3) {
        // US-09: planned question count and last-edited time. SQLite cannot
        // add a NOT NULL column without a constant default, so the table is
        // rebuilt; existing sets start with updated_at = created_at. Foreign
        // keys are off during migrations (turned on in beforeOpen), so the
        // rebuild does not cascade into questions or variants.
        await m.alterTable(
          TableMigration(
            examSets,
            // The rebuild uses today's table, so it also brings the v5
            // exam_period, v6 published_at, v10 is_sample and v11
            // variant_count, pdf_font_size, v18 kind, part_points and v21
            // part_counts columns (empty); the later steps then skip them.
            newColumns: [
              examSets.questionCount,
              examSets.updatedAt,
              examSets.examPeriod,
              examSets.publishedAt,
              examSets.isSample,
              examSets.variantCount,
              examSets.pdfFontSize,
              examSets.kind,
              examSets.partPoints,
              examSets.partCounts,
            ],
            columnTransformer: {examSets.updatedAt: examSets.createdAt},
          ),
        );
        await m.createIndex(examSetUpdatedAt);
      }
      if (from < 4) {
        // US-14: shuffle options of a question; both start off.
        await m.addColumn(questions, questions.keepPosition);
        await m.addColumn(questions, questions.optionLockHintDone);
      }
      if (from < 5) {
        // US-19: header details; the exam period starts empty. Databases
        // older than v3 already got the column from the rebuild above.
        if (from >= 3) await m.addColumn(examSets, examSets.examPeriod);
        await m.createTable(printHeaders);
      }
      if (from < 6) {
        // US-21: no set has been exported yet. Databases older than v3 got
        // the column from the rebuild above.
        if (from >= 3) await m.addColumn(examSets, examSets.publishedAt);
      }
      if (from < 7) {
        // US-25: grading sound and vibration, both on by default.
        await m.createTable(appSettings);
      }
      if (from < 8) {
        // US-27: keep the machine result apart from fixes by hand.
        await m.addColumn(submissions, submissions.machineAnswers);
        await m.addColumn(submissions, submissions.machineStudentCode);
        await m.addColumn(submissions, submissions.machineStatus);
        await m.addColumn(submissions, submissions.manualAnswers);
        await backfillMachineResults(this);
      }
      if (from < 9) {
        // US-28: change a correct answer of a locked set and keep a log.
        await m.addColumn(questions, questions.scoreAll);
        await m.createTable(answerChanges);
        await m.createIndex(answerChangeExamSet);
      }
      if (from < 10) {
        // US-33: sample set flag; the v3 rebuild above already brings it.
        if (from >= 3) await m.addColumn(examSets, examSets.isSample);
        // The v7 step above creates app_setting with today's columns.
        if (from >= 7) {
          await m.addColumn(appSettings, appSettings.onboardingDone);
        }
        // Someone upgrading already knows the app: no intro screens.
        await customStatement(
          'INSERT INTO app_setting (id, onboarding_done) VALUES (1, 1) '
          'ON CONFLICT (id) DO UPDATE SET onboarding_done = 1',
        );
      }
      if (from < 11) {
        // US-34: defaults for new sets and auto-advance. Existing sets keep
        // null (the old fixed 4 variants and 12 pt); the v3 rebuild and the
        // v7 table creation above already bring today's columns.
        if (from >= 3) {
          await m.addColumn(examSets, examSets.variantCount);
          await m.addColumn(examSets, examSets.pdfFontSize);
        }
        if (from >= 7) {
          await m.addColumn(appSettings, appSettings.gradingAutoAdvance);
          await m.addColumn(appSettings, appSettings.defaultMaxScore);
          await m.addColumn(appSettings, appSettings.defaultRoundingStep);
          await m.addColumn(appSettings, appSettings.defaultVariantCount);
          await m.addColumn(appSettings, appSettings.defaultPdfFontSize);
        }
      }
      if (from < 12) {
        // US-35: crash reports on, as for a fresh install.
        if (from >= 7) {
          await m.addColumn(appSettings, appSettings.crashReports);
        }
      }
      if (from < 13) {
        // US-48: last-edited time of bank questions (old ones start at
        // created_at; the table is rebuilt for the NOT NULL column, foreign
        // keys being off so options and tag links stay; alterTable recreates
        // its index), an index to count
        // exam sets using a bank question, and the bank list preferences.
        // Databases older than v2 or v7 got today's tables above.
        if (from >= 2) {
          await m.alterTable(
            TableMigration(
              bankQuestions,
              // Today's table also brings the v18 short_answers and the v20
              // unfinished_answers.
              newColumns: [
                bankQuestions.updatedAt,
                bankQuestions.shortAnswers,
                bankQuestions.unfinishedAnswers,
              ],
              columnTransformer: {
                bankQuestions.updatedAt: bankQuestions.createdAt,
              },
            ),
          );
        }
        await m.createIndex(questionSourceBank);
        if (from >= 7) {
          await m.addColumn(appSettings, appSettings.bankFilterTagIds);
          await m.addColumn(appSettings, appSettings.bankSort);
          await m.addColumn(appSettings, appSettings.bankGroupBy);
        }
      }
      if (from < 17) await m.createTable(pendingSheets);
      if (from < 16) {
        await m.createTable(schoolClasses);
        await m.createTable(pupils);
        await m.createTable(examClasses);
      }
      if (from < 15) {
        await m.addColumn(questions, questions.passage);
        await m.addColumn(questions, questions.shuffleWithinGroup);
      }
      if (from >= 7 && from < 14) {
        await m.addColumn(appSettings, appSettings.examFilterTagIds);
        await m.addColumn(appSettings, appSettings.examSort);
        await m.addColumn(appSettings, appSettings.examGroupBy);
      }
      if (from < 18) {
        // US-54: true/false and short-answer questions, "3 phần" sets. Only
        // new columns: old sets become "4 đáp án" and no stored answer key,
        // order or score is rewritten. Tables made or rebuilt by a step
        // above already have today's columns.
        await m.addColumn(questions, questions.shortAnswers);
        if (from >= 3) {
          await m.addColumn(examSets, examSets.kind);
          await m.addColumn(examSets, examSets.partPoints);
        }
        if (from >= 13) {
          await m.addColumn(bankQuestions, bankQuestions.shortAnswers);
        }
        await m.addColumn(variants, variants.trueFalse);
        await m.addColumn(variants, variants.shortAnswer);
        await m.addColumn(submissions, submissions.partMarks);
        await m.addColumn(submissions, submissions.machinePartAnswers);
        await m.addColumn(submissions, submissions.manualPartAnswers);
        if (from >= 17) {
          await m.addColumn(pendingSheets, pendingSheets.partMarks);
          await m.addColumn(pendingSheets, pendingSheets.machinePartAnswers);
        }
      }
      if (from < 19) {
        // US-56: every stored statement already has its Đúng or Sai.
        await m.addColumn(answerOptions, answerOptions.undecided);
        if (from >= 2) await m.addColumn(bankOptions, bankOptions.undecided);
        await m.createTable(bankDrafts);
      }
      if (from < 20) {
        // US-57: every stored short answer is an accepted one.
        await m.addColumn(questions, questions.unfinishedAnswers);
        if (from >= 13) {
          await m.addColumn(bankQuestions, bankQuestions.unfinishedAnswers);
        }
      }
      if (from < 21) {
        // US-58: no screen made a "3 phần" set before, so none has a count.
        if (from >= 3) await m.addColumn(examSets, examSets.partCounts);
      }
    },
    beforeOpen: (details) async {
      // SQLite leaves foreign keys off per connection; cascades need them.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  static QueryExecutor _openConnection() => driftDatabase(
    name: fileName,
    native: const DriftNativeOptions(
      databaseDirectory: getApplicationSupportDirectory,
    ),
  );
}
