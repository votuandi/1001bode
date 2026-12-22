import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/router.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/layout_checks.dart';
import '../../support/test_database.dart';

class _Harness {
  _Harness() : db = openTestDatabase() {
    repo = ExamSetRepository(db);
  }

  final AppDatabase db;
  late final ExamSetRepository repo;
  ProviderContainer? _container;

  Future<ExamSet> newSet({int? planned = 20}) => repo.createExamSet(
    title: 'Kiểm tra 15 phút – Chương 1',
    subject: 'Toán',
    questionCount: planned,
  );

  /// Pumps the app and opens the editor of [examSetId] at [index].
  Future<void> open(
    WidgetTester tester,
    String examSetId, {
    int index = 0,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const BodeApp(),
      ),
    );
    await settle(tester);
    _container = ProviderScope.containerOf(
      tester.element(find.byType(BodeApp)),
    );
    _container!
        .read(appRouterProvider)
        .push(AppRoutes.questionEditor(examSetId, index: index));
    await settle(tester);
  }

  /// Removes the app, as when it is killed.
  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
  }

  /// Stored questions, read outside the fake clock of the test.
  Future<List<QuestionWithOptions>> questions(
    WidgetTester tester,
    String examSetId,
  ) async => (await tester.runAsync(() => repo.getQuestions(examSetId)))!;
}

final _content = find.byKey(const Key('questionContent'));

Finder _option(int i) => find.byKey(Key('questionOptionText$i'));

Future<void> _type(WidgetTester tester, Finder field, String text) async {
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
  await tester.pump();
}

Future<void> _fill(
  WidgetTester tester, {
  required String content,
  List<String> options = const ['(−∞; 2)', '(2; +∞)', '[2; +∞)', '(−∞; −2)'],
}) async {
  await _type(tester, _content, content);
  for (final (i, text) in options.indexed) {
    await _type(tester, _option(i), text);
  }
}

Future<void> _tapKey(WidgetTester tester, String key) async {
  // A field just typed into scrolls itself into view (about 100 ms); the
  // list ignores taps until that ends.
  await tester.pump(const Duration(milliseconds: 200));
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.pump();
  await tester.tap(find.byKey(Key(key)));
  await settle(tester);
}

String _progressLabel(WidgetTester tester, int i) =>
    tester.getSemantics(find.byKey(Key('questionProgress$i'))).label;

