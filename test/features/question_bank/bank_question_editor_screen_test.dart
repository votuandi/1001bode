import 'dart:async';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/router.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/question_bank_repository.dart';
import 'package:bode1001/data/repositories/tag_repository.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/tag.dart';
import 'package:bode1001/features/question_bank/bank_question_card.dart';
import 'package:bode1001/features/question_bank/bank_question_editor_screen.dart';
import 'package:bode1001/features/question_editor/question_editor_screen.dart';
import 'package:bode1001/features/question_editor/question_form.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/layout_checks.dart';
import '../../support/test_database.dart';

const _options = [
  OptionDraft(content: '(−∞; 2)'),
  OptionDraft(content: '(2; +∞)', isCorrect: true),
  OptionDraft(content: '[2; +∞)'),
  OptionDraft(content: '(−∞; −2)'),
];

const _content = 'Tập nghiệm của bất phương trình 2x − 4 > 0 là:';

Future<void> _pumpApp(WidgetTester tester, AppDatabase db) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: const BodeApp(),
    ),
  );
  await settle(tester);
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Kho câu hỏi'),
    ),
  );
  await settle(tester);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await settle(tester);
}

/// Clears snackbars, which cover the bottom buttons on the small test screen.
Future<void> _hideSnackBars(WidgetTester tester) async {
  for (final m in tester.stateList<ScaffoldMessengerState>(
    find.byType(ScaffoldMessenger),
  )) {
    m.removeCurrentSnackBar();
  }
  await tester.pump();
}

Future<void> _type(WidgetTester tester, Key key, String text) async {
  final field = find.byKey(key);
  await tester.ensureVisible(field);
  await tester.enterText(field, text);
  await tester.pump();
}

Future<void> _fill(
  WidgetTester tester, {
  String content = _content,
  List<String> answers = const ['(−∞; 2)', '(2; +∞)', '[2; +∞)', '(−∞; −2)'],
  int correct = 1,
}) async {
  await _type(tester, const Key('questionContent'), content);
  for (final (i, a) in answers.indexed) {
    await _type(tester, Key('questionOptionText$i'), a);
  }
  await _tap(tester, find.byKey(Key('questionCorrect$correct')));
}

Future<Map<String, TagGroupWithTags>> _groups(
  WidgetTester tester,
  AppDatabase db,
) => runDb(
  tester,
  () async => {
    for (final g in await TagRepository(db).watchTagGroups().first)
      g.group.name: g,
  },
);

String _tagId(Map<String, TagGroupWithTags> groups, String group, String tag) =>
    groups[group]!.tags.firstWhere((t) => t.name == tag).id;

QuestionBankRepository _bank(AppDatabase db) => QuestionBankRepository(db);

