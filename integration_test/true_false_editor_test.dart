import 'dart:io';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/router.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/question_draft.dart';
import 'package:bode1001/features/question_bank/bank_question_card.dart';
import 'package:bode1001/features/question_bank/bank_question_editor_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'common/app.dart';

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(BodeApp)));

Future<void> _go(WidgetTester tester, String route) async {
  _container(tester).read(appRouterProvider).go(route);
  await tester.pumpAndSettle();
}

Finder _key(String key) => find.byKey(Key(key));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await hideKeyboard(tester);
  for (final m in tester.stateList<ScaffoldMessengerState>(
    find.byType(ScaffoldMessenger),
  )) {
    m.removeCurrentSnackBar();
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String key, String text) async {
  await tester.ensureVisible(_key(key));
  await tester.pumpAndSettle();
  await tester.tap(_key(key));
  await settleKeyboard(tester);
  await tester.enterText(_key(key), text);
  await tester.pumpAndSettle();
}

Future<void> _chooseTrueFalse(WidgetTester tester) => _tap(
  tester,
  find.descendant(of: _key('questionType'), matching: find.text('Đúng/Sai')),
);

/// The app goes to the background, is closed and opened on the same data.
Future<void> _restart(WidgetTester tester, File file) async {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  await tester.pumpAndSettle();
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await pumpBodeApp(tester, databaseFile: file);
}

Set<bool> _verdict(WidgetTester tester, int i) =>
    tester.widget<SegmentedButton<bool>>(_key('statementVerdict$i')).selected;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('US-56: write a Đúng/Sai question in the bank and in a "3 phần" '
      'set, unfinished text and choices survive closing the app', (
    tester,
  ) async {
    final dir = await Directory.systemTemp.createTemp('bode_it');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/bode1001.sqlite');
    await pumpBodeApp(tester, databaseFile: file);

    // Bank, AC3: closed half way, nothing is lost and nothing is chosen for
    // the teacher.
    await _go(tester, AppRoutes.bankQuestionNew);
    await _chooseTrueFalse(tester);
    await _type(tester, 'questionContent', 'Cho hàm số y = x²');
    for (final (i, text) in ['Ý một', 'Ý hai', 'Ý ba'].indexed) {
      await _type(tester, 'questionOptionText$i', text);
    }
    await _tap(tester, _key('statementTrue0'));
    await _tap(tester, _key('statementFalse1'));
    await _restart(tester, file);
    await _go(tester, AppRoutes.bankQuestionNew);
    expect(find.text('Cho hàm số y = x²'), findsOneWidget);
    expect(find.text('Ý ba'), findsOneWidget);
    expect(_verdict(tester, 0), {true});
    expect(_verdict(tester, 1), {false});
    expect(_verdict(tester, 2), isEmpty);

    // AC1: d is empty, c and d are not chosen.
    await _tap(tester, _key('bankEditorSave'));
    expect(find.text('Còn thiếu'), findsOneWidget);
    expect(find.text('Chưa chọn Đúng hoặc Sai'), findsNWidgets(2));
    await _type(tester, 'questionOptionText3', 'Ý bốn');
    await _tap(tester, _key('statementTrue2'));
    await _tap(tester, _key('statementFalse3'));
    await _tap(tester, _key('bankEditorSave'));
    expect(find.byType(BankQuestionEditorScreen), findsNothing);
    expect(find.byType(BankQuestionCard), findsOneWidget);
    // AC4: in words.
    expect(find.textContaining('a Đúng, b Sai, c Đúng, d Sai'), findsOneWidget);

    // AC2, AC3 in a "3 phần" set.
    final sets = _container(tester).read(examSetRepositoryProvider);
    final set = await sets.createExamSet(
      title: 'Đề 3 phần',
      kind: ExamSetKind.threeParts,
      partPoints: const PartPoints(part1: 0.25, part2: 1, part3: 0.5),
      partCounts: const SheetPartCounts(
        multipleChoice: 1,
        trueFalse: 1,
        shortAnswer: 1,
      ),
    );
    await _go(tester, AppRoutes.questionEditor(set.id));
    await _chooseTrueFalse(tester);
    await _type(tester, 'questionContent', 'Đang gõ');
    await _tap(tester, _key('statementFalse1'));
    await _restart(tester, file);
    await _go(tester, AppRoutes.questionEditor(set.id));
    expect(find.text('Đang gõ'), findsOneWidget);
    expect(_verdict(tester, 1), {false});
    expect(_verdict(tester, 0), isEmpty);
    final [row] = await _container(tester)
        .read(examSetRepositoryProvider)
        .getQuestions(set.id);
    expect(row.question.type, QuestionType.trueFalse);
    expect(isQuestionComplete(row), isFalse);

    // AC2: a "4 đáp án" set does not offer the type.
    final mcq = await _container(tester)
        .read(examSetRepositoryProvider)
        .createExamSet(title: 'Đề 4 đáp án');
    // Through the list, as in the app: one editor never opens another.
    await _go(tester, AppRoutes.examSets);
    await _go(tester, AppRoutes.questionEditor(mcq.id));
    expect(_key('questionContent'), findsOneWidget);
    expect(_key('questionType'), findsNothing);
  });
}