void main() {
  setUpAll(loadAppFonts);

  testWidgets('US-39: quick insert, live preview and syntax error', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.newSet();
    await h.open(tester, set.id);
    await _type(tester, _content, 'Tính ');
    await _tapKey(tester, 'formulaRoot');
    final value = tester.widget<TextField>(_content).controller!.value;
    expect(value.text, r'Tính $\sqrt{}$');
    expect(value.selection.baseOffset, value.text.indexOf('}'));
    await _type(tester, _content, r'Tính $\frac{1}{2}+\sqrt{9}$');
    expect(find.byKey(const Key('formulaPreview')), findsOneWidget);
    await _type(tester, _option(0), r'$\frac{1}{$');
    expect(find.text('Công thức chưa đúng cú pháp'), findsOneWidget);
    await _type(tester, _option(0), r'$x^2$');
    expect(find.byKey(const Key('formulaPreview')), findsNWidgets(2));
    expect(find.text('Công thức chưa đúng cú pháp'), findsNothing);
    await h.close(tester);
  });

  testWidgets('journey 1–6: write, choose, move on, come back', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.newSet();
    await h.open(tester, set.id);

    expect(find.text('Câu 1/20'), findsOneWidget);
    expect(find.text('Kiểm tra 15 phút – Chương 1'), findsOneWidget);
    expect(find.text('Nhập đáp án A'), findsOneWidget);
    expect(find.text('Nhập đáp án D'), findsOneWidget);
    // AC2: no separate save button.
    expect(find.text('Lưu'), findsNothing);

    await _fill(tester, content: 'Tập nghiệm của 2x − 4 > 0 là:');
    // AC1: choosing C then B leaves only B correct.
    await _tapKey(tester, 'questionCorrect2');
    expect(find.text('Đáp án đúng'), findsOneWidget);
    await _tapKey(tester, 'questionCorrect1');
    expect(find.text('Đáp án đúng'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('questionOption1')),
        matching: find.text('Đáp án đúng'),
      ),
      findsOneWidget,
    );

    // AC2: saved on its own after typing stops.
    await tester.pump(const Duration(milliseconds: 600));
    await settle(tester);
    expect(find.text('Đã lưu'), findsOneWidget);
    var [first] = await h.questions(tester, set.id);
    expect(first.question.content, 'Tập nghiệm của 2x − 4 > 0 là:');
    expect(first.options.map((o) => o.isCorrect), [false, true, false, false]);

    await _tapKey(tester, 'questionNext');
    expect(find.text('Câu 2/20'), findsOneWidget);
    expect(_progressLabel(tester, 0), 'Câu 1, hoàn chỉnh');
    expect(_progressLabel(tester, 1), 'Câu 2, đang soạn');
    expect(_progressLabel(tester, 2), 'Câu 3, chưa soạn');

    // Journey 5: only the content, then "Câu tiếp".
    await _type(tester, _content, 'Chỉ có nội dung');
    await _tapKey(tester, 'questionNext');
    expect(find.text('Câu 3/20'), findsOneWidget);
    expect(_progressLabel(tester, 1), 'Câu 2, chưa hoàn chỉnh');
    final stored = await h.questions(tester, set.id);
    expect(stored, hasLength(2));
    expect(stored[1].question.content, 'Chỉ có nội dung');

    // Journey 6: back to the incomplete question, missing fields marked.
    await tester.tap(find.byKey(const Key('questionProgress1')));
    await settle(tester);
    expect(find.text('Câu 2/20'), findsOneWidget);
    expect(find.text('Chỉ có nội dung'), findsOneWidget);
    expect(find.text('Còn thiếu'), findsNWidgets(4));
    expect(find.text('Chưa chọn đáp án đúng'), findsOneWidget);

    // Back to question 1: its answers are still there.
    await _tapKey(tester, 'questionPrevious');
    expect(find.text('Câu 1/20'), findsOneWidget);
    expect(find.text('(2; +∞)'), findsOneWidget);
    expect(find.text('Còn thiếu'), findsNothing);
    [first] = (await h.questions(tester, set.id)).take(1).toList();
    expect(first.options, hasLength(4));
  });

  testWidgets('"Tiếp" on the keyboard moves content → A → B → C → D', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.newSet();
    await h.open(tester, set.id);

    final content = _content;
    await tester.tap(content);
    await tester.pump();
    for (var i = 0; i < 4; i++) {
      await tester.testTextInput.receiveAction(TextInputAction.next);
      await tester.pump();
      final field = tester.widget<TextField>(_option(i));
      expect(field.focusNode!.hasFocus, isTrue, reason: 'option $i');
    }
  });

  testWidgets('journey 7: two identical answers are flagged', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.newSet();
    await h.open(tester, set.id);

    await _type(tester, _option(0), 'x = 2');
    await _type(tester, _option(1), ' x = 2 ');
    expect(find.text('Đáp án B trùng với A'), findsOneWidget);
    await _type(tester, _option(1), 'x = 3');
    expect(find.text('Đáp án B trùng với A'), findsNothing);
  });

  testWidgets('AC2 / journey 8: going to the background saves at once and '
      'the text is back after a restart', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.newSet();
    await h.open(tester, set.id);

    await _type(tester, _content, 'Đang gõ dở câu 1');
    // Well before the 500 ms autosave: the app is sent to the background.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    await settle(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final [saved] = await h.questions(tester, set.id);
    expect(saved.question.content, 'Đang gõ dở câu 1');

    await h.close(tester);
    await h.open(tester, set.id);
    expect(find.text('Đang gõ dở câu 1'), findsOneWidget);
  });

  testWidgets('leaving with Back keeps the last keystrokes', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.newSet();
    await h.open(tester, set.id);

    await _type(tester, _content, 'Vừa gõ');
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    final [saved] = await h.questions(tester, set.id);
    expect(saved.question.content, 'Vừa gõ');
  });

  testWidgets('leaving an untouched new question stores nothing', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.newSet();
    await h.open(tester, set.id);

    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(await h.questions(tester, set.id), isEmpty);
  });

  testWidgets('AC4: line breaks in content and answers are stored', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.newSet();
    await h.open(tester, set.id);

    await _type(tester, _content, 'Cho hệ:\nx + y = 1\nx − y = 3');
    await _type(tester, _option(0), 'x = 2\ny = −1');
    final content = tester.widget<TextField>(_content);
    expect(content.maxLines, isNull);
    expect(content.keyboardType, TextInputType.multiline);
    expect(tester.widget<TextField>(_option(0)).maxLines, isNull);

    await tester.pump(const Duration(milliseconds: 600));
    await settle(tester);
    final [saved] = await h.questions(tester, set.id);
    expect(saved.question.content, 'Cho hệ:\nx + y = 1\nx − y = 3');
    expect(saved.options.first.content, 'x = 2\ny = −1');
  });

  testWidgets('journey 9: "Hoàn tất" on the last question opens the list', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.newSet(planned: 2);
    await h.open(tester, set.id);

    expect(find.byKey(const Key('questionFinish')), findsNothing);
    await _type(tester, _content, 'Câu 1');
    await _tapKey(tester, 'questionNext');
    expect(find.text('Câu 2/2'), findsOneWidget);
    await _type(tester, _content, 'Câu 2');
    await _tapKey(tester, 'questionFinish');
    expect(find.text('Câu hỏi 2/2'), findsOneWidget);
    final saved = await h.questions(tester, set.id);
    expect(saved.map((q) => q.question.content), ['Câu 1', 'Câu 2']);
  });

  testWidgets('a set without a planned count counts what is written', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.newSet(planned: null);
    await h.open(tester, set.id);

    expect(find.text('Câu 1/1'), findsOneWidget);
    await _type(tester, _content, 'Câu 1');
    await _tapKey(tester, 'questionNext');
    expect(find.text('Câu 2/2'), findsOneWidget);
  });

  testWidgets('a locked set opens read-only and saves nothing', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.newSet(planned: 1);
    await h.repo.addQuestion(
      set.id,
      content: 'Câu đã trộn',
      options: const [
        OptionDraft(content: 'a', isCorrect: true),
        OptionDraft(content: 'b'),
        OptionDraft(content: 'c'),
        OptionDraft(content: 'd'),
      ],
    );
    await h.repo.updateExamSet(set.copyWith(status: ExamSetStatus.locked));
    await h.open(tester, set.id);

    expect(
      find.text('Bộ đề đã trộn nên không sửa được câu hỏi.'),
      findsOneWidget,
    );
    expect(tester.widget<TextField>(_content).readOnly, isTrue);
    await _tapKey(tester, 'questionCorrect2');
    final [saved] = await h.questions(tester, set.id);
    expect(saved.options.map((o) => o.isCorrect), [true, false, false, false]);
  });

  testWidgets('fits a 320 dp screen at 2× text', (tester) async {
    setPhone(tester, logicalSize: const Size(320, 640), textScale: 2);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.newSet();
    await h.open(tester, set.id);
    await _fill(tester, content: 'Nội dung');
    await _tapKey(tester, 'questionCorrect3');
    await tester.pump(const Duration(milliseconds: 600));
    await settle(tester);
    expect(tester.takeException(), isNull);
  });

  group('US-14 shuffle options', () {
    final hint = find.byKey(const Key('questionLockHint'));

    bool switchValue(WidgetTester tester, String key) =>
        tester.widget<SwitchListTile>(find.byKey(Key(key))).value;

    Future<void> saved(WidgetTester tester) async {
      await tester.pump(const Duration(milliseconds: 600));
      await settle(tester);
    }

    testWidgets('journey 1 / AC1: both switches start off and are saved', (
      tester,
    ) async {
      setPhone(tester);
      final h = _Harness();
      addTearDown(h.db.close);
      final set = await h.newSet();
      await h.open(tester, set.id);

      expect(find.text('Tuỳ chọn trộn'), findsOneWidget);
      expect(find.text('Giữ nguyên vị trí câu'), findsOneWidget);
      expect(find.text('Không đảo thứ tự đáp án'), findsOneWidget);
      expect(switchValue(tester, 'questionKeepPosition'), isFalse);
      expect(switchValue(tester, 'questionLockOptionOrder'), isFalse);

      await _fill(tester, content: 'Câu 1');
      await _tapKey(tester, 'questionKeepPosition');
      await _tapKey(tester, 'questionLockOptionOrder');
      await saved(tester);
      var [stored] = await h.questions(tester, set.id);
      expect(stored.question.keepPosition, isTrue);
      expect(stored.question.lockOptionOrder, isTrue);

      await _tapKey(tester, 'questionKeepPosition');
      await saved(tester);
      [stored] = await h.questions(tester, set.id);
      expect(stored.question.keepPosition, isFalse);
      expect(stored.question.lockOptionOrder, isTrue);

      await h.close(tester);
      await h.open(tester, set.id);
      expect(switchValue(tester, 'questionKeepPosition'), isFalse);
      expect(switchValue(tester, 'questionLockOptionOrder'), isTrue);
    });

    testWidgets('journey 2–3: an answer naming others offers the lock; '
        '"Bật" turns it on', (tester) async {
      setPhone(tester);
      final h = _Harness();
      addTearDown(h.db.close);
      final set = await h.newSet();
      await h.open(tester, set.id);

      await _fill(
        tester,
        content: 'Mệnh đề nào đúng?',
        options: const ['x > 1', 'x < 3', 'x = 2', 'Cả A và B đều đúng'],
      );
      expect(hint, findsOneWidget);
      expect(
        find.text(
          "Đáp án D nhắc tới vị trí đáp án khác. "
          "Bật 'Không đảo thứ tự đáp án'?",
        ),
        findsOneWidget,
      );
      await _tapKey(tester, 'questionLockHintAccept');
      expect(hint, findsNothing);
      expect(switchValue(tester, 'questionLockOptionOrder'), isTrue);
      await saved(tester);
      final [stored] = await h.questions(tester, set.id);
      expect(stored.question.lockOptionOrder, isTrue);
    });

    testWidgets('AC2: the hint shows once; after "Bỏ qua" it never returns', (
      tester,
    ) async {
      setPhone(tester);
      final h = _Harness();
      addTearDown(h.db.close);
      final set = await h.newSet();
      await h.open(tester, set.id);

      await _fill(tester, content: 'Câu 1');
      expect(hint, findsNothing);
      await _type(tester, _option(3), 'Tất cả các đáp án trên');
      expect(hint, findsOneWidget);
      await _tapKey(tester, 'questionLockHintDismiss');
      expect(hint, findsNothing);
      expect(switchValue(tester, 'questionLockOptionOrder'), isFalse);

      // Typing another such answer does not bring it back…
      await _type(tester, _option(2), 'Cả A và B');
      expect(hint, findsNothing);
      await saved(tester);
      final [stored] = await h.questions(tester, set.id);
      expect(stored.question.lockOptionOrder, isFalse);
      expect(stored.question.optionLockHintDone, isTrue);

      // …nor does reopening the question.
      await h.close(tester);
      await h.open(tester, set.id);
      await _type(tester, _option(3), 'Không có đáp án nào đúng');
      expect(hint, findsNothing);
    });

    testWidgets('AC2: each question gets its own hint', (tester) async {
      setPhone(tester);
      final h = _Harness();
      addTearDown(h.db.close);
      final set = await h.newSet();
      await h.open(tester, set.id);

      await _type(tester, _option(3), 'Cả A và B');
      await _tapKey(tester, 'questionLockHintDismiss');
      await _tapKey(tester, 'questionNext');
      expect(find.text('Câu 2/20'), findsOneWidget);
      await _type(tester, _option(2), 'A, B đều đúng');
      expect(
        find.text(
          "Đáp án C nhắc tới vị trí đáp án khác. "
          "Bật 'Không đảo thứ tự đáp án'?",
        ),
        findsOneWidget,
      );
    });

    testWidgets('no hint when the order is already locked', (tester) async {
      setPhone(tester);
      final h = _Harness();
      addTearDown(h.db.close);
      final set = await h.newSet();
      await h.open(tester, set.id);

      await _tapKey(tester, 'questionLockOptionOrder');
      await _type(tester, _option(3), 'Cả A và B đều đúng');
      expect(hint, findsNothing);
    });

    testWidgets('a locked set shows the switches but they cannot change', (
      tester,
    ) async {
      setPhone(tester);
      final h = _Harness();
      addTearDown(h.db.close);
      final set = await h.newSet(planned: 1);
      await h.repo.addQuestion(
        set.id,
        content: 'Câu đã trộn',
        keepPosition: true,
        options: const [
          OptionDraft(content: 'a', isCorrect: true),
          OptionDraft(content: 'b'),
          OptionDraft(content: 'c'),
          OptionDraft(content: 'Cả A và B'),
        ],
      );
      await h.repo.updateExamSet(set.copyWith(status: ExamSetStatus.locked));
      await h.open(tester, set.id);

      expect(switchValue(tester, 'questionKeepPosition'), isTrue);
      await _tapKey(tester, 'questionLockOptionOrder');
      expect(switchValue(tester, 'questionLockOptionOrder'), isFalse);
      expect(hint, findsNothing);
    });
  });
}
