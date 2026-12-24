import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/router.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/question_bank_repository.dart';
import 'package:bode1001/data/repositories/tag_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/question_draft.dart';
import 'package:bode1001/domain/tag.dart';
import 'package:bode1001/features/question_bank/bank_question_card.dart';
import 'package:bode1001/features/question_bank/bank_question_editor_screen.dart';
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

Future<void> _chooseTrueFalse(WidgetTester tester) => _tap(
  tester,
  find.descendant(of: _key('questionType'), matching: find.text('Đúng/Sai')),
);

String _text(WidgetTester tester, String key) =>
    tester.widget<TextField>(_key(key)).controller!.text;

/// The chosen side of statement [i] as the screen shows it.
Set<bool> _verdict(WidgetTester tester, int i) =>
    tester.widget<SegmentedButton<bool>>(_key('statementVerdict$i')).selected;

Finder _inStatement(int i, Finder matching) =>
    find.descendant(of: _key('questionStatement$i'), matching: matching);

void main() {
  setUpAll(loadAppFonts);

  Future<List<BankQuestionWithVerdicts>> bankRows(
    WidgetTester tester,
    AppDatabase db,
  ) => runDb(tester, () async {
    final bank = QuestionBankRepository(db);
    return [
      for (final q in await bank.watchBankQuestions().first)
        (
          type: q.type,
          draft: QuestionDraft.fromBank((await bank.getBankQuestion(q.id))!),
        ),
    ];
  });

  testWidgets('US-56 journeys 1–4: write a Đúng/Sai question in the bank, '
      'errors at the statement, reopen it', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    await _open(tester, db, AppRoutes.bankQuestionNew);
    await _chooseTrueFalse(tester);
    expect(_key('questionCorrect0'), findsNothing);
    expect(find.text('Giữ thứ tự các ý'), findsOneWidget);
    // Nothing is chosen for the teacher.
    for (var i = 0; i < 4; i++) {
      expect(_verdict(tester, i), isEmpty);
    }

    await _type(tester, 'questionContent', 'Cho hàm số y = x²');
    for (final (i, text) in ['Ý một', 'Ý hai', 'Ý ba'].indexed) {
      await _type(tester, 'questionOptionText$i', text);
    }
    await _tap(tester, _key('statementTrue0'));
    await _tap(tester, _key('statementFalse1'));
    await _tap(tester, _key('statementTrue2'));

    // AC1: d has neither text nor Đúng/Sai.
    await _tap(tester, _key('bankEditorSave'));
    expect(find.text('Câu chưa hoàn chỉnh'), findsOneWidget);
    expect(find.text('Còn thiếu'), findsOneWidget);
    expect(find.text('Chưa chọn Đúng hoặc Sai'), findsOneWidget);
    await _type(tester, 'questionOptionText3', 'Ý bốn');
    await _tap(tester, _key('bankEditorSave'));
    expect(find.text('Còn thiếu'), findsNothing);
    expect(find.text('Chưa chọn Đúng hoặc Sai'), findsOneWidget);
    expect(await bankRows(tester, db), isEmpty);

    await _tap(tester, _key('statementFalse3'));
    await _tap(tester, _key('questionLockOptionOrder'));
    await _tap(tester, _key('bankEditorSave'));
    expect(find.byType(BankQuestionEditorScreen), findsNothing);
    final [row] = await bankRows(tester, db);
    expect(row.type, QuestionType.trueFalse);
    expect(row.draft.verdicts, [true, false, true, false]);
    expect(row.draft.lockOptionOrder, isTrue);

    // AC4: the card says it in words.
    expect(find.textContaining('a Đúng, b Sai, c Đúng, d Sai'), findsOneWidget);
    await _tap(tester, find.byType(BankQuestionCard));
    expect(_text(tester, 'questionContent'), 'Cho hàm số y = x²');
    expect(_text(tester, 'questionOptionText3'), 'Ý bốn');
    expect(
      [for (var i = 0; i < 4; i++) _verdict(tester, i).single],
      [true, false, true, false],
    );
    // AC4: the chosen side differs by its icon too.
    expect(_inStatement(0, find.byIcon(Icons.check_circle)), findsOneWidget);
    expect(_inStatement(0, find.byIcon(Icons.cancel)), findsNothing);
    expect(_inStatement(1, find.byIcon(Icons.cancel)), findsOneWidget);
    expect(_inStatement(1, find.text('Đúng')), findsOneWidget);
    expect(_inStatement(1, find.text('Sai')), findsOneWidget);
    await _kill(tester);
  });

  testWidgets('US-56-AC3 the bank editor keeps an unfinished question when '
      'the app closes; "Bỏ thay đổi" and saving drop it', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    await _open(tester, db, AppRoutes.bankQuestionNew);
    await _chooseTrueFalse(tester);
    await _type(tester, 'questionContent', 'Đang gõ');
    await _type(tester, 'questionOptionText1', 'Ý hai');
    await _tap(tester, _key('statementFalse1'));
    await _kill(tester);

    await _open(tester, db, AppRoutes.bankQuestionNew);
    expect(find.text('Đã mở lại câu đang soạn dở'), findsOneWidget);
    expect(_text(tester, 'questionContent'), 'Đang gõ');
    expect(_text(tester, 'questionOptionText1'), 'Ý hai');
    expect(_verdict(tester, 1), {false});
    expect(_verdict(tester, 0), isEmpty);
    expect(await bankRows(tester, db), isEmpty);

    // Back still asks, and dropping it is final.
    await tester.binding.handlePopRoute();
    await settle(tester);
    await _tap(tester, find.text('Bỏ thay đổi'));
    await _kill(tester);
    await _open(tester, db, AppRoutes.bankQuestionNew);
    expect(_text(tester, 'questionContent'), isEmpty);
    await _kill(tester);

    // An edit of a stored question is kept apart from the stored one.
    final stored = await runDb(
      tester,
      () => QuestionBankRepository(db).addBankQuestion(
        type: QuestionType.trueFalse,
        content: 'Câu kho',
        options: statements
            .map((s) => OptionDraft(content: s.content))
            .toList(),
      ),
    );
    final route = AppRoutes.bankQuestionEdit(stored.id);
    await _open(tester, db, route);
    await _type(tester, 'questionContent', 'Câu kho sửa');
    await _kill(tester);
    expect((await bankRows(tester, db)).single.draft.content, 'Câu kho');
    await _open(tester, db, route);
    expect(_text(tester, 'questionContent'), 'Câu kho sửa');
    await _tap(tester, _key('bankEditorSave'));
    expect((await bankRows(tester, db)).single.draft.content, 'Câu kho sửa');
    expect(
      await runDb(tester, () => QuestionBankRepository(db).getDraft(stored.id)),
      isNull,
    );
    await _kill(tester);
  });

  testWidgets('"Lưu, soạn tiếp" keeps the type for the next question', (
    tester,
  ) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    await _open(tester, db, AppRoutes.bankQuestionNew);
    await _chooseTrueFalse(tester);
    await _type(tester, 'questionContent', 'Câu 1');
    for (var i = 0; i < 4; i++) {
      await _type(tester, 'questionOptionText$i', 'Ý $i');
      await _tap(tester, _key('statementTrue$i'));
    }
    await _tap(tester, _key('bankEditorSaveNext'));
    expect(await bankRows(tester, db), hasLength(1));
    expect(_text(tester, 'questionContent'), isEmpty);
    for (var i = 0; i < 4; i++) {
      expect(_verdict(tester, i), isEmpty);
    }
    await _kill(tester);
  });

  /// A stored true/false question of the bank with [tagIds].
  Future<String> addStored(
    WidgetTester tester,
    AppDatabase db,
    Set<String> tagIds,
  ) => runDb(
    tester,
    () async => (await QuestionBankRepository(db).addBankQuestion(
      type: QuestionType.trueFalse,
      content: 'Câu kho',
      options: [for (final s in statements) OptionDraft(content: s.content)],
      tagIds: tagIds,
    )).id,
  );

  /// Three tags of one group that allows several.
  Future<List<Tag>> newTags(WidgetTester tester, AppDatabase db) =>
      runDb(tester, () async {
        final tags = TagRepository(db);
        final group = await tags.createGroup(
          name: 'Chuyên đề thử',
          color: TagColor.values.first,
          singleSelect: false,
          forQuestions: true,
          forExamSets: false,
        );
        return [
          for (final name in ['Tag một', 'Tag hai', 'Tag ba'])
            await tags.createTag(group.id, name),
        ];
      });

  Future<Set<String>> tagsOf(WidgetTester tester, AppDatabase db, String id) =>
      runDb(
        tester,
        () async =>
            (await QuestionBankRepository(db).getBankQuestion(id))!.tagIds,
      );

  testWidgets('US-56-AC3 a tag deleted while the app was closed does not '
      'stop the kept question from being saved', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    final [gone, kept, _] = await newTags(tester, db);
    // A new question starts with the tags of the last saved one.
    await addStored(tester, db, {gone.id, kept.id});
    await _open(tester, db, AppRoutes.bankQuestionNew);
    await _chooseTrueFalse(tester);
    await _type(tester, 'questionContent', 'Câu mới');
    for (var i = 0; i < 4; i++) {
      await _type(tester, 'questionOptionText$i', 'Ý $i');
      await _tap(tester, _key('statementTrue$i'));
    }
    await _kill(tester);
    await runDb(tester, () => TagRepository(db).deleteTag(gone.id));

    await _open(tester, db, AppRoutes.bankQuestionNew);
    expect(_text(tester, 'questionContent'), 'Câu mới');
    await _tap(tester, _key('bankEditorSave'));
    expect(find.byType(BankQuestionEditorScreen), findsNothing);
    final all = await runDb(
      tester,
      () => QuestionBankRepository(db).watchBankQuestions().first,
    );
    final saved = all.singleWhere((q) => q.content == 'Câu mới');
    expect(await tagsOf(tester, db, saved.id), {kept.id});
    await _kill(tester);
  });

  testWidgets('US-56-AC3 tags put on a stored question after its edit was '
      'kept stay, together with the tag changes of that edit', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    final [first, second, third] = await newTags(tester, db);
    final untouched = await addStored(tester, db, {first.id});
    final changed = await addStored(tester, db, {first.id, second.id});
    for (final id in [untouched, changed]) {
      await _open(tester, db, AppRoutes.bankQuestionEdit(id));
      await _type(tester, 'questionContent', 'Sửa $id');
      if (id == changed) {
        await _tap(
          tester,
          find.descendant(
            of: find.byKey(ValueKey('bankEditorTag-${first.id}')),
            matching: find.byIcon(Icons.close),
          ),
        );
      }
      await _kill(tester);
    }
    // "Gắn tag" for several questions in the bank list.
    await runDb(
      tester,
      () => TagRepository(db).setTagsOfBankQuestions({
        untouched: {first.id, third.id},
        changed: {first.id, second.id, third.id},
      }),
    );
    for (final id in [untouched, changed]) {
      await _open(tester, db, AppRoutes.bankQuestionEdit(id));
      expect(_text(tester, 'questionContent'), 'Sửa $id');
      await _tap(tester, _key('bankEditorSave'));
      await _kill(tester);
    }
    expect(await tagsOf(tester, db, untouched), {first.id, third.id});
    expect(await tagsOf(tester, db, changed), {second.id, third.id});
  });

  Future<void> writeRawDraft(
    WidgetTester tester,
    AppDatabase db,
    String id,
    String json,
  ) => runDb(
    tester,
    () => db.customStatement(
      'INSERT OR REPLACE INTO bank_draft (id, draft) VALUES (?, ?)',
      [id, json],
    ),
  );

  Future<List<String>> draftIds(WidgetTester tester, AppDatabase db) => runDb(
    tester,
    () async => [
      for (final row
          in await db.customSelect('SELECT id FROM bank_draft').get())
        row.read<String>('id'),
    ],
  );

  testWidgets('US-56-AC3 an unreadable kept question is reported, stays until '
      'the teacher drops it, and then the editor works', (tester) async {
    setPhone(tester, logicalSize: const Size(320, 640), textScale: 2);
    final db = openTestDatabase();
    addTearDown(db.close);
    final id = await addStored(tester, db, {});
    for (final (draftId, route, content) in [
      ('new', AppRoutes.bankQuestionNew, ''),
      (id, AppRoutes.bankQuestionEdit(id), 'Câu kho'),
    ]) {
      await writeRawDraft(tester, db, draftId, '{"type":"loại lạ"}');
      await _open(tester, db, route);
      expect(find.text('Không đọc được câu đang soạn dở'), findsOneWidget);
      expect(_key('questionContent'), findsNothing);
      expect(tester.takeException(), isNull);
      await _kill(tester);
      expect(await draftIds(tester, db), [draftId]);

      await _open(tester, db, route);
      await _tap(tester, _key('bankDraftDiscard'));
      expect(_text(tester, 'questionContent'), content);
      expect(await draftIds(tester, db), isEmpty);
      await _type(tester, 'questionContent', 'Soạn tiếp');
      await _kill(tester);
      await _open(tester, db, route);
      expect(_text(tester, 'questionContent'), 'Soạn tiếp');
      await _kill(tester);
      await runDb(tester, () => db.customStatement('DELETE FROM bank_draft'));
    }
  });

  testWidgets('US-56-AC3 "Lưu, soạn tiếp" onto an unreadable kept question '
      'still reports the save', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    final id = await addStored(tester, db, {});
    await writeRawDraft(tester, db, 'new', 'hỏng');
    await _open(tester, db, AppRoutes.bankQuestionEdit(id));
    await _type(tester, 'questionContent', 'Câu kho sửa');
    await _tap(tester, _key('bankEditorSaveNext'));
    expect(find.text('Đã lưu vào kho'), findsOneWidget);
    expect((await bankRows(tester, db)).single.draft.content, 'Câu kho sửa');
    expect(find.text('Không đọc được câu đang soạn dở'), findsOneWidget);
    await _tap(tester, _key('bankDraftDiscard'));
    expect(find.text('Câu hỏi mới'), findsOneWidget);
    expect(_text(tester, 'questionContent'), isEmpty);
    await _kill(tester);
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

  testWidgets('US-56-AC2, AC3 a "3 phần" set: autosaved with statements not '
      'chosen, reopened as left, incomplete in the list', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    final set = await threeParts(tester, db);
    await _open(tester, db, AppRoutes.questionEditor(set.id));
    await _chooseTrueFalse(tester);
    await _type(tester, 'questionContent', 'Cho hàm số');
    for (var i = 0; i < 4; i++) {
      await _type(tester, 'questionOptionText$i', 'Ý $i');
    }
    await _tap(tester, _key('statementTrue0'));
    await _tap(tester, _key('statementFalse1'));
    await _kill(tester);

    final [row] = await runDb(
      tester,
      () => ExamSetRepository(db).getQuestions(set.id),
    );
    expect(row.question.type, QuestionType.trueFalse);
    expect(isQuestionComplete(row), isFalse);
    await _open(tester, db, AppRoutes.questionEditor(set.id));
    expect(_text(tester, 'questionContent'), 'Cho hàm số');
    expect(_verdict(tester, 0), {true});
    expect(_verdict(tester, 1), {false});
    expect(_verdict(tester, 2), isEmpty);
    expect(find.text('Chưa chọn Đúng hoặc Sai'), findsNWidgets(2));

    await _open(tester, db, AppRoutes.examSetQuestions(set.id));
    expect(find.text('Chưa chọn Đúng/Sai ở ý c, d'), findsOneWidget);

    await _open(tester, db, AppRoutes.questionEditor(set.id));
    await _tap(tester, _key('statementFalse2'));
    await _tap(tester, _key('statementTrue3'));
    // The next question goes on with the same type.
    await _tap(tester, _key('questionNext'));
    expect(_key('statementVerdict0'), findsOneWidget);
    await _open(tester, db, AppRoutes.examSetQuestions(set.id));
    expect(find.text('a Đúng, b Sai, c Sai, d Đúng'), findsOneWidget);
    await _kill(tester);
  });

  testWidgets('choosing only the type of a new question stores nothing; what '
      'is typed next is stored with that type', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    final set = await threeParts(tester, db);
    Future<List<QuestionWithOptions>> stored() =>
        runDb(tester, () => ExamSetRepository(db).getQuestions(set.id));
    await _open(tester, db, AppRoutes.questionEditor(set.id));
    await _chooseTrueFalse(tester);
    expect(find.text('Đang lưu…'), findsNothing);
    await _kill(tester);
    expect(await stored(), isEmpty);

    await _open(tester, db, AppRoutes.questionEditor(set.id));
    await _chooseTrueFalse(tester);
    await _type(tester, 'questionContent', 'Cho hàm số');
    await _kill(tester);
    expect((await stored()).single.question.type, QuestionType.trueFalse);

    // Once stored, changing the type alone is saved.
    await _open(tester, db, AppRoutes.questionEditor(set.id));
    await _tap(
      tester,
      find.descendant(
        of: _key('questionType'),
        matching: find.text('4 đáp án'),
      ),
    );
    await _kill(tester);
    expect((await stored()).single.question.type, QuestionType.mcq4);
  });

  testWidgets('US-56-AC2 a "4 đáp án" set offers no type and cannot pick a '
      'Đúng/Sai question; a "3 phần" set can', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    final mcq = await runDb(tester, () async {
      await QuestionBankRepository(db).addBankQuestion(
        type: QuestionType.trueFalse,
        content: 'Câu Đúng/Sai',
        options: statements
            .map((s) => OptionDraft(content: s.content))
            .toList(),
      );
      return ExamSetRepository(db).createExamSet(title: 'Đề 4 đáp án');
    });
    final three = await threeParts(tester, db);
    await _open(tester, db, AppRoutes.questionEditor(mcq.id));
    expect(_key('questionContent'), findsOneWidget);
    expect(_key('questionType'), findsNothing);

    BankQuestionCard card() => tester.widget(find.byType(BankQuestionCard));
    await _open(tester, db, AppRoutes.pickQuestions(mcq.id));
    expect(
      find.text('Bộ đề 4 đáp án không dùng được loại câu này'),
      findsOneWidget,
    );
    expect(card().onTap, isNull);

    await _open(tester, db, AppRoutes.pickQuestions(three.id));
    expect(card().onTap, isNotNull);
    await _tap(tester, find.byType(BankQuestionCard));
    await _tap(tester, find.byType(FilledButton));
    final [row] = await runDb(
      tester,
      () => ExamSetRepository(db).getQuestions(three.id),
    );
    expect(row.question.type, QuestionType.trueFalse);
    await _kill(tester);
  });

  testWidgets('narrow screen at 2.0 text: nothing cut, targets ≥ 48 dp', (
    tester,
  ) async {
    setPhone(tester, logicalSize: const Size(320, 640), textScale: 2);
    final db = openTestDatabase();
    addTearDown(db.close);
    await _open(tester, db, AppRoutes.bankQuestionNew);
    await _chooseTrueFalse(tester);
    await _type(tester, 'questionContent', 'Cho hàm số');
    await _tap(tester, _key('statementTrue0'));
    await _tap(tester, _key('bankEditorSave'));
    await settle(tester);
    expect(tester.takeException(), isNull);
    for (var i = 0; i < 4; i++) {
      expectNoClippedText(tester, within: _key('questionStatement$i'));
      expect(
        tester.getSize(_key('statementVerdict$i')).height,
        greaterThanOrEqualTo(48),
      );
    }
    expectNoClippedText(tester, within: _key('questionType'));
    await _kill(tester);
  });
}

typedef BankQuestionWithVerdicts = ({QuestionType type, QuestionDraft draft});
