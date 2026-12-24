import 'dart:io';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/router.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'common/app.dart';

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(BodeApp)));

Finder _key(String key) => find.byKey(Key(key));

/// Brings [finder] on screen; the form builds only what shows.
Future<void> _reveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    final form = find
        .descendant(of: _key('examSetForm'), matching: find.byType(Scrollable))
        .first;
    tester.state<ScrollableState>(form).position.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(finder, 150, scrollable: form);
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await hideKeyboard(tester);
  for (final m in tester.stateList<ScaffoldMessengerState>(
    find.byType(ScaffoldMessenger),
  )) {
    m.removeCurrentSnackBar();
  }
  await tester.pumpAndSettle();
  await _reveal(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String key, String text) async {
  await hideKeyboard(tester);
  await _reveal(tester, _key(key));
  final field = _key(key).evaluate().single.widget is TextField
      ? _key(key)
      : find.descendant(of: _key(key), matching: find.byType(TextField));
  await tester.tap(field);
  await settleKeyboard(tester);
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

const _statements = [
  OptionDraft(content: 'Ý a', isCorrect: true),
  OptionDraft(content: 'Ý b'),
  OptionDraft(content: 'Ý c', isCorrect: true),
  OptionDraft(content: 'Ý d'),
];

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('US-58: make a "3 phần" set, write one question in each part, '
      'add one from the bank, and find it all after closing the app', (
    tester,
  ) async {
    final dir = await Directory.systemTemp.createTemp('bode_it');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/bode1001.sqlite');
    await pumpBodeApp(tester, databaseFile: file);
    await _container(tester)
        .read(questionBankRepositoryProvider)
        .addBankQuestion(
          type: QuestionType.trueFalse,
          content: 'Câu trong kho',
          options: _statements,
        );

    // Journeys 1–2.
    _container(tester).read(appRouterProvider).go(AppRoutes.examSetNew);
    await tester.pumpAndSettle();
    await _type(tester, 'examSetTitleField', 'Thi thử');
    await _tap(tester, _key('examSetSubjectField'));
    await tester.tap(find.text('Toán').last);
    await tester.pumpAndSettle();
    await _tap(
      tester,
      find.descendant(of: _key('examSetKind'), matching: find.text('3 phần')),
    );
    await _reveal(tester, _key('examSetPartsTotal'));
    expect(
      tester.widget<Text>(_key('examSetPartsTotal')).data,
      allOf(contains('22'), contains('10')),
    );
    await _type(tester, 'examPartCount.multipleChoice', '1');
    await _type(tester, 'examPartCount.trueFalse', '2');
    await _type(tester, 'examPartCount.shortAnswer', '1');
    await _tap(tester, _key('examSetSave'));

    // The editor goes through the parts.
    expect(find.textContaining('Phần I ·'), findsOneWidget);
    await _type(tester, 'questionContent', 'Câu phần I');
    await _tap(tester, find.textContaining('Câu tiếp'));
    expect(find.textContaining('Phần II ·'), findsOneWidget);
    expect(find.text('Câu 1/2'), findsOneWidget);
    await _type(tester, 'questionContent', 'Câu phần II');
    await _tap(tester, _key('statementTrue0'));
    await pumpBodeApp(tester, databaseFile: file);

    final sets = _container(tester).read(examSetRepositoryProvider);
    final [set] = await sets.watchExamSets().first;
    expect(set.kind, ExamSetKind.threeParts);
    expect(set.partCounts.toString(), '1/2/1');
    expect(set.maxScore, 2.75);

    // Journeys 3–4.
    _container(tester)
        .read(appRouterProvider)
        .go(AppRoutes.examSetQuestions(set.id));
    await tester.pumpAndSettle();
    expect(find.text('Phần I · 4 đáp án'), findsOneWidget);
    expect(find.text('Phần II · Đúng/Sai'), findsOneWidget);
    expect(_key('partAdd.multipleChoice'), findsNothing);
    await _tap(tester, _key('partAdd.trueFalse'));
    await _tap(tester, find.textContaining('kho').last);
    await _tap(tester, find.text('Câu trong kho'));
    await _tap(tester, find.byType(FilledButton).last);
    final rows = await sets.getQuestions(set.id);
    expect(rows.map((q) => q.question.content), [
      'Câu phần I',
      'Câu phần II',
      'Câu trong kho',
    ]);
    expect(rows[1].question.type, QuestionType.trueFalse);
  });
}
