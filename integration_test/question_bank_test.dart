import 'dart:io';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/features/question_bank/bank_question_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'common/app.dart';

const _options = [
  OptionDraft(content: 'A'),
  OptionDraft(content: 'B', isCorrect: true),
  OptionDraft(content: 'C'),
  OptionDraft(content: 'D'),
];

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(BodeApp)));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _openBank(WidgetTester tester) => _tap(
  tester,
  find.descendant(
    of: find.byType(NavigationBar),
    matching: find.text('Kho câu hỏi'),
  ),
);

String _count(WidgetTester tester) => tester
    .widget<Text>(find.byKey(const Key('bankCount')))
    .textSpan!
    .toPlainText();

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('US-48: empty bank, search without marks, filter and group, '
      'choice kept after reopening, delete keeps the exam set copy', (
    tester,
  ) async {
    final dir = await Directory.systemTemp.createTemp('bode_bank');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/bode1001.sqlite');
    await pumpBodeApp(tester, databaseFile: file);

    // Journey 1: the fourth tab starts empty.
    await _openBank(tester);
    expect(find.text('Kho câu hỏi đang trống'), findsOneWidget);
    expect(find.text('Tạo câu hỏi'), findsOneWidget);
    expect(find.text('Lưu từ bộ đề có sẵn'), findsOneWidget);

    final container = _container(tester);
    final groups = await container
        .read(tagRepositoryProvider)
        .watchTagGroups()
        .first;
    String tag(String group, String name) => groups
        .firstWhere((g) => g.group.name == group)
        .tags
        .firstWhere((t) => t.name == name)
        .id;
    final bank = container.read(questionBankRepositoryProvider);
    final bpt = await bank.addBankQuestion(
      content: 'Tập nghiệm của bất phương trình 2x − 4 > 0 là',
      options: _options,
      tagIds: {
        tag('Khối lớp', 'Lớp 10'),
        tag('Môn học', 'Toán'),
        tag('Mức độ', 'Nhận biết'),
      },
    );
    await bank.addBankQuestion(
      content: 'Cho tập A = {1; 2; 3}. Số tập con của A là',
      options: _options,
      tagIds: {
        tag('Khối lớp', 'Lớp 10'),
        tag('Môn học', 'Toán'),
        tag('Mức độ', 'Thông hiểu'),
      },
    );
    await bank.addBankQuestion(
      content: 'Đơn vị của lực là',
      options: _options,
      tagIds: {tag('Khối lớp', 'Lớp 10'), tag('Môn học', 'Vật lý')},
    );
    final set = await container
        .read(examSetRepositoryProvider)
        .createExamSet(title: 'Đề dùng kho');
    await bank.copyToExamSet(bpt.id, set.id);
    await tester.pumpAndSettle();
    expect(_count(tester), '3 câu');
    expect(find.text('Đáp án B · dùng trong 1 bộ đề'), findsOneWidget);

    // Journey 6 (US-48-AC1): search without marks.
    await tester.enterText(
      find.byKey(const Key('bankSearch')),
      'bat phuong trinh',
    );
    await tester.pumpAndSettle();
    expect(find.byType(BankQuestionCard), findsOneWidget);
    await tester.enterText(find.byKey(const Key('bankSearch')), '');
    await tester.pumpAndSettle();

    // Journey 3: filter Lớp 10 + Toán, group by Mức độ.
    await _tap(tester, find.byKey(const Key('bankFilterChip')));
    await _tap(tester, find.widgetWithText(FilterChip, 'Lớp 10'));
    await _tap(tester, find.widgetWithText(FilterChip, 'Toán'));
    await _tap(tester, find.widgetWithText(ChoiceChip, 'Mức độ'));
    expect(find.text('Xem 2 câu'), findsOneWidget);
    await _tap(tester, find.byKey(const Key('bankFilterApply')));
    expect(_count(tester), '2 / 3 câu');
    expect(find.byType(BankSectionHeader), findsNWidgets(2));

    // US-48-AC3: close and reopen the app on the same file.
    await pumpBodeApp(tester, databaseFile: file);
    await _openBank(tester);
    expect(_count(tester), '2 / 3 câu');
    expect(find.text('Nhóm: Mức độ'), findsOneWidget);

    // Journey 5: removing "Lớp 10" keeps only Toán.
    await _tap(tester, find.byTooltip('Bỏ tag Lớp 10'));
    expect(_count(tester), '2 / 3 câu');
    await _tap(tester, find.byTooltip('Bỏ tag Toán'));
    expect(_count(tester), '3 câu');

    // Journey 8, US-48-AC4: delete the used question; the exam set keeps it.
    await tester.longPress(
      find.text('Tập nghiệm của bất phương trình 2x − 4 > 0 là'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Đã chọn 1 câu'), findsOneWidget);
    await _tap(tester, find.byKey(const Key('bankDeleteSelected')));
    await _tap(tester, find.widgetWithText(FilledButton, 'Xoá'));
    expect(find.byType(BankQuestionCard), findsNWidgets(2));
    final copies = await _container(tester)
        .read(examSetRepositoryProvider)
        .watchQuestions(set.id)
        .first;
    expect(copies.single.question.content, bpt.content);
    expect(copies.single.question.sourceBankId, bpt.id);
  });
}
