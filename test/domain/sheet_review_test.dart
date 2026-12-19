import 'package:bode1001/domain/grading.dart';
import 'package:bode1001/domain/scoring.dart';
import 'package:bode1001/domain/sheet_review.dart';
import 'package:bode1001/domain/submission.dart';
import 'package:flutter_test/flutter_test.dart';

const _a = SheetAnswer(choice: 0);
const _b = SheetAnswer(choice: 1);
const _blank = SheetAnswer();
const _review = SheetAnswer(needsReview: true);
const _multi = SheetAnswer(multiple: true);

/// 20 questions, key all A; the machine read 16 A, question 7 unsure,
/// question 12 B, question 15 several marks, question 20 blank.
final _key = List.filled(20, 0);
final _machine = [
  for (var i = 0; i < 20; i++)
    switch (i) {
      6 => _review,
      11 => _b,
      14 => _multi,
      19 => _blank,
      _ => _a,
    },
];

/// The same sheet with question 7 read as A: nothing left unsure.
final _sure = [for (final (i, a) in _machine.indexed) i == 6 ? _a : a];

Submission _sheet({
  List<SheetAnswer>? manual,
  List<SheetAnswer>? machine,
  String? studentCode = '012345',
  SubmissionStatus status = SubmissionStatus.needsReview,
  double score = 8,
}) => Submission(
  id: 's1',
  variantId: 'v1',
  studentCode: studentCode,
  rawMarks: const [],
  score: score,
  correctCount: 16,
  status: status,
  scannedAt: DateTime(2026, 12, 19),
  machineAnswers: machine ?? _machine,
  machineStudentCode: '012345',
  machineStatus: SubmissionStatus.needsReview,
  manualAnswers: manual,
);

ReviewDraft _open(Submission s) => ReviewDraft.open(
  submission: s,
  answerKey: _key,
  maxScore: 10,
  rounding: ScoreRounding.quarter,
);

