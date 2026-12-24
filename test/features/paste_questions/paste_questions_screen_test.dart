import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/router.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/question_draft.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/layout_checks.dart';
import '../../support/test_database.dart';

/// [count] questions numbered from [from] as copied from Word; question
/// [missingD] has no answer D, question [noCorrect] has no `*`.
String _block(int from, int count, {int? missingD, int? noCorrect}) {
  final text = StringBuffer();
  for (var i = from; i < from + count; i++) {
    text.write('Câu $i.\tNội dung câu $i\r\nDòng hai của câu $i\r\n');
    text.write('A.\ta$i\r\n');
    text.write(i == noCorrect ? 'B.\tb$i\r\n' : '*B.\tb$i\r\n');
    text.write('C.\tc$i\r\n');
    if (i != missingD) text.write('D.\td$i\r\n');
  }
  return text.toString();
}

class _Harness {
  _Harness() : db = openTestDatabase() {
    repo = ExamSetRepository(db);
  }

  final AppDatabase db;
  late final ExamSetRepository repo;

  Future<ExamSet> seed(
    WidgetTester tester, {
    int? planned = 30,
    int written = 0,
    bool locked = false,
  }) async => (await tester.runAsync(() async {
    final set = await repo.createExamSet(
      title: 'Kiểm tra 15 phút',
      questionCount: planned,
    );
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
    if (locked) {
      await repo.updateExamSet(set.copyWith(status: ExamSetStatus.locked));
    }
    return set;
  }))!;

  /// Opens the question list of [examSetId], then "⋮ → Dán nhiều câu".
  Future<void> openPaste(WidgetTester tester, String examSetId) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const BodeApp(),
      ),
    );
    await settle(tester);
    ProviderScope.containerOf(tester.element(find.byType(BodeApp)))
        .read(appRouterProvider)
        .push(AppRoutes.examSetQuestions(examSetId));
    await settle(tester);
    await tester.tap(find.byTooltip('Thêm thao tác'));
    await settle(tester);
    await tester.tap(find.text('Dán nhiều câu'));
    await settle(tester);
  }

  Future<List<QuestionWithOptions>> questions(
    WidgetTester tester,
    String examSetId,
  ) => runDb(tester, () => repo.getQuestions(examSetId));
}

Future<void> _paste(WidgetTester tester, String text) async {
  await tester.dragUntilVisible(
    find.byKey(const Key('pasteText')),
    find.byKey(const PageStorageKey('pasteText')),
    const Offset(0, -200),
  );
  await tester.enterText(find.byKey(const Key('pasteText')), text);
  await settle(tester);
}

Future<void> _tapKey(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.tap(find.byKey(Key(key)));
  await settle(tester);
}