void main() {
  setUpAll(loadAppFonts);

  testWidgets('US-49-AC1 the bank editor and the exam set editor share '
      'one question form', (tester) async {
    final db = openTestDatabase();
    addTearDown(db.close);
    final set = await runDb(
      tester,
      () => ExamSetRepository(db).createExamSet(title: 'Đề'),
    );
    await _pumpApp(tester, db);
    final router = ProviderScope.containerOf(
      tester.element(find.byType(BodeApp)),
    ).read(appRouterProvider);
    unawaited(router.push(AppRoutes.questionEditor(set.id)));
    await settle(tester);
    expect(find.byType(QuestionEditorScreen), findsOneWidget);
    expect(find.byType(QuestionForm), findsOneWidget);
    expect(find.byKey(const Key('questionKeepPosition')), findsOneWidget);

    router.go(AppRoutes.bankQuestionNew);
    await settle(tester);
    expect(find.byType(BankQuestionEditorScreen), findsOneWidget);
    expect(find.byType(QuestionForm), findsOneWidget);
    // The bank has no place in an exam set to keep.
    expect(find.byKey(const Key('questionKeepPosition')), findsNothing);
    expect(find.byKey(const Key('questionLockOptionOrder')), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
  });

  testWidgets('journeys 1–2: tags of the last save, "Lưu, soạn tiếp" '
      'empties the form and keeps the tags', (tester) async {
    final db = openTestDatabase();
    addTearDown(db.close);
    final groups = await _groups(tester, db);
    final lop10 = _tagId(groups, 'Khối lớp', 'Lớp 10');
    final toan = _tagId(groups, 'Môn học', 'Toán');
    await runDb(
      tester,
      () => _bank(db).addBankQuestion(
        content: 'Câu cũ',
        options: _options,
        tagIds: {lop10, toan},
      ),
    );
    await _pumpApp(tester, db);

    await _tap(tester, find.byKey(const ValueKey('bankAddFab')).hitTestable());
    expect(find.text('Câu hỏi mới'), findsOneWidget);
    expect(find.byKey(ValueKey('bankEditorTag-$lop10')), findsOneWidget);
    expect(find.byKey(ValueKey('bankEditorTag-$toan')), findsOneWidget);

    await _fill(tester);
    await _tap(tester, find.byKey(const Key('bankEditorSaveNext')));
    expect(find.text('Đã lưu vào kho'), findsOneWidget);
    expect(find.text('Câu hỏi mới'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('questionContent')))
          .controller!
          .text,
      isEmpty,
    );
    expect(find.byKey(ValueKey('bankEditorTag-$lop10')), findsOneWidget);
    expect(find.byKey(ValueKey('bankEditorTag-$toan')), findsOneWidget);
    await _hideSnackBars(tester);

    final stored = await runDb(tester, () async {
      final [match] = await _bank(db).findDuplicates(_content, _options);
      return _bank(db).getBankQuestion(match.id);
    });
    expect(stored!.tagIds, {lop10, toan});
    expect(stored.options.map((o) => o.isCorrect), [false, true, false, false]);

    // Removing a tag before the next save stores the question without it.
    await _tap(tester, find.byTooltip('Bỏ tag Toán'));
    await _fill(tester, content: 'Câu thứ hai');
    await _tap(tester, find.byKey(const Key('bankEditorSave')));
    expect(find.byType(BankQuestionEditorScreen), findsNothing);
    expect(find.byType(BankQuestionCard), findsNWidgets(3));
    expect(await runDb(tester, () => _bank(db).lastSavedTagIds()), {lop10});
  });

  testWidgets('journey 3: an incomplete question is not stored', (
    tester,
  ) async {
    final db = openTestDatabase();
    addTearDown(db.close);
    await _pumpApp(tester, db);
    await _tap(tester, find.text('Tạo câu hỏi'));

    await _fill(tester, answers: const ['1', '2', '3', '']);
    await _tap(tester, find.byKey(const Key('bankEditorSave')));
    expect(find.text('Câu chưa hoàn chỉnh'), findsOneWidget);
    await _hideSnackBars(tester);
    expect(find.text('Còn thiếu'), findsOneWidget);
    expect(find.byType(BankQuestionEditorScreen), findsOneWidget);
    expect(
      await runDb(tester, () => _bank(db).watchBankQuestions().first),
      isEmpty,
    );

    // Leaving with the typing asks first.
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('Bỏ thay đổi chưa lưu?'), findsOneWidget);
    await _tap(tester, find.text('Bỏ thay đổi'));
    expect(find.byType(BankQuestionEditorScreen), findsNothing);
    expect(find.text('Kho câu hỏi đang trống'), findsOneWidget);
  });

  testWidgets('journey 4, US-49-AC2: a duplicate by content_hash warns with '
      '"Xem câu đó" and "Vẫn lưu"', (tester) async {
    final db = openTestDatabase();
    addTearDown(db.close);
    final original = await runDb(
      tester,
      () => _bank(db).addBankQuestion(content: _content, options: _options),
    );
    await _pumpApp(tester, db);
    await _tap(tester, find.byKey(const ValueKey('bankAddFab')).hitTestable());

    // Extra spaces and other letter case are the same question.
    await _fill(
      tester,
      content: '  TẬP nghiệm của  bất phương trình 2x − 4 > 0 là: ',
      answers: const ['(−∞; 2) ', '(2;  +∞)', '[2; +∞)', '(−∞; −2)'],
    );
    await _tap(tester, find.byKey(const Key('bankEditorSave')));
    expect(find.text('Câu này đã có trong kho'), findsOneWidget);

    await _tap(tester, find.byKey(const Key('bankDuplicateView')));
    expect(find.text('Sửa câu hỏi'), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('questionContent')))
          .controller!
          .text,
      original.content,
    );
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('Câu hỏi mới'), findsOneWidget);

    await _tap(tester, find.byKey(const Key('bankEditorSave')));
    await _tap(tester, find.byKey(const Key('bankDuplicateSaveAnyway')));
    expect(find.text('Đã lưu vào kho'), findsOneWidget);
    expect(find.byType(BankQuestionCard), findsNWidgets(2));
  });

  testWidgets('journey 5: editing a question used in 3 exam sets shows the '
      'note first and leaves the exam sets alone', (tester) async {
    final db = openTestDatabase();
    addTearDown(db.close);
    final (source, sets) = await runDb(tester, () async {
      final source = await _bank(db)
          .addBankQuestion(content: _content, options: _options);
      final sets = <String>[];
      for (var i = 1; i <= 3; i++) {
        final set = await ExamSetRepository(db).createExamSet(title: 'Đề $i');
        await _bank(db).copyToExamSet(source.id, set.id);
        sets.add(set.id);
      }
      return (source, sets);
    });
    await _pumpApp(tester, db);
    await _tap(tester, find.byType(BankQuestionCard));

    expect(find.text('Sửa câu hỏi'), findsOneWidget);
    expect(
      find.text('Đã dùng trong 3 bộ đề – sửa ở đây không làm đổi các đề đó'),
      findsOneWidget,
    );
    await _tap(tester, find.byKey(const Key('questionCorrect2')));
    await _tap(tester, find.byKey(const Key('bankEditorSaveTop')));
    expect(find.text('Đã lưu vào kho'), findsOneWidget);

    final (edited, copies) = await runDb(tester, () async {
      final edited = await _bank(db).getBankQuestion(source.id);
      final copies = [
        for (final id in sets)
          ...await ExamSetRepository(db).watchQuestions(id).first,
      ];
      return (edited, copies);
    });
    expect(edited!.options.map((o) => o.isCorrect), [
      false,
      false,
      true,
      false,
    ]);
    expect(copies, hasLength(3));
    for (final copy in copies) {
      expect(copy.options.map((o) => o.isCorrect), [false, true, false, false]);
    }
  });

  testWidgets('US-49-AC3 "Nhân bản" makes a new question with the same tags', (
    tester,
  ) async {
    final db = openTestDatabase();
    addTearDown(db.close);
    final groups = await _groups(tester, db);
    final tags = {
      _tagId(groups, 'Khối lớp', 'Lớp 10'),
      _tagId(groups, 'Mức độ', 'Nhận biết'),
    };
    final source = await runDb(
      tester,
      () => _bank(db)
          .addBankQuestion(content: _content, options: _options, tagIds: tags),
    );
    await _pumpApp(tester, db);
    await _tap(tester, find.byType(BankQuestionCard));

    await _tap(tester, find.byKey(const Key('bankEditorMenu')));
    await _tap(tester, find.text('Nhân bản'));
    expect(find.text('Đã nhân bản câu hỏi'), findsOneWidget);
    expect(find.text('Sửa câu hỏi'), findsOneWidget);

    final all = await runDb(tester, () => _bank(db).watchBankQuestions().first);
    expect(all, hasLength(2));
    final copy = all.firstWhere((q) => q.id != source.id);
    final stored = await runDb(
      tester,
      () => _bank(db).getBankQuestion(copy.id),
    );
    expect(stored!.question.content, _content);
    expect(stored.tagIds, tags);
    for (final id in tags) {
      expect(find.byKey(ValueKey('bankEditorTag-$id')), findsOneWidget);
    }

    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(BankQuestionCard), findsNWidgets(2));
  });

  for (final (size, scale) in [
    (const Size(390, 844), 1.0),
    (const Size(320, 640), 2.0),
  ]) {
    testWidgets('K03 fits ${size.width.toInt()} dp at $scale× text', (
      tester,
    ) async {
      setPhone(tester, logicalSize: size, textScale: scale);
      final db = openTestDatabase();
      addTearDown(db.close);
      final groups = await _groups(tester, db);
      final source = await runDb(
        tester,
        () => _bank(db).addBankQuestion(
          content: _content,
          options: _options,
          tagIds: {
            _tagId(groups, 'Khối lớp', 'Lớp 10'),
            _tagId(groups, 'Môn học', 'Toán'),
            _tagId(groups, 'Mức độ', 'Nhận biết'),
          },
        ),
      );
      await runDb(tester, () async {
        final set = await ExamSetRepository(db).createExamSet(title: 'Đề');
        await _bank(db).copyToExamSet(source.id, set.id);
      });
      await _pumpApp(tester, db);
      await _tap(tester, find.byType(BankQuestionCard));
      expect(find.byKey(const Key('bankEditorUsedIn')), findsOneWidget);
      if (scale == 1.0) {
        expectNoClippedText(
          tester,
          within: find.byType(BankQuestionEditorScreen),
        );
      } else {
        // The question fields are S04's, checked there; the parts K03 adds
        // must wrap instead of cutting.
        for (final key in [
          'bankEditorUsedIn',
          'bankEditorSave',
          'bankEditorSaveNext',
          'bankEditorAddTag',
        ]) {
          expectNoClippedText(tester, within: find.byKey(Key(key)));
        }
        for (final chip in find.byType(InputChip).evaluate()) {
          expectNoClippedText(tester, within: find.byWidget(chip.widget));
        }
      }
      expect(tester.takeException(), isNull);
    });
  }
}
