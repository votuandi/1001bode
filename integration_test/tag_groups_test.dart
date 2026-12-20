import 'package:bode1001/app/app.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/repositories/tag_repository.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

import 'common/app.dart';

TagRepository _repo(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(BodeApp)))
        .read(tagRepositoryProvider);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  // The device's real keyboard, opened by the previous enterText, may still
  // be resizing the layout; aim only once it has stopped.
  await settleKeyboard(tester);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<List<String>> _groupNames(WidgetTester tester) async => [
  for (final g in await _repo(tester).watchTagGroups().first) g.group.name,
];

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('US-46: create a group, add a tag, delete a tag with its '
      'count, reorder groups', (tester) async {
    await pumpBodeApp(tester);

    // Journey 1: Cài đặt › Nhóm tag và tag shows the 3 suggested groups.
    await tester.tap(find.text('Cài đặt'));
    await tester.pumpAndSettle();
    await _tap(tester, find.byKey(const Key('settingsTagGroups')));
    expect(find.text('Khối lớp'), findsOneWidget);
    expect(find.text('Môn học'), findsOneWidget);

    // Journey 2–4: a new group with six tags goes last.
    await _tap(tester, find.byKey(const Key('tagGroupNewButton')));
    await tester.enterText(
      find.byKey(const Key('tagGroupNameField')),
      'Chương · Toán 10',
    );
    await _tap(tester, find.byKey(const Key('tagColor-purple')));
    await _tap(tester, find.text('Nhiều tag'));
    for (var i = 0; i < 6; i++) {
      await _tap(tester, find.byKey(const Key('tagAddRow')));
      await tester.enterText(
        find.byKey(Key('tagRowName-$i')),
        'Chương ${i + 1}',
      );
      await tester.pumpAndSettle();
    }
    await _tap(tester, find.byKey(const Key('tagGroupSave')));
    expect(await _groupNames(tester), [
      'Khối lớp',
      'Môn học',
      'Mức độ',
      'Chương · Toán 10',
    ]);

    // AC1: a repeated tag name is refused in the "+ Tag mới" dialog.
    final groups = await _repo(tester).watchTagGroups().first;
    final level = groups.firstWhere((g) => g.group.name == 'Mức độ').group;
    await _tap(tester, find.byKey(Key('tagGroupAddTag-${level.id}')));
    await tester.enterText(find.byKey(const Key('newTagName')), 'THÔNG HIỂU');
    await _tap(tester, find.byKey(const Key('newTagSave')));
    expect(find.text('Nhóm đã có tag tên này'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('newTagName')), 'Sáng tạo');
    await _tap(tester, find.byKey(const Key('newTagSave')));
    expect(find.text('Sáng tạo'), findsOneWidget);

    // AC4: deleting a tag says how many questions and exam sets lose it.
    await _tap(tester, find.byTooltip('Sửa nhóm Mức độ'));
    await _tap(tester, find.byTooltip('Xoá tag Thông hiểu'));
    expect(find.text('Xoá tag Thông hiểu?'), findsOneWidget);
    expect(find.textContaining('0 câu hỏi, 0 bộ đề'), findsOneWidget);
    await _tap(tester, find.widgetWithText(FilledButton, 'Xoá'));
    expect(find.byTooltip('Xoá tag Thông hiểu'), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Thông hiểu'), findsNothing);

    // AC3: long-press and drag "Môn học" above "Khối lớp".
    await tester.scrollUntilVisible(
      find.text('Khối lớp'),
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    final from = tester.getCenter(find.text('Môn học'));
    final to = tester.getTopLeft(find.text('Khối lớp'));
    final gesture = await tester.startGesture(from);
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 200));
    const steps = 12;
    final delta = Offset(0, (to.dy - 30 - from.dy) / steps);
    for (var i = 0; i < steps; i++) {
      await gesture.moveBy(delta);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await tester.pumpAndSettle();
    expect((await _groupNames(tester)).first, 'Môn học');
  });
}
