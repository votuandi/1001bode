import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/router.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/question_bank_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/question_draft.dart';
import 'package:bode1001/features/question_bank/bank_question_card.dart';
import 'package:bode1001/features/question_bank/bank_question_editor_screen.dart';
import 'package:bode1001/features/question_editor/short_answer_fields.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/layout_checks.dart';
import '../../support/test_database.dart';
import '../../support/three_part_set.dart';

Future<void> _open(WidgetTester tester, AppDatabase db, String route) async {
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: const BodeApp(),
    ),
  );
  await settle(tester);
  final router = ProviderScope.containerOf(tester.element(find.byType(BodeApp)))
      .read(appRouterProvider);
  router.go(route);
  await settle(tester);
}

/// Removes the app, as when it is killed.
Future<void> _kill(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await settle(tester);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  for (final m in tester.stateList<ScaffoldMessengerState>(
    find.byType(ScaffoldMessenger),
  )) {
    m.removeCurrentSnackBar();
  }
  await tester.pump(const Duration(milliseconds: 200));
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await settle(tester);
}

Finder _key(String key) => find.byKey(Key(key));

Future<void> _type(WidgetTester tester, String key, String text) async {
  await tester.ensureVisible(_key(key));
  await tester.enterText(_key(key), text);
  await tester.pump();
}

Future<void> _choose(WidgetTester tester, String type) => _tap(
  tester,
  find.descendant(of: _key('questionType'), matching: find.text(type)),
);

String _text(WidgetTester tester, String key) =>
    tester.widget<TextField>(_key(key)).controller!.text;

final _suggestions = find.descendant(
  of: find.byType(ShortAnswerFields),
  matching: find.byType(ActionChip),
);

const _invalid = 'Đáp số tối đa 4 ký tự';