void main() {
  testWidgets('US-58 a "3 phần" set takes pasted questions up to the count '
      'of Phần I, and that count is not raised', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await runDb(
      tester,
      () => h.repo.createExamSet(
        title: 'Đề 3 phần',
        kind: ExamSetKind.threeParts,
        partPoints: const PartPoints(part1: 0.25, part2: 1, part3: 0.5),
        partCounts: const SheetPartCounts(multipleChoice: 2, trueFalse: 4),
      ),
    );
    await h.openPaste(tester, set.id);
    await _paste(tester, _block(1, 3));
    await _tapKey(tester, 'pasteAnalyze');
    await _tapKey(tester, 'pasteAdd');
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.byKey(const Key('pasteGrow')), findsNothing);
    await _tapKey(tester, 'pasteAddFirst');
    expect(await h.questions(tester, set.id), hasLength(2));
    final stored = await runDb(tester, () => h.repo.getExamSet(set.id));
    expect(stored!.partCounts, set.partCounts);
    expect(stored.maxScore, set.maxScore);
  });

  testWidgets('journey 1–4: paste 20 questions, fix question 7, add them', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester, written: 2);
    await h.openPaste(tester, set.id);

    // S06: syntax hint and the full example.
    expect(find.text('Cách viết để app tự nhận câu'), findsOneWidget);
    await _tapKey(tester, 'pasteFullExample');
    expect(find.text('Ví dụ đầy đủ'), findsOneWidget);
    Navigator.of(tester.element(find.text('Ví dụ đầy đủ'))).pop();
    await settle(tester);
    expect(find.text('Ví dụ đầy đủ'), findsNothing);

    await _paste(tester, _block(1, 20, missingD: 7));
    expect(find.text('Nội dung đã dán · 20 câu'), findsOneWidget);
    await _tapKey(tester, 'pasteAnalyze');

    // S07: counts, question 7 first with its problem, add only the valid.
    expect(find.text('Tìm thấy 20 câu'), findsOneWidget);
    expect(find.text('19 hợp lệ'), findsOneWidget);
    expect(find.text('1 lỗi'), findsOneWidget);
    expect(find.text('Thiếu đáp án D'), findsOneWidget);
    expect(find.text('Thêm 19 câu hợp lệ'), findsOneWidget);
    final cards = find.byType(Card);
    expect(
      find.descendant(of: cards.first, matching: find.text('Câu 7')),
      findsOneWidget,
    );

    await tester.enterText(find.byKey(const Key('pasteOption6_3')), 'd7');
    await settle(tester);
    expect(find.text('Thiếu đáp án D'), findsNothing);
    expect(find.text('20 hợp lệ'), findsOneWidget);
    expect(find.text('1 lỗi'), findsNothing);
    expect(find.text('Thêm 20 câu'), findsOneWidget);

    await _tapKey(tester, 'pasteAdd');
    expect(find.text('Đã thêm 20 câu'), findsOneWidget);
    expect(find.text('Dán nhiều câu'), findsNothing);

    final stored = await h.questions(tester, set.id);
    expect(stored, hasLength(22));
    expect(stored[2].question.content, 'Nội dung câu 1\nDòng hai của câu 1');
    expect(stored[8].question.content, 'Nội dung câu 7\nDòng hai của câu 7');
    expect(
      [for (final o in stored[8].options) o.content],
      ['a7', 'b7', 'c7', 'd7'],
    );
    expect(stored.every(isQuestionComplete), isTrue);
  });

  testWidgets('US-15-AC3 a question without a correct answer is an error '
      'until the teacher picks one', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.openPaste(tester, set.id);

    await _paste(tester, _block(1, 3, noCorrect: 2));
    await _tapKey(tester, 'pasteAnalyze');
    expect(find.text('Chưa có đáp án đúng'), findsOneWidget);
    expect(find.text('Thêm 2 câu hợp lệ'), findsOneWidget);

    await _tapKey(tester, 'pasteCorrect1_2');
    expect(find.text('Chưa có đáp án đúng'), findsNothing);
    await _tapKey(tester, 'pasteAdd');

    final stored = await h.questions(tester, set.id);
    expect(
      [for (final o in stored[1].options) o.isCorrect],
      [false, false, true, false],
    );
  });

  testWidgets('questions with problems left unfixed are not added', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.openPaste(tester, set.id);

    await _paste(tester, _block(1, 3, noCorrect: 2));
    await _tapKey(tester, 'pasteAnalyze');
    await _tapKey(tester, 'pasteAdd');

    expect(find.text('Đã thêm 2 câu'), findsOneWidget);
    final stored = await h.questions(tester, set.id);
    expect(
      [for (final q in stored) q.question.content.split('\n').first],
      ['Nội dung câu 1', 'Nội dung câu 3'],
    );
  });

  testWidgets('journey 5: 30 questions, room for 10 — add the first 10', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester, planned: 20, written: 10);
    await h.openPaste(tester, set.id);

    await _paste(tester, _block(1, 30));
    await _tapKey(tester, 'pasteAnalyze');
    await _tapKey(tester, 'pasteAdd');
    expect(
      find.text(
        'Bộ đề còn 10 chỗ. Chỉ thêm 10 câu đầu, hay tăng số câu của bộ đề '
        'lên 40?',
      ),
      findsOneWidget,
    );
    await _tapKey(tester, 'pasteAddFirst');

    expect(find.text('Đã thêm 10 câu'), findsOneWidget);
    final stored = await h.questions(tester, set.id);
    expect(stored, hasLength(20));
    expect(stored.last.question.content, startsWith('Nội dung câu 10\n'));
  });

  testWidgets('journey 5: 30 questions, room for 10 — grow the set to 40', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester, planned: 20, written: 10);
    await h.openPaste(tester, set.id);

    await _paste(tester, _block(1, 30));
    await _tapKey(tester, 'pasteAnalyze');
    await _tapKey(tester, 'pasteAdd');
    await _tapKey(tester, 'pasteGrow');

    expect(find.text('Đã thêm 30 câu'), findsOneWidget);
    expect(await h.questions(tester, set.id), hasLength(40));
    final grown = await runDb(tester, () => h.repo.getExamSet(set.id));
    expect(grown!.questionCount, 40);
  });

  testWidgets('cancelling the room question adds nothing', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester, planned: 2, written: 2);
    await h.openPaste(tester, set.id);

    await _paste(tester, _block(1, 3));
    await _tapKey(tester, 'pasteAnalyze');
    await _tapKey(tester, 'pasteAdd');
    expect(
      find.text('Bộ đề đã đủ 2 câu. Tăng số câu của bộ đề lên 5 để thêm?'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('pasteAddFirst')), findsNothing);
    await tester.tap(find.text('Huỷ').last);
    await settle(tester);

    expect(find.text('Tìm thấy 3 câu'), findsOneWidget);
    expect(await h.questions(tester, set.id), hasLength(2));
  });

  testWidgets('text without questions says how to write them', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.openPaste(tester, set.id);

    await _paste(tester, 'Chỉ là một đoạn ghi chú.');
    await _tapKey(tester, 'pasteAnalyze');
    expect(
      find.text(
        'Không tìm thấy câu nào. Mỗi câu bắt đầu bằng “Câu 1.” và có các '
        'dòng “A.” đến “D.”.',
      ),
      findsOneWidget,
    );
    expect(find.text('Xem trước'), findsNothing);
  });

  testWidgets('back from the preview returns to the pasted text; leaving '
      'with text asks first', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.openPaste(tester, set.id);

    await _paste(tester, _block(1, 2));
    await _tapKey(tester, 'pasteAnalyze');
    expect(find.byType(BackButton), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(find.text('Nội dung đã dán · 2 câu'), findsOneWidget);

    // Android back.
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('Bỏ nội dung đã dán?'), findsOneWidget);
    await tester.tap(find.text('Bỏ'));
    await settle(tester);
    expect(find.text('Dán nhiều câu'), findsNothing);
    expect(await h.questions(tester, set.id), isEmpty);
  });

  testWidgets('a locked set offers no "Dán nhiều câu"', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester, written: 2, locked: true);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(h.db)],
        child: const BodeApp(),
      ),
    );
    await settle(tester);
    ProviderScope.containerOf(tester.element(find.byType(BodeApp)))
        .read(appRouterProvider)
        .push(AppRoutes.examSetQuestions(set.id));
    await settle(tester);
    await tester.tap(find.byTooltip('Thêm thao tác'));
    await settle(tester);
    expect(find.text('Dán nhiều câu'), findsNothing);
  });

  testWidgets('narrow screen at 200% text: nothing is cut', (tester) async {
    await loadAppFonts();
    setPhone(tester, logicalSize: const Size(320, 640), textScale: 2);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    // Straight to S06: only this screen's text is checked, not S05 below.
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(h.db)],
        child: const BodeApp(),
      ),
    );
    await settle(tester);
    ProviderScope.containerOf(tester.element(find.byType(BodeApp)))
        .read(appRouterProvider)
        .push(AppRoutes.pasteQuestions(set.id));
    await settle(tester);
    expect(find.text('Cách viết để app tự nhận câu'), findsOneWidget);
    expectNoClippedText(tester);

    await _paste(tester, _block(1, 3, missingD: 1, noCorrect: 2));
    await _tapKey(tester, 'pasteAnalyze');
    expect(tester.takeException(), isNull);
    expectNoClippedText(tester);
  });
}
