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

Future<void> _chooseShortAnswer(WidgetTester tester) => _tap(
  tester,
  find.descendant(
    of: _key('questionType'),
    matching: find.text('Trả lời ngắn'),
  ),
);

/// The app goes to the background, is closed and opened on the same data.
Future<void> _restart(WidgetTester tester, File file) async {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  await tester.pumpAndSettle();
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await pumpBodeApp(tester, databaseFile: file);
}

String _text(WidgetTester tester, String key) =>
    tester.widget<TextField>(_key(key)).controller!.text;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('US-57: write a short answer in the bank and in a "3 phần" set, '
      'what is typed survives closing the app', (tester) async {
    final dir = await Directory.systemTemp.createTemp('bode_it');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/bode1001.sqlite');
    await pumpBodeApp(tester, databaseFile: file);

    // AC1, AC4 in the bank: an answer that does not fit the sheet is told at
    // the field, not saved, and still there after a restart.
    await _go(tester, AppRoutes.bankQuestionNew);
    await _chooseShortAnswer(tester);
    await _type(tester, 'questionContent', 'Tính 1 : 2');
    await _type(tester, 'shortAnswer0', '1,2,3');
    expect(find.textContaining('Đáp số tối đa 4 ký tự'), findsOneWidget);
    await _tap(tester, _key('bankEditorSave'));
    expect(find.byType(BankQuestionEditorScreen), findsOneWidget);
    await _restart(tester, file);
    await _go(tester, AppRoutes.bankQuestionNew);
    expect(find.text('Tính 1 : 2'), findsOneWidget);
    expect(_text(tester, 'shortAnswer0'), '1,2,3');

    // AC2, AC3: a comma for the point; 0,50 only once it is tapped.
    await _type(tester, 'shortAnswer0', '0.5');
    expect(_text(tester, 'shortAnswer0'), '0,5');
    expect(_key('shortAnswer1'), findsNothing);
    await _tap(tester, _key('shortAnswerSuggestion-0,50'));
    await _tap(tester, _key('bankEditorSave'));
    expect(find.byType(BankQuestionEditorScreen), findsNothing);
    expect(find.textContaining('Đáp số: 0,5 hoặc 0,50'), findsOneWidget);
    await _tap(tester, find.byType(BankQuestionCard));
    expect(_text(tester, 'shortAnswer0'), '0,5');
    expect(_text(tester, 'shortAnswer1'), '0,50');

    // AC4 in a "3 phần" set.
    final set = await _container(tester)
        .read(examSetRepositoryProvider)
        .createExamSet(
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
    await _chooseShortAnswer(tester);
    await _type(tester, 'questionContent', 'Đang gõ');
    await _type(tester, 'shortAnswer0', '12345');
    await _restart(tester, file);
    await _go(tester, AppRoutes.questionEditor(set.id));
    expect(find.text('Đang gõ'), findsOneWidget);
    expect(_text(tester, 'shortAnswer0'), '12345');
    final [row] = await _container(tester)
        .read(examSetRepositoryProvider)
        .getQuestions(set.id);
    expect(row.question.type, QuestionType.shortAnswer);
    expect(row.question.shortAnswers, isEmpty);
    expect(isQuestionComplete(row), isFalse);
    await _type(tester, 'shortAnswer0', '-1.5');
    await _go(tester, AppRoutes.examSetQuestions(set.id));
    expect(find.text('Đáp số: -1,5'), findsOneWidget);
  });
}
