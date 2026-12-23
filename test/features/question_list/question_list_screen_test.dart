import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/router.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/question_bank_repository.dart';
import 'package:bode1001/data/repositories/tag_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/layout_checks.dart';
import '../../support/test_database.dart';

List<OptionDraft> _options({int correct = 1, bool missingD = false}) => [
  for (final (i, text) in ['x ≥ 1', 'x > 1', 'x ≤ 1', 'x < 1'].indexed)
    OptionDraft(
      content: missingD && i == 3 ? '' : text,
      isCorrect: i == correct,
    ),
];

class _Harness {
  _Harness() : db = openTestDatabase() {
    repo = ExamSetRepository(db);
  }

  final AppDatabase db;
  late final ExamSetRepository repo;
  late GoRouter router;

  /// A set planned for [planned] questions with [written] written; question
  /// [incomplete] (1-based) lacks answer D.
  Future<ExamSet> seed(
    WidgetTester tester, {
    int planned = 5,
    int written = 4,
    int? incomplete,
    bool locked = false,
  }) async => (await tester.runAsync(() async {
    final set = await repo.createExamSet(
      title: 'Kiểm tra 15 phút – Chương 1',
      subject: 'Toán',
      grade: 10,
      questionCount: planned,
    );
    for (var i = 1; i <= written; i++) {
      await repo.addQuestion(
        set.id,
        content: 'Nội dung câu $i',
        options: _options(missingD: i == incomplete),
        lockOptionOrder: i == 1,
      );
    }
    if (!locked) return set;
    final stored = (await repo.getExamSet(set.id))!;
    await repo.updateExamSet(stored.copyWith(status: ExamSetStatus.locked));
    return stored;
  }))!;

  Future<void> open(WidgetTester tester, String examSetId) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const BodeApp(),
      ),
    );
    await settle(tester);
    router = ProviderScope.containerOf(tester.element(find.byType(BodeApp)))
        .read(appRouterProvider);
    router.push(AppRoutes.examSetQuestions(examSetId));
    await settle(tester);
  }

  Future<List<String>> contents(WidgetTester tester, String examSetId) => runDb(
    tester,
    () async => [
      for (final q in await repo.getQuestions(examSetId)) q.question.content,
    ],
  );
}

Finder _handle(int number) => find.byKey(Key('questionDragHandle$number'));

Finder _row(int number) => find.text('Nội dung câu $number');

Future<void> _tapKey(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(Key(key)));
  await settle(tester);
}

