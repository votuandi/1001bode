import 'dart:io';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/router.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'common/app.dart';

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(BodeApp)));

ExamSetRepository _repo(WidgetTester tester) =>
    _container(tester).read(examSetRepositoryProvider);

Future<void> _openEditor(
  WidgetTester tester,
  String id, {
  int index = 0,
}) async {
  _container(tester)
      .read(appRouterProvider)
      .push(AppRoutes.questionEditor(id, index: index));
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String key, String text) async {
  final field = find.byKey(Key(key));
  await tester.ensureVisible(field);
  await tester.pumpAndSettle();
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('US-11: write questions one by one, autosaved, incomplete ones '
      'marked, text kept after the app closes', (tester) async {
    final dir = await Directory.systemTemp.createTemp('bode_it');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/bode1001.sqlite');

    await pumpBodeApp(tester, databaseFile: file);
    final set = await _repo(tester).createExamSet(
      title: 'Kiểm tra 15 phút – Chương 1',
      subject: 'Toán',
      questionCount: 20,
    );
    await _openEditor(tester, set.id);
    expect(find.text('Câu 1/20'), findsOneWidget);

    // Journey 2–4, AC1, AC4.
    await _type(tester, 'questionContent', 'Tập nghiệm của\n2x − 4 > 0 là:');
    for (final (i, text) in [
      '(−∞; 2)',
      '(2; +∞)',
      '[2; +∞)',
      '(2; +∞)',
    ].indexed) {
      await _type(tester, 'questionOptionText$i', text);
    }
    expect(find.text('Đáp án D trùng với B'), findsOneWidget); // journey 7
    await _type(tester, 'questionOptionText3', '(−∞; −2)');
    await _tap(tester, 'questionCorrect2');
    await _tap(tester, 'questionCorrect1');
    expect(find.text('Đáp án đúng'), findsOneWidget);
    await _tap(tester, 'questionNext');
    expect(find.text('Câu 2/20'), findsOneWidget);
    var [first] = await _repo(tester).getQuestions(set.id);
    expect(first.question.content, 'Tập nghiệm của\n2x − 4 > 0 là:');
    expect(first.options.map((o) => o.isCorrect), [false, true, false, false]);

    // Journey 5–6, AC3.
    await _type(tester, 'questionContent', 'Chỉ có nội dung');
    await _tap(tester, 'questionNext');
    expect(find.text('Câu 3/20'), findsOneWidget);
    await tester.tap(find.byKey(const Key('questionProgress1')));
    await tester.pumpAndSettle();
    expect(find.text('Câu 2/20'), findsOneWidget);
    expect(find.text('Còn thiếu'), findsNWidgets(4));
    expect(find.text('Chưa chọn đáp án đúng'), findsOneWidget);

    // Journey 8, AC2: the app goes away right after typing.
    await _type(tester, 'questionContent', 'Đang gõ câu 2');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pumpAndSettle();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await pumpBodeApp(tester, databaseFile: file);
    await _openEditor(tester, set.id, index: 1);
    expect(find.text('Đang gõ câu 2'), findsOneWidget);
    [first] = (await _repo(tester).getQuestions(set.id)).take(1).toList();
    expect(first.options.where((o) => o.isCorrect), hasLength(1));
  });
}
