import 'dart:io';
import 'dart:typed_data';

import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/question_images.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_database.dart';

const _options = [
  OptionDraft(content: 'A', isCorrect: true),
  OptionDraft(content: 'B'),
  OptionDraft(content: 'C'),
  OptionDraft(content: 'D'),
];

/// US-13: the question list of a set (S05) stores order, removal and the
/// planned count in the database.
void main() {
  late Directory base;
  late AppDatabase db;
  late QuestionImageStore images;
  late ExamSetRepository repo;

  setUp(() async {
    base = await Directory.systemTemp.createTemp('bode_list_');
    db = openTestDatabase();
    images = QuestionImageStore(
      db,
      baseDirectory: () async => base,
      compress: (bytes) async => bytes,
    );
    repo = ExamSetRepository(db, images: images);
  });

  tearDown(() async {
    await db.close();
    await base.delete(recursive: true);
  });

  Future<ExamSet> seed(int written, {int? planned = 20}) async {
    final set = await repo.createExamSet(title: 'Đề', questionCount: planned);
    for (var i = 1; i <= written; i++) {
      await repo.addQuestion(set.id, content: 'Câu $i', options: _options);
    }
    return set;
  }

  Future<List<String>> contents(String setId) async => [
    for (final q in await repo.getQuestions(setId)) q.question.content,
  ];

  Future<List<int>> positions(String setId) async => [
    for (final q in await repo.getQuestions(setId)) q.question.position,
  ];

  Future<void> lock(ExamSet set) =>
      repo.updateExamSet(set.copyWith(status: ExamSetStatus.locked));

  for (final up in [true, false]) {
    for (final offset in [0, 1, 2]) {
      test(
        'US-40 undo member $offset after moving the group ${up ? "up" : "down"} preserves IDs in order',
        () async {
          final set = await seed(2, planned: 5);
          await repo.addQuestionGroup(
            set.id,
            passage: 'Đoạn dẫn',
            count: 3,
            shuffleWithinGroup: false,
          );
          final original = await repo.getQuestions(set.id);
          final ids = original.map((row) => row.question.id).toList();
          if (!up) await repo.moveQuestion(set.id, from: 2, to: 0);
          final deleted = (await repo.removeQuestion(ids[2 + offset]))!;
          await repo.moveQuestion(set.id, from: up ? 2 : 0, to: up ? 0 : 2);
          await repo.restoreQuestion(deleted);
          final restored = await repo.getQuestions(set.id);
          expect(
            restored.map((row) => row.question.id),
            up ? [...ids.skip(2), ...ids.take(2)] : ids,
          );
        },
      );
    }
  }

  test(
    'US-40 block move, edit, undo and duplicate keep the same passage',
    () async {
      final set = await seed(2, planned: 5);
      await repo.addQuestionGroup(
        set.id,
        passage: 'Đoạn một',
        count: 3,
        shuffleWithinGroup: false,
      );
      final original = await repo.getQuestions(set.id);
      final group = original.last.question.groupId!;
      final removed = (await repo.removeQuestion(original[3].question.id))!;
      await repo.moveQuestion(set.id, from: 2, to: 0);
      await repo.updateQuestionGroup(
        set.id,
        group,
        passage: 'Đoạn hai',
        shuffleWithinGroup: true,
      );
      await repo.restoreQuestion(removed);
      final restored = await repo.getQuestions(set.id);
      expect(
        restored.take(3).map((q) => q.question.id),
        original.skip(2).map((q) => q.question.id),
      );
      final copy = await repo.duplicateExamSet(set.id, title: 'Bản sao');
      for (final id in [set.id, copy.id]) {
        final rows = await repo.getQuestions(id);
        expect(rows.map((q) => q.question.passage), [
          'Đoạn hai',
          'Đoạn hai',
          'Đoạn hai',
          null,
          null,
        ]);
        expect(
          rows.take(3).every((q) => q.question.shuffleWithinGroup),
          isTrue,
        );
        expect(rows.skip(3).map((q) => q.question.content), ['Câu 1', 'Câu 2']);
      }
      await repo.updateExamSet(set.copyWith(status: ExamSetStatus.locked));
      await expectLater(
        repo.updateQuestionGroup(
          set.id,
          group,
          passage: 'Đổi',
          shuffleWithinGroup: false,
        ),
        throwsStateError,
      );
    },
  );
  group('US-13-AC1 the order after a drag is stored right away', () {
    test('moving question 5 down to place 8', () async {
      final set = await seed(10);

      await repo.moveQuestion(set.id, from: 4, to: 7);

      // A fresh repository reads only what is in the database.
      final again = ExamSetRepository(db);
      expect(
        [for (final q in await again.getQuestions(set.id)) q.question.content],
        [
          'Câu 1',
          'Câu 2',
          'Câu 3',
          'Câu 4',
          'Câu 6',
          'Câu 7',
          'Câu 8',
          'Câu 5',
          'Câu 9',
          'Câu 10',
        ],
      );
      expect(await positions(set.id), List.generate(10, (i) => i));
    });

    test('moving up, to the first place and onto itself', () async {
      final set = await seed(4);

      await repo.moveQuestion(set.id, from: 3, to: 0);
      expect(await contents(set.id), ['Câu 4', 'Câu 1', 'Câu 2', 'Câu 3']);
      await repo.moveQuestion(set.id, from: 2, to: 2);
      expect(await contents(set.id), ['Câu 4', 'Câu 1', 'Câu 2', 'Câu 3']);
      expect(await positions(set.id), [0, 1, 2, 3]);
    });

    test('a place outside the list is refused and changes nothing', () async {
      final set = await seed(3);

      expect(() => repo.moveQuestion(set.id, from: 0, to: 3), throwsRangeError);
      expect(
        () => repo.moveQuestion(set.id, from: -1, to: 0),
        throwsRangeError,
      );
      expect(await contents(set.id), ['Câu 1', 'Câu 2', 'Câu 3']);
    });
  });

  group('US-13-AC2 written questions never exceed the planned count', () {
    test('adding past "Số câu" is refused', () async {
      final set = await seed(3, planned: 3);

      expect(
        () => repo.addQuestion(set.id, content: 'Câu 4', options: _options),
        throwsStateError,
      );
      expect(await contents(set.id), ['Câu 1', 'Câu 2', 'Câu 3']);
    });

    test('a set without a planned count takes any number', () async {
      final set = await seed(3, planned: null);
      await repo.addQuestion(set.id, content: 'Câu 4', options: _options);
      expect((await repo.getQuestions(set.id)).length, 4);
    });

    test('undoing a delete is refused once the set is full again', () async {
      final set = await seed(3, planned: 3);
      final [first, ..._] = await repo.getQuestions(set.id);
      final deleted = (await repo.removeQuestion(first.question.id))!;
      await repo.addQuestion(set.id, content: 'Câu mới', options: _options);

      expect(() => repo.restoreQuestion(deleted), throwsStateError);
      expect(await contents(set.id), ['Câu 2', 'Câu 3', 'Câu mới']);
    });
  });

  group('US-13-AC3 a locked set keeps its questions', () {
    test('no move, delete, undo or add', () async {
      final set = await seed(3, planned: 5);
      final [first, ..._] = await repo.getQuestions(set.id);
      final deleted = (await repo.removeQuestion(first.question.id))!;
      await repo.restoreQuestion(deleted);
      await lock(set);

      expect(() => repo.moveQuestion(set.id, from: 0, to: 2), throwsStateError);
      expect(() => repo.removeQuestion(first.question.id), throwsStateError);
      expect(() => repo.deleteQuestion(first.question.id), throwsStateError);
      expect(() => repo.restoreQuestion(deleted), throwsStateError);
      expect(
        () => repo.addQuestion(set.id, content: 'Câu 4', options: _options),
        throwsStateError,
      );
      expect(await contents(set.id), ['Câu 1', 'Câu 2', 'Câu 3']);
    });
    test(
      'no edit of a question, its answers or its pictures (rule 5)',
      () async {
        final set = await seed(0, planned: 2);
        final picture = await images.importImage(Uint8List.fromList([1, 2]));
        final question = await repo.addQuestion(
          set.id,
          content: 'Câu 1',
          imagePath: picture,
          options: _options,
        );
        await lock(set);

        // The editor still open while the set gets shuffled, or a direct call.
        await expectLater(
          repo.updateQuestion(question.copyWith(content: 'Đã sửa'), const [
            OptionDraft(content: 'A'),
            OptionDraft(content: 'B', isCorrect: true),
            OptionDraft(content: 'C'),
            OptionDraft(content: 'D'),
          ]),
          throwsStateError,
        );
        final [stored] = await repo.getQuestions(set.id);
        expect(stored.question.content, 'Câu 1');
        expect(stored.question.imagePath, picture);
        expect(
          [for (final o in stored.options) o.isCorrect],
          [true, false, false, false],
        );
        expect(await (await images.resolve(picture)).exists(), isTrue);
      },
    );

    test('the lock is read from the stored question, not the caller', () async {
      final locked = await seed(1, planned: 2);
      final draft = await seed(0, planned: 2);
      final [q] = await repo.getQuestions(locked.id);
      await lock(locked);
      final disguised = Question(
        id: q.question.id,
        examSetId: draft.id,
        position: 0,
        type: q.question.type,
        content: 'Đã sửa',
        lockOptionOrder: true,
      );

      await expectLater(
        repo.updateQuestion(disguised, _options),
        throwsStateError,
      );
      final [stored] = await repo.getQuestions(locked.id);
      expect(stored.question.content, 'Câu 1');
      expect(stored.question.lockOptionOrder, isFalse);
    });
  });

  group('delete with undo (journey 3)', () {
    test('removing closes the gap; undo puts the question back in its '
        'place with the same id and answers', () async {
      final set = await seed(4);
      final before = await repo.getQuestions(set.id);

      final deleted = (await repo.removeQuestion(before[1].question.id))!;
      expect(await contents(set.id), ['Câu 1', 'Câu 3', 'Câu 4']);
      expect(await positions(set.id), [0, 1, 2]);

      await repo.restoreQuestion(deleted);
      final after = await repo.getQuestions(set.id);
      expect(
        [for (final q in after) q.question.id],
        [for (final q in before) q.question.id],
      );
      expect(await positions(set.id), [0, 1, 2, 3]);
      expect(
        [for (final o in after[1].options) (o.content, o.isCorrect)],
        [('A', true), ('B', false), ('C', false), ('D', false)],
      );
    });

    test('undo after the list got shorter puts it at the end', () async {
      final set = await seed(3);
      final [_, _, last] = await repo.getQuestions(set.id);
      final deleted = (await repo.removeQuestion(last.question.id))!;
      final [first, ..._] = await repo.getQuestions(set.id);
      await repo.removeQuestion(first.question.id);

      await repo.restoreQuestion(deleted);
      expect(await contents(set.id), ['Câu 2', 'Câu 3']);
      expect(await positions(set.id), [0, 1]);
    });

    test('pictures stay while undo is possible and go once it is not '
        '(US-12-AC3)', () async {
      final set = await seed(0);
      final picture = await images.importImage(Uint8List.fromList([1, 2]));
      final question = await repo.addQuestion(
        set.id,
        content: 'Câu có ảnh',
        imagePath: picture,
        options: _options,
      );
      Future<bool> exists() async => (await images.resolve(picture)).exists();

      final deleted = (await repo.removeQuestion(question.id))!;
      expect(await exists(), isTrue);
      await repo.restoreQuestion(deleted);
      expect(await exists(), isTrue);

      final again = (await repo.removeQuestion(question.id))!;
      await repo.discardDeletedQuestion(again);
      expect(await exists(), isFalse);
    });

    test('removing a question that is gone returns null', () async {
      final set = await seed(1);
      final [only] = await repo.getQuestions(set.id);
      await repo.removeQuestion(only.question.id);
      expect(await repo.removeQuestion(only.question.id), isNull);
    });
  });
}
