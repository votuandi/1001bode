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

Finder _card(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(ExamSetCard));

Future<void> _pickAction(
  WidgetTester tester,
  String title,
  String action,
) async {
  final more = find.descendant(
    of: _card(title),
    matching: find.byTooltip('Thêm thao tác'),
  );
  await tester.ensureVisible(more);
  await tester.pumpAndSettle();
  await tester.tap(more);
  await tester.pumpAndSettle();
  await tester.tap(find.text(action));
  await tester.pumpAndSettle();
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('US-09: duplicate, delete with undo, and the list follows '
      'data changes', (tester) async {
    await pumpBodeApp(tester);
    expect(find.text('Chưa có bộ đề nào'), findsOneWidget);
    expect(find.text('Tạo bộ đề đầu tiên'), findsOneWidget);

    await tester.tap(find.byTooltip('Menu dev'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tạo dữ liệu mẫu'));
    await tester.pumpAndSettle();
    const locked = 'Giữa kỳ I – Vật lý 11';
    expect(find.text(locked), findsOneWidget);

    // AC1: a change made outside this screen shows up.
    final repo = _repo(tester);
    await repo.createExamSet(title: 'Tạo ở màn khác');
    await tester.pumpAndSettle();
    expect(find.text('Tạo ở màn khác'), findsOneWidget);

    await _pickAction(tester, locked, 'Nhân bản');
    expect(find.text('$locked (bản sao)'), findsOneWidget);

    // AC2: delete, then undo within 5 s.
    final before = await repo.watchExamSetSummaries().first;
    await _pickAction(tester, locked, 'Xoá bộ đề');
    await tester.tap(find.widgetWithText(FilledButton, 'Xoá'));
    await tester.pumpAndSettle();
    expect(find.text(locked), findsNothing);
    await tester.tap(find.text('Hoàn tác'));
    await tester.pumpAndSettle();
    expect(find.text(locked), findsOneWidget);
    final after = await repo.watchExamSetSummaries().first;
    String row(e) =>
        '${e.examSet.id} ${e.questionTotal} ${e.variantTotal} '
        '${e.submissionTotal}';
    expect(after.map(row).toSet(), before.map(row).toSet());
  });

  testWidgets('US-52 tag a locked exam and filter C01', (tester) async {
    await pumpBodeApp(tester);
    Future<void> tap(Finder f) async {
      await tester.ensureVisible(f);
      await tester.pump();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    await tap(find.byTooltip('Menu dev'));
    await tap(find.text('Tạo dữ liệu mẫu'));
    const title = 'Giữa kỳ I – Vật lý 11';
    await _pickAction(tester, title, 'Gắn tag');
    await tap(find.widgetWithText(FilterChip, 'Lớp 6'));
    await tap(find.byKey(const Key('tagPickerDone')));
    expect(
      find.descendant(of: _card(title), matching: find.text('Lớp 6')),
      findsOneWidget,
    );
    await tap(find.byKey(const Key('bankFilterChip')));
    await tap(find.widgetWithText(ChoiceChip, 'Khối lớp'));
    await tap(find.byKey(const Key('bankFilterApply')));
    expect(
      find.descendant(of: _card(title), matching: find.text('Lớp 6')),
      findsNothing,
    );
    expect(find.text('Lớp 6'), findsOneWidget);
    await tap(find.text('Chấm bài'));
    await tap(find.byKey(const Key('bankFilterChip')));
    await tap(find.widgetWithText(FilterChip, 'Lớp 7'));
    await tap(find.byKey(const Key('bankFilterApply')));
    expect(find.text(title), findsNothing);
    await tap(find.byTooltip('Bỏ tag Lớp 7'));
    expect(find.text(title), findsOneWidget);
  });

  testWidgets('US-09-AC3 scrolling 200 exam sets', (tester) async {
    await pumpBodeApp(tester);
    final repo = _repo(tester);
    for (var i = 0; i < 200; i++) {
      await repo.createExamSet(
        title: 'Bộ đề số ${i + 1}',
        subject: 'Toán',
        grade: 10,
        questionCount: 40,
      );
    }
    await tester.pumpAndSettle();
    expect(find.text('Tất cả 200'), findsOneWidget);

    // AC3 is checked by behaviour: the list builds lazily and scrolls through
    // 200 sets without a framework error. Frame timings on an emulator are not
    // performance evidence; smoothness is checked on a real device with a
    // profile build. watchPerformance is not used because, under
    // `flutter test` with DDS, the app cannot reach the host's VM service URI.
    final list = find.byKey(const Key('examSetList'));
    for (var i = 0; i < 8; i++) {
      await tester.fling(list, const Offset(0, -1500), 3000);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.widgetList(find.byType(ExamSetCard)).length, lessThan(20));
    }
    final last = (await repo.watchExamSetSummaries().first).last;
    final lastTitle = find.text(last.examSet.title);
    await tester.scrollUntilVisible(
      lastTitle,
      1500,
      scrollable: find.descendant(of: list, matching: find.byType(Scrollable)),
    );
    expect(lastTitle, findsOneWidget);
    expect(tester.widgetList(find.byType(ExamSetCard)).length, lessThan(20));
  });
}
