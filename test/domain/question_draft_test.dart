import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/question_bank.dart';
import 'package:bode1001/domain/question_draft.dart';
import 'package:flutter_test/flutter_test.dart';

QuestionWithOptions _stored({
  String content = 'Câu hỏi',
  List<String> options = const ['1', '2', '3', '4'],
  Set<int> correct = const {0},
}) {
  const id = 'q';
  return QuestionWithOptions(
    const Question(
      id: id,
      examSetId: 'e',
      position: 0,
      type: QuestionType.mcq4,
      content: '',
      lockOptionOrder: false,
    ).copyWith(content: content),
    [
      for (final (i, text) in options.indexed)
        AnswerOption(
          id: 'o$i',
          questionId: id,
          originalIndex: i,
          content: text,
          isCorrect: correct.contains(i),
        ),
    ],
  );
}

void main() {
  group('US-11-AC1: exactly one correct answer', () {
    test('choosing another answer clears the previous one', () {
      final draft = const QuestionDraft().withCorrect(2).withCorrect(1);
      expect(draft.correctIndex, 1);
      final saved = draft.toOptionDrafts();
      expect(saved.where((o) => o.isCorrect), hasLength(1));
      expect(saved[1].isCorrect, isTrue);
    });

    test('a stored question with two correct answers is not complete', () {
      expect(isQuestionComplete(_stored(correct: {0, 2})), isFalse);
    });

    test('always saves four options A–D', () {
      expect(const QuestionDraft().toOptionDrafts(), hasLength(4));
    });
  });

  group('US-11-AC3: complete = content + 4 answers + 1 correct', () {
    const full = QuestionDraft(
      content: 'Nội dung',
      options: ['a', 'b', 'c', 'd'],
      correctIndex: 3,
    );

    test('everything filled in is complete', () {
      expect(full.isComplete, isTrue);
      expect(full.missingOptions, isEmpty);
      expect(isQuestionComplete(_stored()), isTrue);
    });

    test('missing content', () {
      final draft = full.withContent('   \n ');
      expect(draft.isComplete, isFalse);
      expect(draft.missingContent, isTrue);
      expect(isQuestionComplete(_stored(content: ' ')), isFalse);
    });

    test('a blank answer', () {
      final draft = full.withOption(1, ' ');
      expect(draft.isComplete, isFalse);
      expect(draft.missingOptions, {1});
      expect(
        isQuestionComplete(_stored(options: ['1', '', '3', '4'])),
        isFalse,
      );
    });

    test('fewer than four stored answers', () {
      expect(isQuestionComplete(_stored(options: ['1', '2', '3'])), isFalse);
    });

    test('no correct answer', () {
      const draft = QuestionDraft(
        content: 'Nội dung',
        options: ['a', 'b', 'c', 'd'],
      );
      expect(draft.isComplete, isFalse);
      expect(draft.missingCorrect, isTrue);
      expect(isQuestionComplete(_stored(correct: {})), isFalse);
    });

    test('only content (journey step 5) is saved but incomplete', () {
      final draft = const QuestionDraft().withContent('Chỉ có nội dung');
      expect(draft.isBlank, isFalse);
      expect(draft.isComplete, isFalse);
      expect(draft.missingOptions, {0, 1, 2, 3});
    });
  });

  group('duplicate answers (journey step 7)', () {
    test('points to the first earlier identical answer', () {
      const draft = QuestionDraft(options: ['x + 1', ' x  +  1 ', 'y', 'y']);
      expect(draft.duplicateOf(0), isNull);
      expect(draft.duplicateOf(1), 0);
      expect(draft.duplicateOf(2), isNull);
      expect(draft.duplicateOf(3), 2);
    });

    test('blank answers are not duplicates', () {
      const draft = QuestionDraft(options: ['', '', 'a', 'b']);
      expect(draft.duplicateOf(1), isNull);
    });
  });

  group('US-11-AC4: line breaks', () {
    test('are kept in content and answers', () {
      final draft = const QuestionDraft()
          .withContent('Dòng 1\nDòng 2')
          .withOption(0, 'a\nb');
      expect(draft.content, 'Dòng 1\nDòng 2');
      expect(draft.toOptionDrafts().first.content, 'a\nb');
    });

    test('round trip through a stored question', () {
      final draft = QuestionDraft.fromQuestion(
        _stored(content: 'A\nB', options: ['1\n2', '3', '4', '5']),
      );
      expect(draft.content, 'A\nB');
      expect(draft.options.first, '1\n2');
      expect(draft.correctIndex, 0);
    });
  });

  group('illustrations (US-12)', () {
    test('a stored question brings its pictures into the draft and back', () {
      final stored = QuestionWithOptions(
        const Question(
          id: 'q',
          examSetId: 'e',
          position: 0,
          type: QuestionType.mcq4,
          content: 'Cho hình vẽ',
          imagePath: 'question_images/q.jpg',
          lockOptionOrder: false,
        ),
        [
          for (var i = 0; i < 4; i++)
            AnswerOption(
              id: 'o$i',
              questionId: 'q',
              originalIndex: i,
              content: '$i',
              imagePath: i == 1 ? 'question_images/b.jpg' : null,
              isCorrect: i == 0,
            ),
        ],
      );

      final draft = QuestionDraft.fromQuestion(stored);

      expect(draft.imagePath, 'question_images/q.jpg');
      expect(draft.optionImages, [null, 'question_images/b.jpg', null, null]);
      expect(draft.toOptionDrafts()[1].imagePath, 'question_images/b.jpg');
      expect(draft.imagePaths, {
        'question_images/q.jpg',
        'question_images/b.jpg',
      });
    });

    test('setting and removing a picture changes the draft', () {
      const draft = QuestionDraft();
      final withImage = draft.withImage('question_images/a.jpg');

      expect(withImage, isNot(draft));
      expect(withImage.isBlank, isFalse);
      expect(withImage.withImage(null), draft);
      expect(
        draft.withOptionImage(2, 'question_images/c.jpg').optionImages[2],
        'question_images/c.jpg',
      );
    });

    test('an answer that is only a picture is not missing', () {
      final draft =
          const QuestionDraft(content: 'Biểu đồ nào đúng?', correctIndex: 0)
              .withOptionImage(0, 'question_images/a.jpg')
              .withOptionImage(1, 'question_images/b.jpg')
              .withOptionImage(2, 'question_images/c.jpg')
              .withOptionImage(3, 'question_images/d.jpg');

      expect(draft.missingOptions, isEmpty);
      expect(draft.isComplete, isTrue);
      expect(draft.duplicateOf(1), isNull);
    });
  });

  test('a bank question opens as a draft with its answers and lock', () {
    final now = DateTime(2026, 12, 20);
    final draft = QuestionDraft.fromBank(
      BankQuestionWithOptions(
        BankQuestion(
          id: 'b',
          type: QuestionType.mcq4,
          content: 'Câu kho',
          imagePath: 'images/q.jpg',
          lockOptionOrder: true,
          contentHash: 'h',
          createdAt: now,
          updatedAt: now,
        ),
        [
          for (final (i, text) in ['D', 'B', 'A', 'C'].indexed)
            BankOption(
              id: 'o$i',
              bankQuestionId: 'b',
              originalIndex: 'ABCD'.indexOf(text),
              content: text,
              isCorrect: text == 'C',
            ),
        ],
        const {},
      ),
    );
    expect(draft.content, 'Câu kho');
    expect(draft.imagePath, 'images/q.jpg');
    expect(draft.options, ['A', 'B', 'C', 'D']);
    expect(draft.correctIndex, 2);
    expect(draft.lockOptionOrder, isTrue);
    expect(draft.keepPosition, isFalse);
    expect(draft.isComplete, isTrue);
  });
}