void main() {
  testWidgets('US-40 creates a passage block with four editable questions', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester, written: 1);
    await h.open(tester, set.id);
    await _tapKey(tester, 'questionListAdd');
    await tester.tap(find.text('Thêm nhóm câu'));
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, 'Đoạn văn chung');
    await settle(tester);
    await tester.tap(find.text('Trộn câu trong nhóm'));
    await settle(tester);
    await tester.tap(find.text('Tạo nhóm'));
    await settle(tester);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Đoạn văn chung'), findsOneWidget);
    final rows = await runDb(tester, () => h.repo.getQuestions(set.id));
    expect(rows.length, 5);
    expect(rows.skip(1).map((q) => q.question.groupId).toSet(), hasLength(1));
    expect(rows.skip(1).every((q) => q.question.shuffleWithinGroup), isTrue);
    expect(_handle(2), findsOneWidget);
    expect(_handle(3), findsNothing);
  });

  testWidgets(
    'US-51 selects, skips matching content, views only saved copies',
    (tester) async {
      setPhone(tester);
      final h = _Harness();
      addTearDown(h.db.close);
      final set = await h.seed(tester, written: 2);
      await tester.runAsync(() async {
        await QuestionBankRepository(h.db)
            .addBankQuestion(content: 'NỘI DUNG CÂU 1', options: _options());
        final tags = TagRepository(h.db);
        final grade = (await tags.watchTagGroups().first)
            .expand((g) => g.tags)
            .firstWhere((t) => t.name == 'Lớp 10');
        await tags.setExamSetTags(set.id, {grade.id});
      });
      await h.open(tester, set.id);
      await tester.longPress(_row(1));
      await settle(tester);
      expect(find.text('Đã chọn 1 câu'), findsOneWidget);
      for (final label in ['Chọn tất cả', 'Lưu vào kho']) {
        await tester.tap(find.text(label));
        await settle(tester);
      }
      expect(find.text('Lớp 10'), findsOneWidget);
      expect(find.textContaining('1 câu đã có trong kho'), findsOneWidget);
      await tester.tap(find.text('Lưu 1 câu'));
      await settle(tester);
      await tester.tap(find.text('Xem'));
      await settle(tester);
      expect(_row(2), findsOneWidget);
      expect(find.text('NỘI DUNG CÂU 1'), findsNothing);
    },
  );

  testWidgets('US-51-AC2/3 locked set menu can explicitly save duplicates', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester, written: 1, locked: true);
    final bank = QuestionBankRepository(h.db);
    final old = await runDb(
      tester,
      () =>
          bank.addBankQuestion(content: 'Nội dung câu 1', options: _options()),
    );
    await h.open(tester, set.id);
    await tester.tap(find.byTooltip('Thêm thao tác'));
    await settle(tester);
    await tester.tap(find.text('Lưu cả bộ đề vào kho'));
    await settle(tester);
    expect(find.text('Lưu 0 câu'), findsOneWidget);
    await tester.tap(find.text('Vẫn lưu thành câu mới'));
    await settle(tester);
    await tester.tap(find.text('Lưu 1 câu'));
    await settle(tester);
    expect(find.text('Đã lưu 1 câu vào kho'), findsOneWidget);
    final copies = await runDb(tester, () => bank.filterByTags({}));
    final row = (await runDb(tester, () => h.repo.getQuestions(set.id))).single;
    expect(copies, hasLength(2));
    expect(
      row.question.sourceBankId,
      copies.singleWhere((q) => q.id != old.id).id,
    );
  });

  testWidgets('journey 1: header, rows with the correct answer and a warning '
      'on the incomplete question', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester, incomplete: 3);
    await h.open(tester, set.id);

    expect(find.text('Kiểm tra 15 phút – Chương 1'), findsOneWidget);
    expect(find.text('Toán · Lớp 10 · 5 câu · 10 điểm'), findsOneWidget);
    expect(find.text('Câu hỏi 4/5'), findsOneWidget);
    expect(find.text('4 câu đã soạn'), findsOneWidget);
    expect(
      find.text('Còn 1 câu chưa soạn và 1 câu chưa hoàn chỉnh.'),
      findsOneWidget,
    );
    expect(find.text('Câu 3'), findsOneWidget);
    expect(find.text('Đáp án B'), findsNWidgets(3));
    expect(find.text('Thiếu đáp án D'), findsOneWidget);
    expect(find.text('Khoá thứ tự đáp án'), findsOneWidget);
    for (var i = 1; i <= 4; i++) {
      expect(_row(i), findsOneWidget);
    }
  });

  testWidgets('US-13-AC1 the order after a drag is stored right away', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.open(tester, set.id);

    // Drag question 1 by its handle onto the place of question 3.
    final distance =
        tester.getCenter(_row(3)).dy - tester.getCenter(_row(1)).dy;
    final gesture = await tester.startGesture(tester.getCenter(_handle(1)));
    await tester.pump(const Duration(milliseconds: 100));
    for (var i = 0; i < 10; i++) {
      await gesture.moveBy(Offset(0, distance / 10));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await gesture.up();
    await settle(tester);

    expect(await h.contents(tester, set.id), [
      'Nội dung câu 2',
      'Nội dung câu 3',
      'Nội dung câu 1',
      'Nội dung câu 4',
    ]);
    // Numbers follow the new order.
    expect(
      tester.getTopLeft(_row(1)).dy,
      greaterThan(tester.getTopLeft(_row(3)).dy),
    );
    expect(_handle(3), findsOneWidget);
  });

  testWidgets('journey 3: swiping left deletes; "Hoàn tác" puts it back', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.open(tester, set.id);

    await tester.fling(_row(2), const Offset(-500, 0), 1000);
    await settle(tester);

    expect(_row(2), findsNothing);
    expect(find.text('Đã xoá câu 2'), findsOneWidget);
    expect(find.text('Câu hỏi 3/5'), findsOneWidget);
    expect(await h.contents(tester, set.id), [
      'Nội dung câu 1',
      'Nội dung câu 3',
      'Nội dung câu 4',
    ]);

    await tester.tap(find.text('Hoàn tác'));
    await settle(tester);
    expect(_row(2), findsOneWidget);
    expect(await h.contents(tester, set.id), [
      for (var i = 1; i <= 4; i++) 'Nội dung câu $i',
    ]);
  });

  testWidgets('US-50 empty bank, narrow screen and larger text', (
    tester,
  ) async {
    await loadAppFonts();
    setPhone(tester, logicalSize: const Size(320, 640), textScale: 2);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.open(tester, set.id);
    h.router.push(AppRoutes.pickQuestions(set.id));
    await settle(tester);
    expect(find.text('Kho câu hỏi đang trống'), findsOneWidget);
    await runDb(
      tester,
      () =>
          QuestionBankRepository(h.db)
              .addBankQuestion(content: 'Câu mới', options: _options()),
    );
    await settle(tester);
    expect(find.text('Còn 1 chỗ trống'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final error in [true, false]) {
    testWidgets('US-50 bank loading or error (error = $error)', (tester) async {
      setPhone(tester);
      final h = _Harness();
      addTearDown(h.db.close);
      final set = await h.seed(tester);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(h.db),
            bankQuestionSummariesProvider.overrideWith(
              (ref) => error
                  ? Stream.error(StateError('load'))
                  : const Stream.empty(),
            ),
          ],
          child: const BodeApp(),
        ),
      );
      await settle(tester);
      ProviderScope.containerOf(tester.element(find.byType(BodeApp)))
          .read(appRouterProvider)
          .push(AppRoutes.pickQuestions(set.id));
      await settle(tester);
      expect(
        error ? find.text('Thử lại') : find.byType(CircularProgressIndicator),
        findsOneWidget,
      );
    });
  }

  testWidgets('US-50 tags, search, skip duplicates and fill remaining seats', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester, written: 1, planned: 3);
    await runDb(tester, () async {
      final tags = TagRepository(h.db);
      final id = (await tags.watchTagGroups().first).first.tags.first.id;
      await tags.setExamSetTags(set.id, {id});
      final bank = QuestionBankRepository(h.db);
      for (final content in ['Nội dung câu 1', 'Toán một', 'Toán hai', 'Lý']) {
        await bank.addBankQuestion(
          content: content,
          options: _options(),
          tagIds: {id},
        );
      }
      await bank.addBankQuestion(content: 'Không tag', options: _options());
    });
    await h.open(tester, set.id);
    await _tapKey(tester, 'questionListAdd');
    await tester.tap(find.text('Chọn từ kho câu hỏi'));
    await settle(tester);
    expect(find.text('4 câu phù hợp'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('bankPickSearch')), 'noi dung');
    await settle(tester);
    expect(find.text('Đã có trong đề này'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('bankPickSearch')), 'toan');
    await settle(tester);
    await tester.ensureVisible(find.text('Toán một'));
    await tester.tap(find.text('Toán một'));
    await settle(tester);
    expect(find.text('Còn 1 chỗ trống'), findsOneWidget);
    await tester.tap(find.text('Chọn ngẫu nhiên'));
    await settle(tester);
    await tester.tap(find.text('Thêm 2 câu vào đề'));
    await settle(tester);
    expect(await h.contents(tester, set.id), [
      'Nội dung câu 1',
      'Toán một',
      'Toán hai',
    ]);
    expect(find.text('Đã thêm 2 câu từ kho'), findsOneWidget);
  });

  testWidgets('journey 4: "Thêm câu" opens the editor on the next question', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.open(tester, set.id);

    await _tapKey(tester, 'questionListAdd');
    await tester.tap(find.text('Soạn từng câu'));
    await settle(tester);
    expect(find.text('Câu 5/5'), findsOneWidget);
  });

  testWidgets('US-13-AC2 a full set cannot get another question', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester, planned: 3, written: 3);
    await h.open(tester, set.id);

    final add = tester.widget<OutlinedButton>(
      find.descendant(
        of: find.byKey(const Key('questionListAdd')),
        matching: find.byType(OutlinedButton),
      ),
    );
    expect(add.onPressed, isNull);
    await _tapKey(tester, 'questionListAdd');
    expect(
      find.text(
        'Đã đủ 3 câu. Muốn thêm câu, hãy tăng Số câu trong Sửa thông tin.',
      ),
      findsOneWidget,
    );
    expect(find.text('Câu 4/4'), findsNothing);
    // The snackbar sits above the action bar, never over its buttons.
    expect(
      tester.getRect(find.byType(SnackBar)).bottom,
      lessThanOrEqualTo(
        tester.getRect(find.byKey(const Key('questionListAdd'))).top,
      ),
    );
    expect(await h.contents(tester, set.id), hasLength(3));
  });

  testWidgets('journey 5–6: "Trộn đề" is off until every planned question is '
      'written and complete, and says what is left', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester, planned: 3, written: 3, incomplete: 2);
    await h.open(tester, set.id);

    FilledButton shuffle() => tester.widget<FilledButton>(
      find.descendant(
        of: find.byKey(const Key('questionListShuffle')),
        matching: find.byType(FilledButton),
      ),
    );
    expect(shuffle().onPressed, isNull);

    await _tapKey(tester, 'questionListShuffle');
    expect(
      find.text('Còn 1 câu chưa hoàn chỉnh.'),
      findsNWidgets(2), // the banner and the snackbar
    );
    await tester.tap(find.text('Đi tới câu 2'));
    await settle(tester);
    expect(find.text('Câu 2/3'), findsOneWidget);

    // Complete question 2 elsewhere; the list follows the database.
    h.router.pop();
    await settle(tester);
    await runDb(tester, () async {
      final [_, second, _] = await h.repo.getQuestions(set.id);
      await h.repo.updateQuestion(second.question, _options());
    });
    await settle(tester);
    expect(shuffle().onPressed, isNotNull);
    expect(find.text('Còn 1 câu chưa hoàn chỉnh.'), findsNothing);
  });

  testWidgets('US-13-AC3 a locked set hides drag, delete and add, shows '
      '"Đã khoá" and "Nhân bản để sửa"', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester, planned: 3, written: 3, locked: true);
    await h.open(tester, set.id);

    expect(find.text('Đã khoá'), findsOneWidget);
    expect(find.byIcon(Icons.drag_indicator), findsNothing);
    expect(find.byType(Dismissible), findsNothing);
    expect(find.byType(ReorderableListView), findsNothing);
    expect(find.byKey(const Key('questionListAdd')), findsNothing);
    expect(find.byKey(const Key('questionListShuffle')), findsNothing);

    // A swipe only changes tab; nothing is deleted.
    await tester.fling(_row(2), const Offset(-500, 0), 1000);
    await settle(tester);
    expect(find.text('Đã xoá câu 2'), findsNothing);
    expect(await h.contents(tester, set.id), hasLength(3));
    await tester.tap(find.text('Câu hỏi 3/3'));
    await settle(tester);

    await _tapKey(tester, 'questionListDuplicate');
    expect(find.text('Kiểm tra 15 phút – Chương 1 (bản sao)'), findsOneWidget);
    expect(find.text('Đã khoá'), findsNothing);
    expect(_handle(1), findsOneWidget);
    final copies = await runDb(tester, () => h.repo.watchExamSets().first);
    expect(copies, hasLength(2));
  });

  testWidgets('an empty set offers to write the first question', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester, written: 0);
    await h.open(tester, set.id);

    expect(find.text('Chưa có câu hỏi'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Thêm câu'));
    await settle(tester);
    await tester.tap(find.text('Soạn từng câu'));
    await settle(tester);
    expect(find.text('Câu 1/5'), findsOneWidget);
  });

  testWidgets('"Hoàn tất" in the editor comes back to this list', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester, planned: 1, written: 1);
    await h.open(tester, set.id);

    await tester.tap(_row(1));
    await settle(tester);
    await _tapKey(tester, 'questionFinish');
    expect(find.text('Câu hỏi 1/1'), findsOneWidget);
    h.router.pop();
    await settle(tester);
    expect(find.text('Câu hỏi 1/1'), findsNothing);
  });

  testWidgets('fits a 320 dp phone at text size 200%', (tester) async {
    await loadAppFonts();
    setPhone(tester, logicalSize: const Size(320, 640), textScale: 2);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester, incomplete: 2);
    await h.open(tester, set.id);

    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.text('Thiếu đáp án D'),
      100,
      scrollable: find
          .descendant(
            of: find.byType(ReorderableListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.text('Thiếu đáp án D'), findsOneWidget);
  });
}
