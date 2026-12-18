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

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('US-15: paste a block copied from Word, fix the question '
      'without a correct answer, add every question at the end', (
    tester,
  ) async {
    final dir = await Directory.systemTemp.createTemp('bode_it');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/bode1001.sqlite');

    await pumpBodeApp(tester, databaseFile: file);
    final set = await _repo(tester)
        .createExamSet(title: 'Kiểm tra 15 phút', questionCount: 10);
    _container(tester)
        .read(appRouterProvider)
        .go(AppRoutes.examSetQuestions(set.id));
    await tester.pumpAndSettle();

    await _tap(tester, find.byTooltip('Thêm thao tác'));
    await _tap(tester, find.text('Dán nhiều câu'));

    // AC1, AC2: Word line breaks, tabs, "Câu 1:", "2)", "A)", "a.".
    await tester.enterText(
      find.byKey(const Key('pasteText')),
      'Câu 1:\tCho các mệnh đề:\r\n(1) 2 là số nguyên tố.\r\nSố mệnh đề đúng là:\r\n'
      'A)\t0\r\n*B)\t1\r\nC)\t2\r\nD)\t3\r\n'
      '2) Thủ đô của Việt Nam là\r\n'
      'a. Hà Nội\r\nb. Huế\r\nc. Đà Nẵng\r\nd. TP HCM\r\n',
    );
    await tester.pumpAndSettle();
    expect(find.text('Nội dung đã dán · 2 câu'), findsOneWidget);
    await _tap(tester, find.byKey(const Key('pasteAnalyze')));

    // AC3: question 2 has no correct answer; nothing is guessed.
    expect(find.text('Tìm thấy 2 câu'), findsOneWidget);
    expect(find.text('Chưa có đáp án đúng'), findsOneWidget);
    expect(find.text('Thêm 1 câu hợp lệ'), findsOneWidget);
    await _tap(tester, find.byKey(const Key('pasteCorrect1_0')));
    expect(find.text('Chưa có đáp án đúng'), findsNothing);

    await _tap(tester, find.byKey(const Key('pasteAdd')));
    expect(find.text('Đã thêm 2 câu'), findsOneWidget);

    final stored = await _repo(tester).getQuestions(set.id);
    expect(
      [for (final q in stored) q.question.content],
      [
        'Cho các mệnh đề:\n(1) 2 là số nguyên tố.\nSố mệnh đề đúng là:',
        'Thủ đô của Việt Nam là',
      ],
    );
    expect(stored[1].options.firstWhere((o) => o.isCorrect).content, 'Hà Nội');
  });
}
