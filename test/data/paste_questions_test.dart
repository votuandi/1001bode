import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/paste_parser.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/question_draft.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_database.dart';

String _block(int from, int count) => [
  for (var i = from; i < from + count; i++)
    'Câu $i. Dòng một của câu $i\nDòng hai\nA. a$i\n*B. b$i\nC. c$i\nD. d$i',
].join('\n');

/// US-15: questions read from pasted text are added at the end of the set.
void main() {
  late AppDatabase db;
  late ExamSetRepository repo;

  setUp(() {
    db = openTestDatabase();
    repo = ExamSetRepository(db);
  });

  tearDown(() => db.close());

  Future<ExamSet> seed(int written, {int? planned}) async {
    final set = await repo.createExamSet(title: 'Đề', questionCount: planned);
    for (var i = 1; i <= written; i++) {
      await repo.addQuestion(
        set.id,
        content: 'Có sẵn $i',
        options: const [
          OptionDraft(content: '1', isCorrect: true),
          OptionDraft(content: '2'),
          OptionDraft(content: '3'),
          OptionDraft(content: '4'),
        ],
      );
    }
    return set;
  }

  test('pasted questions go after the existing ones, in order', () async {
    final set = await seed(2, planned: 10);
    final pasted = parsePastedQuestions(_block(1, 3));
    await repo.addQuestions(set.id, [for (final q in pasted) q.draft]);

    final stored = await repo.getQuestions(set.id);
    expect(
      [for (final q in stored) q.question.content],
      [
        'Có sẵn 1',
        'Có sẵn 2',
        'Dòng một của câu 1\nDòng hai',
        'Dòng một của câu 2\nDòng hai',
        'Dòng một của câu 3\nDòng hai',
      ],
    );
    expect([for (final q in stored) q.question.position], [0, 1, 2, 3, 4]);
    final third = stored[2];
    expect(
      [for (final o in third.options) o.content],
      ['a1', 'b1', 'c1', 'd1'],
    );
    expect(
      [for (final o in third.options) o.isCorrect],
      [false, true, false, false],
    );
    expect(stored.every(isQuestionComplete), isTrue);
  });

  test('more questions than room: nothing is added', () async {
    final set = await seed(10, planned: 20);
    final pasted = parsePastedQuestions(_block(1, 30));
    expect(
      () => repo.addQuestions(set.id, [for (final q in pasted) q.draft]),
      throwsStateError,
    );
    expect(await repo.getQuestions(set.id), hasLength(10));
  });

  test('growing the planned count makes room for every question', () async {
    final set = await seed(10, planned: 20);
    final pasted = parsePastedQuestions(_block(1, 30));
    await repo.addQuestions(set.id, [
      for (final q in pasted) q.draft,
    ], questionCount: 40);
    expect(await repo.getQuestions(set.id), hasLength(40));
    expect((await repo.getExamSet(set.id))!.questionCount, 40);
  });

  test('a grown count below what the set would hold is refused', () async {
    final set = await seed(10, planned: 20);
    final pasted = parsePastedQuestions(_block(1, 30));
    expect(
      () => repo.addQuestions(set.id, [
        for (final q in pasted) q.draft,
      ], questionCount: 39),
      throwsArgumentError,
    );
    expect((await repo.getExamSet(set.id))!.questionCount, 20);
  });

  test('a locked set takes no pasted questions (rule 5)', () async {
    final set = await seed(1, planned: 10);
    await repo.updateExamSet(set.copyWith(status: ExamSetStatus.locked));
    final pasted = parsePastedQuestions(_block(1, 2));
    expect(
      () => repo.addQuestions(set.id, [for (final q in pasted) q.draft]),
      throwsStateError,
    );
    expect(await repo.getQuestions(set.id), hasLength(1));
  });
}