void main() {
  setUpAll(loadAppFonts);

  Future<List<QuestionDraft>> bankRows(WidgetTester tester, AppDatabase db) =>
      runDb(tester, () async {
        final bank = QuestionBankRepository(db);
        return [
          for (final q in await bank.watchBankQuestions().first)
            QuestionDraft.fromBank((await bank.getBankQuestion(q.id))!),
        ];
      });

  Future<ExamSet> threeParts(WidgetTester tester, AppDatabase db) => runDb(
    tester,
    () => ExamSetRepository(db).createExamSet(
      title: 'Đề 3 phần',
      kind: ExamSetKind.threeParts,
      partPoints: threePartPoints,
      partCounts: threePartCounts,
    ),
  );

  Future<List<QuestionWithOptions>> rows(
    WidgetTester tester,
    AppDatabase db,
    ExamSet set,
  ) => runDb(tester, () => ExamSetRepository(db).getQuestions(set.id));

  testWidgets('US-57 journeys 1–4: write a short answer in the bank, tap the '
      'suggested writing, errors at the field, reopen it', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    await _open(tester, db, AppRoutes.bankQuestionNew);
    await _choose(tester, 'Trả lời ngắn');
    expect(_key('questionOptionText0'), findsNothing);
    expect(_key('questionLockOptionOrder'), findsNothing);
    await _type(tester, 'questionContent', 'Tính 1 : 2');

    // AC1: an answer is needed.
    await _tap(tester, _key('bankEditorSave'));
    expect(find.text('Còn thiếu'), findsOneWidget);
    for (final wrong in ['12345', '1,2,3', '1,', '-']) {
      await _type(tester, 'shortAnswer0', wrong);
      expect(find.textContaining(_invalid), findsOneWidget, reason: wrong);
      await _tap(tester, _key('bankEditorSave'));
      expect(await bankRows(tester, db), isEmpty, reason: wrong);
    }

    // AC2, AC3: written with a comma; the other writing is only offered.
    await _type(tester, 'shortAnswer0', ' 0.5 ');
    expect(_text(tester, 'shortAnswer0'), '0,5');
    expect(find.textContaining(_invalid), findsNothing);
    expect(_key('shortAnswer1'), findsNothing);
    await _tap(tester, _key('shortAnswerSuggestion-0,50'));
    expect(_text(tester, 'shortAnswer1'), '0,50');
    expect(_suggestions, findsNothing);
    await _tap(tester, _key('bankEditorSave'));
    expect(find.byType(BankQuestionEditorScreen), findsNothing);
    expect((await bankRows(tester, db)).single.shortAnswers, ['0,5', '0,50']);
    expect(find.textContaining('Đáp số: 0,5 hoặc 0,50'), findsOneWidget);

    await _tap(tester, find.byType(BankQuestionCard));
    expect(_text(tester, 'shortAnswer0'), '0,5');
    expect(_text(tester, 'shortAnswer1'), '0,50');
    await _tap(tester, _key('shortAnswerRemove0'));
    expect(_text(tester, 'shortAnswer0'), '0,50');
    await _tap(tester, _key('bankEditorSave'));
    expect((await bankRows(tester, db)).single.shortAnswers, ['0,50']);
    await _kill(tester);
  });

  testWidgets('US-57-AC3 a suggestion not tapped is not saved; "Lưu, soạn '
      'tiếp" goes on with an empty short answer', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    await _open(tester, db, AppRoutes.bankQuestionNew);
    await _choose(tester, 'Trả lời ngắn');
    await _type(tester, 'questionContent', 'Câu 1');
    await _type(tester, 'shortAnswer0', '5');
    expect(_suggestions, findsNWidgets(2));
    // One more field, left empty, is no answer.
    await _tap(tester, _key('shortAnswerAdd'));
    expect(_key('shortAnswer1'), findsOneWidget);
    await _tap(tester, _key('bankEditorSaveNext'));
    expect((await bankRows(tester, db)).single.shortAnswers, ['5']);
    expect(_text(tester, 'shortAnswer0'), isEmpty);
    expect(_key('shortAnswer1'), findsNothing);
    await _kill(tester);
  });

  testWidgets('an error waits while the answer can still become valid, and '
      'shows once the field is left', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    await _open(tester, db, AppRoutes.bankQuestionNew);
    await _choose(tester, 'Trả lời ngắn');
    await _type(tester, 'shortAnswer0', '1,');
    expect(find.textContaining(_invalid), findsNothing);
    await _tap(tester, _key('questionContent'));
    expect(find.textContaining(_invalid), findsOneWidget);
    await _type(tester, 'shortAnswer0', '1,2');
    expect(find.textContaining(_invalid), findsNothing);
    await _tap(tester, _key('shortAnswerAdd'));
    await _type(tester, 'shortAnswer1', '1,2');
    expect(find.text('Cách viết này đã có ở trên'), findsNothing);
    await _tap(tester, _key('questionContent'));
    expect(find.text('Cách viết này đã có ở trên'), findsOneWidget);
    await _kill(tester);
  });

  testWidgets('US-57-AC4 bank: closed while typing, the answers are back as '
      'typed', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    await _open(tester, db, AppRoutes.bankQuestionNew);
    await _choose(tester, 'Trả lời ngắn');
    await _type(tester, 'shortAnswer0', '0,5');
    await _tap(tester, _key('shortAnswerAdd'));
    await _type(tester, 'shortAnswer1', '1,2,3');
    await _kill(tester);
    await _open(tester, db, AppRoutes.bankQuestionNew);
    expect(_text(tester, 'shortAnswer0'), '0,5');
    expect(_text(tester, 'shortAnswer1'), '1,2,3');
    expect(await bankRows(tester, db), isEmpty);
    await _kill(tester);
  });

  testWidgets('US-57-AC4 a "3 phần" set: an unfinished answer is kept, marked '
      'in the list, and the next question has the same type', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    final set = await threeParts(tester, db);
    await _open(tester, db, AppRoutes.questionEditor(set.id));
    // The type alone stores nothing.
    await _choose(tester, 'Trả lời ngắn');
    await _tap(tester, _key('questionContent'));
    await _kill(tester);
    expect(await rows(tester, db, set), isEmpty);

    await _open(tester, db, AppRoutes.questionEditor(set.id));
    await _choose(tester, 'Trả lời ngắn');
    await _type(tester, 'questionContent', 'Tính');
    await _kill(tester);
    await _open(tester, db, AppRoutes.examSetQuestions(set.id));
    expect(find.text('Chưa có đáp số'), findsOneWidget);

    await _open(tester, db, AppRoutes.questionEditor(set.id));
    expect(find.text('Còn thiếu'), findsOneWidget);
    await _type(tester, 'shortAnswer0', '12345');
    await _kill(tester);
    final [row] = await rows(tester, db, set);
    expect(row.question.shortAnswers, isEmpty);
    expect(isQuestionComplete(row), isFalse);
    await _open(tester, db, AppRoutes.examSetQuestions(set.id));
    expect(find.text('Đáp số chưa hợp lệ'), findsOneWidget);
    await _open(tester, db, AppRoutes.questionEditor(set.id));
    expect(_text(tester, 'shortAnswer0'), '12345');
    expect(find.textContaining(_invalid), findsOneWidget);

    await _type(tester, 'shortAnswer0', '-1.5');
    await _tap(tester, _key('questionNext'));
    expect(_text(tester, 'shortAnswer0'), isEmpty);
    await _open(tester, db, AppRoutes.examSetQuestions(set.id));
    expect(find.text('Đáp số: -1,5'), findsOneWidget);
    await _kill(tester);
  });

  testWidgets('changing the type asks before typed answers are dropped', (
    tester,
  ) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    final set = await threeParts(tester, db);
    await _open(tester, db, AppRoutes.questionEditor(set.id));
    await _type(tester, 'questionContent', 'Câu');
    await _type(tester, 'questionOptionText0', 'Một');
    await _choose(tester, 'Trả lời ngắn');
    expect(find.text('Đổi loại câu hỏi?'), findsOneWidget);
    await _tap(tester, find.text('Huỷ'));
    expect(_text(tester, 'questionOptionText0'), 'Một');

    await _choose(tester, 'Trả lời ngắn');
    await _tap(tester, find.text('Đổi loại'));
    await _type(tester, 'shortAnswer0', '7');
    await _choose(tester, 'Đúng/Sai');
    expect(find.textContaining('Các đáp số đã nhập'), findsOneWidget);
    await _tap(tester, find.text('Huỷ'));
    expect(_text(tester, 'shortAnswer0'), '7');
    await _choose(tester, 'Đúng/Sai');
    await _tap(tester, find.text('Đổi loại'));
    expect(_text(tester, 'questionOptionText0'), isEmpty);
    expect(_text(tester, 'questionContent'), 'Câu');
    await _kill(tester);
    final [row] = await rows(tester, db, set);
    expect(row.question.type, QuestionType.trueFalse);
    expect(row.question.shortAnswers, isEmpty);
    expect(row.options, hasLength(4));
  });

  testWidgets('a locked "3 phần" set shows the answers without a way to '
      'change them', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    final set = await runDb(tester, () => addThreePartSet(db));
    await runDb(
      tester,
      () => db.customStatement("UPDATE exam_set SET status = 'locked'"),
    );
    await _open(tester, db, AppRoutes.questionEditor(set.id, index: 4));
    expect(_text(tester, 'shortAnswer0'), '0,5');
    expect(tester.widget<TextField>(_key('shortAnswer0')).readOnly, isTrue);
    expect(_key('shortAnswerAdd'), findsNothing);
    expect(_key('shortAnswerRemove0'), findsNothing);
    expect(_suggestions, findsNothing);
    await _kill(tester);
  });

  for (final (size, scale) in [
    (const Size(320, 640), 2.0),
    (const Size(320, 640), 1.0),
    (const Size(360, 740), 1.0),
    (const Size(380, 800), 1.0),
    (const Size(390, 844), 1.0),
  ]) {
    testWidgets('${size.width} dp at $scale text: nothing cut, targets '
        '≥ 48 dp', (tester) async {
      setPhone(tester, logicalSize: size, textScale: scale);
      final db = openTestDatabase();
      addTearDown(db.close);
      await _open(tester, db, AppRoutes.bankQuestionNew);
      await _choose(tester, 'Trả lời ngắn');
      await _type(tester, 'shortAnswer0', '5');
      await _tap(tester, _key('shortAnswerSuggestion-5,0'));
      await _type(tester, 'shortAnswer1', '12345');
      await _tap(tester, _key('bankEditorSave'));
      expect(tester.takeException(), isNull);
      expect(find.textContaining(_invalid), findsOneWidget);
      expectNoClippedText(tester, within: find.byType(ShortAnswerFields));
      expectNoClippedText(tester, within: _key('questionType'));
      for (final key in ['shortAnswerRemove0', 'shortAnswerAdd']) {
        expect(tester.getSize(_key(key)).height, greaterThanOrEqualTo(48));
      }
      // One line per type: no word is broken.
      final label = tester.getSize(
        find.descendant(
          of: _key('questionType'),
          matching: find.text('Trả lời ngắn'),
        ),
      );
      expect(label.height, lessThan(30 * scale));
      await _kill(tester);
    });
  }
}