void main() {
  group('US-27-AC2 score follows every change at once', () {
    test('choosing the right option on an unsure question adds it', () {
      final draft = _open(_sheet());
      expect(draft.grade.score, 8);
      expect(draft.grade.correctCount, 16);
      final fixed = draft.choose(6, 0);
      expect(fixed.answers[6], _a);
      expect(fixed.grade.score, 8.5);
      expect(fixed.grade.correctCount, 17);
      expect(fixed.isDirty, isTrue);
    });

    test('tapping the chosen option again leaves the question blank', () {
      final draft = _open(_sheet()).choose(0, 0);
      expect(draft.answers[0], _blank);
      expect(draft.grade.outcomes[0], AnswerOutcome.blank);
      expect(draft.grade.score, 7.5);
    });

    test('several marks become one choice', () {
      final draft = _open(_sheet()).choose(14, 0);
      expect(draft.answers[14], _a);
      expect(draft.grade.correctCount, 17);
    });

    test('questions to review are the unsure ones, in order', () {
      expect(_open(_sheet()).reviewQuestions, [6]);
    });
  });

  group('US-27-AC1 fixes go to their own field; machine result kept', () {
    test('saving changed answers keeps the machine answers apart', () {
      final save = _open(_sheet()).choose(6, 0).choose(11, 0).save();
      expect(save.manualAnswers, isNotNull);
      expect(save.manualAnswers![6], _a);
      expect(save.manualAnswers![11], _a);
      expect(save.score, 9);
      expect(save.correctCount, 18);
      expect(save.status, SubmissionStatus.edited);
      expect(save.studentCode, '012345');
    });

    test('a new student code alone marks the sheet edited', () {
      final save = _open(_sheet(machine: _sure))
          .withStudentCode('012346')
          .save();
      expect(save.manualAnswers, isNull);
      expect(save.studentCode, '012346');
      expect(save.status, SubmissionStatus.edited);
    });

    test('an emptied student code is saved as none', () {
      final save = _open(_sheet()).withStudentCode('').save();
      expect(save.studentCode, isNull);
    });

    test('an edited sheet opens with the teacher answers', () {
      final manual = [..._machine]..[6] = _a;
      final draft = _open(
        _sheet(manual: manual, status: SubmissionStatus.edited, score: 8.5),
      );
      expect(draft.answers[6], _a);
      expect(draft.isDirty, isFalse);
      expect(draft.differsFromMachine, isTrue);
    });

    test('restore goes back to the machine answers, code and status', () {
      final manual = [..._machine]..[6] = _a;
      final draft = _open(
        _sheet(
          manual: manual,
          studentCode: '099999',
          status: SubmissionStatus.edited,
          score: 8.5,
        ),
      ).restoreMachine();
      expect(draft.answers, _machine);
      expect(draft.studentCode, '012345');
      expect(draft.differsFromMachine, isFalse);
      expect(draft.isDirty, isTrue);
      final save = draft.save();
      expect(save.manualAnswers, isNull);
      expect(save.studentCode, '012345');
      expect(save.status, SubmissionStatus.needsReview);
      expect(save.score, 8);
    });

    test('changing back to the machine answers stores no fix', () {
      final save = _open(_sheet()).choose(0, 1).choose(0, 0).save();
      expect(save.manualAnswers, isNull);
    });

    test('nothing changed: not dirty', () {
      expect(_open(_sheet()).isDirty, isFalse);
    });

    test('confirm marks a sheet to review as auto, score unchanged', () {
      final draft = _open(_sheet(machine: _sure, score: 8.5));
      expect(draft.canConfirm, isTrue);
      final save = draft.confirm();
      expect(save.status, SubmissionStatus.auto);
      expect(save.manualAnswers, isNull);
      expect(save.score, 8.5);
      expect(
        _open(_sheet(machine: _sure, status: SubmissionStatus.auto)).canConfirm,
        isFalse,
      );
      expect(_open(_sheet(machine: _sure)).choose(6, 1).canConfirm, isFalse);
    });

    test('a sheet without machine answers is all blank, never right', () {
      final draft = ReviewDraft.open(
        submission: Submission(
          id: 's',
          variantId: 'v',
          rawMarks: const [],
          status: SubmissionStatus.needsReview,
          scannedAt: DateTime(2026),
        ),
        answerKey: const [0, 1],
        maxScore: 10,
        rounding: ScoreRounding.none,
      );
      expect(draft.answers, [_blank, _blank]);
      expect(draft.grade.score, 0);
    });
  });

  group('US-27 rule 2: an unsure question never loses its flag', () {
    test('unresolved questions are the unsure ones still on screen', () {
      final draft = _open(_sheet());
      expect(draft.unresolvedQuestions, [6]);
      expect(draft.choose(6, 1).unresolvedQuestions, isEmpty);
    });

    test('fixing another question keeps the sheet to review', () {
      final save = _open(_sheet()).choose(11, 0).save();
      expect(save.manualAnswers![6], _review);
      expect(save.status, SubmissionStatus.needsReview);
    });

    test('a new student code alone keeps the sheet to review', () {
      final save = _open(_sheet()).withStudentCode('012346').save();
      expect(save.status, SubmissionStatus.needsReview);
    });

    test('confirm is refused while a question is unsure', () {
      final draft = _open(_sheet());
      expect(draft.canConfirm, isFalse);
      expect(draft.confirm, throwsStateError);
    });

    test('once every unsure question is chosen the fix is saved as edited', () {
      final save = _open(_sheet()).choose(6, 1).save();
      expect(save.status, SubmissionStatus.edited);
    });
  });

  group('student code check', () {
    test('six digits or empty; taken by another sheet is refused', () {
      expect(studentCodeProblem('012346', const {'012345'}), isNull);
      expect(studentCodeProblem('', const {}), isNull);
      expect(studentCodeProblem('01234', const {}), StudentCodeProblem.format);
      expect(studentCodeProblem('01234a', const {}), StudentCodeProblem.format);
      expect(
        studentCodeProblem('012345', const {'012345'}),
        StudentCodeProblem.taken,
      );
    });
  });
}
