import 'package:bode1001/app/app.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/features/question_bank/bank_question_card.dart';
import 'package:bode1001/features/question_bank/bank_question_editor_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'common/app.dart';

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(BodeApp)));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String key, String text) async {
  final field = find.byKey(Key(key));
  await tester.ensureVisible(field);
  await tester.pumpAndSettle();
  await tester.tap(field);
  await settleKeyboard(tester);
  await tester.enterText(field, text);
  await tester.pumpAndSettle();
}

Future<void> _fill(
  WidgetTester tester,
  String content,
  List<String> answers,
) async {
  await _type(tester, 'questionContent', content);
  for (final (i, a) in answers.indexed) {
    await _type(tester, 'questionOptionText$i', a);
  }
  await hideKeyboard(tester);
  await _tap(tester, find.byKey(const Key('questionCorrect1')));
}

Future<void> _clearSnackBars(WidgetTester tester) async {
  for (final m in tester.stateList<ScaffoldMessengerState>(
    find.byType(ScaffoldMessenger),
  )) {
    m.removeCurrentSnackBar();
  }
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('US-49: write bank questions in a row with the same tags, '
      'incomplete and duplicate warnings, duplicate one with its tags', (
    tester,
  ) async {
    await pumpBodeApp(tester);
    await _tap(
      tester,
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Kho câu hỏi'),
      ),
    );

    // Journey 1: "Tạo câu hỏi" opens "Câu hỏi mới"; add two tags.
    await _tap(tester, find.text('Tạo câu hỏi'));
    expect(find.text('Câu hỏi mới'), findsOneWidget);
    await _tap(tester, find.byKey(const Key('bankEditorAddTag')));
    await _tap(tester, find.text('Lớp 10'));
    await _tap(tester, find.text('Toán'));
    await _tap(tester, find.byKey(const Key('tagPickerDone')));
    expect(find.byType(InputChip), findsNWidgets(2));

    // Journey 3: D left empty is not stored.
    await _fill(tester, 'Tập nghiệm của bất phương trình 2x − 4 > 0 là:', [
      '(−∞; 2)',
      '(2; +∞)',
      '[2; +∞)',
      '',
    ]);
    await _tap(tester, find.byKey(const Key('bankEditorSave')));
    expect(find.text('Câu chưa hoàn chỉnh'), findsOneWidget);
    await _clearSnackBars(tester);

    // Journey 2: "Lưu, soạn tiếp" keeps the tags for the next question.
    await _type(tester, 'questionOptionText3', '(−∞; −2)');
    await hideKeyboard(tester);
    await _tap(tester, find.byKey(const Key('bankEditorSaveNext')));
    expect(find.text('Đã lưu vào kho'), findsOneWidget);
    await _clearSnackBars(tester);
    expect(find.text('Câu hỏi mới'), findsOneWidget);
    expect(find.byType(InputChip), findsNWidgets(2));

    // Journey 4 (US-49-AC2): the same question in other case and spacing.
    await _fill(tester, 'TẬP nghiệm của  bất phương trình 2x − 4 > 0 là: ', [
      '(−∞; 2)',
      '(2; +∞)',
      '[2; +∞)',
      '(−∞; −2)',
    ]);
    await _tap(tester, find.byKey(const Key('bankEditorSave')));
    expect(find.text('Câu này đã có trong kho'), findsOneWidget);
    await _tap(tester, find.byKey(const Key('bankDuplicateSaveAnyway')));
    expect(find.byType(BankQuestionEditorScreen), findsNothing);
    expect(find.byType(BankQuestionCard), findsNWidgets(2));
    await _clearSnackBars(tester);

    // US-49-AC3: duplicate the first card; the copy keeps both tags.
    await _tap(tester, find.byType(BankQuestionCard).first);
    expect(find.text('Sửa câu hỏi'), findsOneWidget);
    await _tap(tester, find.byKey(const Key('bankEditorMenu')));
    await _tap(tester, find.text('Nhân bản'));
    expect(find.text('Sửa câu hỏi'), findsOneWidget);
    expect(find.byType(InputChip), findsNWidgets(2));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(BankQuestionCard), findsNWidgets(3));

    final bank = _container(tester).read(questionBankRepositoryProvider);
    final all = await bank.watchBankQuestions().first;
    for (final q in all) {
      expect((await bank.getBankQuestion(q.id))!.tagIds, hasLength(2));
    }
  });
}
