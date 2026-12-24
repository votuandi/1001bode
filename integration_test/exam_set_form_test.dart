import 'package:bode1001/app/app.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/features/exam_set/exam_set_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'common/app.dart';

ExamSetRepository _repo(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(BodeApp)))
        .read(examSetRepositoryProvider);

Finder _field(String key) =>
    find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextField));

/// Scrolls the form until the field is built and on screen. The form is a
/// lazy list, so with the soft keyboard up a field far from the current
/// position may not exist yet; start from the top and scroll down to it.
Future<void> _reveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    final scrollable = find
        .descendant(
          of: find.byKey(const Key('examSetForm')),
          matching: find.byType(Scrollable),
        )
        .first;
    tester.state<ScrollableState>(scrollable).position.jumpTo(0);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(finder, 200, scrollable: scrollable);
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Future<void> _enter(WidgetTester tester, String key, String text) async {
  // A keyboard still moving can push the field out of the lazy list between
  // finding it and typing.
  await hideKeyboard(tester);
  await _reveal(tester, _field(key));
  await tester.tap(_field(key));
  await settleKeyboard(tester);
  await tester.enterText(_field(key), text);
  await tester.pumpAndSettle();
}

Future<void> _save(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('examSetSave')));
  await tester.pumpAndSettle();
}

Future<void> _edit(WidgetTester tester, String title) async {
  final more = find.descendant(
    of: find.ancestor(of: find.text(title), matching: find.byType(ExamSetCard)),
    matching: find.byTooltip('Thêm thao tác'),
  );
  await tester.ensureVisible(more);
  await tester.pumpAndSettle();
  await tester.tap(more);
  await tester.pumpAndSettle();
  await tester.tap(find.text('Sửa thông tin'));
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('US-10: create a set, edit it, trim questions, rescore a '
      'locked set and confirm leaving unsaved changes', (tester) async {
    await pumpBodeApp(tester);

    // Journey 1–4: new set with checks, then on to its questions.
    await tester.tap(find.text('Tạo bộ đề đầu tiên'));
    await tester.pumpAndSettle();
    expect(find.text('Bộ đề mới'), findsOneWidget);
    await _save(tester);
    expect(find.text('Vui lòng nhập tên bài kiểm tra'), findsOneWidget);
    await _enter(tester, 'examSetQuestionCountField', '70');
    expect(find.text('Tối đa 60 câu'), findsOneWidget); // AC1
    await _enter(tester, 'examSetTitleField', 'Kiểm tra 15 phút – Chương 1');
    await tester.tap(find.byKey(const Key('examSetSubjectField')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Toán').last);
    await tester.pumpAndSettle();
    await _enter(tester, 'examSetDurationField', '15');
    await _enter(tester, 'examSetQuestionCountField', '20');
    expect(find.text('0,5 điểm mỗi câu'), findsOneWidget); // AC2
    await _save(tester);
    expect(find.text('Câu 1/20'), findsOneWidget); // US-11 editor
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // Journey 5 and AC3: rename and trim the questions written past the count.
    const title = 'Kiểm tra 15 phút – Chương 1';
    final repo = _repo(tester);
    final [set] = await repo.watchExamSets().first;
    await repo.saveExamSetInfo(set.copyWith(questionCount: 4));
    for (var i = 1; i <= 4; i++) {
      await repo.addQuestion(set.id, content: 'Câu $i', options: const []);
    }
    await tester.pumpAndSettle();
    await _edit(tester, title);
    await _enter(tester, 'examSetTitleField', 'Chương 1 – sửa');
    await _enter(tester, 'examSetQuestionCountField', '2');
    await _save(tester);
    expect(find.text('Xoá 2 câu ở cuối?'), findsOneWidget);
    await tester.tap(find.text('Xoá câu thừa'));
    await tester.pumpAndSettle();
    expect(find.text('Chương 1 – sửa'), findsOneWidget);
    expect((await repo.watchQuestions(set.id).first).length, 2);

    // AC4: unsaved changes ask before leaving.
    await _edit(tester, 'Chương 1 – sửa');
    await _enter(tester, 'examSetTitleField', 'Không lưu');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Bỏ thay đổi?'), findsOneWidget);
    await tester.tap(find.text('Bỏ thay đổi'));
    await tester.pumpAndSettle();
    expect(find.text('Chương 1 – sửa'), findsOneWidget);
    expect(find.text('Không lưu'), findsNothing);

    // Journey 6: a locked sample set with graded sheets.
    await tester.tap(find.byTooltip('Menu dev'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tạo dữ liệu mẫu'));
    await tester.pumpAndSettle();
    // The "sample data created" snackbar floats above the soft keyboard and
    // would cover the save bar while it lasts; a user would wait it out.
    ScaffoldMessenger.of(tester.element(find.byType(ExamSetCard).first))
        .removeCurrentSnackBar();
    await tester.pumpAndSettle();
    const locked = 'Giữa kỳ I – Vật lý 11';
    await _edit(tester, locked);
    expect(find.text('Bộ đề đã trộn, không đổi được số câu'), findsOneWidget);
    await _enter(tester, 'examSetMaxScoreField', '5');
    await _save(tester);
    expect(find.textContaining('Tính lại điểm'), findsOneWidget);
    await tester.tap(find.text('Đồng ý'));
    await tester.pumpAndSettle();
    expect(find.text(locked), findsOneWidget);
  });
}
