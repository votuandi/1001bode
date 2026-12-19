import 'package:bode1001/app/app.dart';
import 'package:bode1001/core/links/external_links.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/question_bank_repository.dart';
import 'package:bode1001/data/repositories/tag_repository.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/tag.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/layout_checks.dart';
import '../../support/test_database.dart';

const _options = [
  OptionDraft(content: 'A', isCorrect: true),
  OptionDraft(content: 'B'),
  OptionDraft(content: 'C'),
  OptionDraft(content: 'D'),
];

const _info = (version: '1.2.3', packageName: 'vn.bode1001.test', ios: false);

Future<void> _pumpApp(WidgetTester tester, AppDatabase db) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        appInfoProvider.overrideWith((ref) async => _info),
      ],
      child: const BodeApp(),
    ),
  );
  await settle(tester);
}

/// Cài đặt › Nhóm tag và tag.
Future<void> _openTagGroups(WidgetTester tester) async {
  await tester.tap(find.text('Cài đặt'));
  await settle(tester);
  await tester.tap(find.byKey(const Key('settingsTagGroups')));
  await settle(tester);
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await settle(tester);
}

Future<Map<String, TagGroupWithTags>> _groups(
  WidgetTester tester,
  AppDatabase db,
) => runDb(
  tester,
  () async => {
    for (final g in await TagRepository(db).watchTagGroups().first)
      g.group.name: g,
  },
);

String _tagId(Map<String, TagGroupWithTags> groups, String group, String tag) =>
    groups[group]!.tags.firstWhere((t) => t.name == tag).id;

void main() {
  setUpAll(loadAppFonts);

  for (final (size, scale) in [
    (const Size(390, 844), 1.0),
    (const Size(320, 640), 2.0),
  ]) {
    testWidgets('K07 lists the suggested groups from Cài đặt '
        '(${size.width.toInt()} dp, $scale×)', (tester) async {
      setPhone(tester, logicalSize: size, textScale: scale);
      final db = openTestDatabase();
      addTearDown(db.close);
      await _pumpApp(tester, db);
      await tester.tap(find.text('Cài đặt'));
      await settle(tester);
      expect(
        tester
            .widget<Text>(find.byKey(const Key('settingsTagGroups-value')))
            .data,
        '3 nhóm',
      );
      await tester.tap(find.byKey(const Key('settingsTagGroups')));
      await settle(tester);

      expect(find.text('Nhóm tag và tag'), findsWidgets);
      expect(find.text('Khối lớp'), findsOneWidget);
      expect(find.text('Chọn 1 tag · 7 tag'), findsOneWidget);
      expect(find.text('Lớp 12'), findsOneWidget);
      expectNoClippedText(tester);
      await tester.scrollUntilVisible(
        find.text('Vận dụng cao'),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Chọn nhiều · 6 tag'), findsOneWidget);
      expectNoClippedText(tester);

      final edit = find.byTooltip('Sửa nhóm Mức độ');
      await _tap(tester, edit);
      expect(find.text('Sửa nhóm tag'), findsOneWidget);
      expectNoClippedText(tester);
    });
  }

  testWidgets('a new group with a colour, "Nhiều tag" and six tags goes '
      'last', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    await _pumpApp(tester, db);
    await _openTagGroups(tester);

    await tester.tap(find.byKey(const Key('tagGroupNewButton')));
    await settle(tester);
    expect(find.text('Nhóm tag mới'), findsWidgets);
    await tester.enterText(
      find.byKey(const Key('tagGroupNameField')),
      'Chương · Toán 10',
    );
    await _tap(tester, find.byKey(const Key('tagColor-purple')));
    await _tap(tester, find.text('Nhiều tag'));
    for (var i = 1; i <= 6; i++) {
      await _tap(tester, find.byKey(const Key('tagAddRow')));
      await tester.enterText(
        find.byKey(Key('tagRowName-${i - 1}')),
        'Chương $i',
      );
      await tester.pump();
    }
    // A blank extra row is dropped on save.
    await _tap(tester, find.byKey(const Key('tagAddRow')));
    expect(find.text('Tag trong nhóm · 7'), findsOneWidget);
    await _tap(tester, find.byKey(const Key('tagGroupSave')));

    expect(find.text('Sửa nhóm tag'), findsNothing);
    final groups = await _groups(tester, db);
    expect(groups.keys.last, 'Chương · Toán 10');
    final saved = groups['Chương · Toán 10']!;
    expect(saved.group.color, TagColor.purple);
    expect(saved.group.singleSelect, isFalse);
    expect(saved.tags.map((t) => t.name), [
      for (var i = 1; i <= 6; i++) 'Chương $i',
    ]);
    await tester.scrollUntilVisible(
      find.text('Chương 6'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Chọn nhiều · 6 tag'), findsNWidgets(2));
  });

  testWidgets('US-46-AC1 the form refuses taken names, case ignored', (
    tester,
  ) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    await _pumpApp(tester, db);
    await _openTagGroups(tester);

    await tester.tap(find.byKey(const Key('tagGroupNewButton')));
    await settle(tester);
    await tester.enterText(
      find.byKey(const Key('tagGroupNameField')),
      ' môn HỌC',
    );
    for (final name in ['Chương 1', 'chương 1']) {
      await _tap(tester, find.byKey(const Key('tagAddRow')));
      final index = name == 'Chương 1' ? 0 : 1;
      await tester.enterText(find.byKey(Key('tagRowName-$index')), name);
    }
    await _tap(tester, find.byKey(const Key('tagGroupSave')));
    expect(find.text('Đã có nhóm tên này'), findsOneWidget);
    expect(find.text('Nhóm đã có tag tên này'), findsOneWidget);
    expect((await _groups(tester, db)).length, 3);
  });

  testWidgets('"+ Tag mới" on a card adds the tag at once; a repeated name '
      'is refused', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    await _pumpApp(tester, db);
    await _openTagGroups(tester);
    final level = (await _groups(tester, db))['Mức độ']!.group;

    await _tap(tester, find.byKey(Key('tagGroupAddTag-${level.id}')));
    expect(find.text('Tag mới trong Mức độ'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('newTagName')), 'vận dụng CAO');
    await _tap(tester, find.byKey(const Key('newTagSave')));
    expect(find.text('Nhóm đã có tag tên này'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('newTagName')), 'Sáng tạo');
    await _tap(tester, find.byKey(const Key('newTagSave')));
    expect(find.text('Tag mới trong Mức độ'), findsNothing);
    expect(find.text('Sáng tạo'), findsOneWidget);
    expect((await _groups(tester, db))['Mức độ']!.tags.last.name, 'Sáng tạo');
  });

  testWidgets('US-46-AC2 no 21st group', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    await runDb(tester, () async {
      final repo = TagRepository(db);
      for (var i = 4; i <= maxTagGroups; i++) {
        await repo.createGroup(name: 'Nhóm $i');
      }
    });
    await _pumpApp(tester, db);
    await _openTagGroups(tester);

    await tester.tap(find.byKey(const Key('tagGroupNewButton')));
    await settle(tester);
    expect(find.text('Sửa nhóm tag'), findsNothing);
    expect(
      find.text('Đã đủ 20 nhóm tag. Xoá bớt nhóm không dùng để thêm nhóm mới.'),
      findsOneWidget,
    );
  });

  testWidgets('US-46-AC3 dragging a group card saves the order', (
    tester,
  ) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    await _pumpApp(tester, db);
    await _openTagGroups(tester);

    final from = tester.getCenter(find.text('Mức độ'));
    final to = tester.getTopLeft(find.text('Khối lớp'));
    final gesture = await tester.startGesture(from);
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 100));
    const steps = 10;
    final delta = Offset(0, (to.dy - 30 - from.dy) / steps);
    for (var i = 0; i < steps; i++) {
      await gesture.moveBy(delta);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await settle(tester);

    expect((await _groups(tester, db)).keys, ['Mức độ', 'Khối lớp', 'Môn học']);
  });

  testWidgets('US-46-AC3 dragging a tag row and saving keeps the order', (
    tester,
  ) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    await _pumpApp(tester, db);
    await _openTagGroups(tester);
    await _tap(tester, find.byTooltip('Sửa nhóm Mức độ'));

    final handle = find.byTooltip('Kéo Vận dụng cao');
    final target = tester.getCenter(find.byTooltip('Kéo Nhận biết'));
    final from = tester.getCenter(handle);
    final gesture = await tester.startGesture(from);
    await tester.pump(const Duration(milliseconds: 50));
    const steps = 10;
    final delta = Offset(0, (target.dy - 20 - from.dy) / steps);
    for (var i = 0; i < steps; i++) {
      await gesture.moveBy(delta);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await gesture.up();
    await settle(tester);
    await _tap(tester, find.byKey(const Key('tagGroupSave')));

    expect((await _groups(tester, db))['Mức độ']!.tags.map((t) => t.name), [
      'Vận dụng cao',
      'Nhận biết',
      'Thông hiểu',
      'Vận dụng',
    ]);
  });

  group('US-46-AC4 deleting says how many questions and exam sets lose it', () {
    late AppDatabase db;

    Future<void> seed(WidgetTester tester) async {
      db = openTestDatabase();
      addTearDown(db.close);
      await runDb(tester, () async {
        final tags = TagRepository(db);
        final groups = {
          for (final g in await tags.watchTagGroups().first) g.group.name: g,
        };
        final understand = _tagId(groups, 'Mức độ', 'Thông hiểu');
        final math = _tagId(groups, 'Môn học', 'Toán');
        final bank = QuestionBankRepository(db);
        for (var i = 0; i < 2; i++) {
          await bank.addBankQuestion(
            content: 'Câu $i',
            options: _options,
            tagIds: {understand, math},
          );
        }
        final set = await ExamSetRepository(db).createExamSet(title: 'Đề');
        await tags.setExamSetTags(set.id, {math});
      });
    }

    testWidgets('a tag: the dialog counts, "Xoá" untags at once', (
      tester,
    ) async {
      setPhone(tester);
      await seed(tester);
      await _pumpApp(tester, db);
      await _openTagGroups(tester);
      await _tap(tester, find.byTooltip('Sửa nhóm Mức độ'));
      expect(find.text('2 câu'), findsOneWidget);

      await _tap(tester, find.byTooltip('Xoá tag Thông hiểu'));
      expect(find.text('Xoá tag Thông hiểu?'), findsOneWidget);
      expect(
        find.text(
          '2 câu hỏi và 0 bộ đề đang dùng tag này sẽ mất tag. '
          'Câu hỏi và bộ đề vẫn được giữ nguyên.',
        ),
        findsOneWidget,
      );
      await _tap(tester, find.widgetWithText(FilledButton, 'Xoá'));
      expect(find.byTooltip('Xoá tag Thông hiểu'), findsNothing);
      final level = (await _groups(tester, db))['Mức độ']!;
      expect(level.tags.map((t) => t.name), isNot(contains('Thông hiểu')));
      final questions = await runDb(
        tester,
        () => db.select(db.bankQuestions).get(),
      );
      expect(questions, hasLength(2));

      // Nothing else changed, so leaving asks nothing.
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.text('Sửa nhóm tag'), findsNothing);
    });

    testWidgets('an unused tag: the dialog says none use it', (tester) async {
      setPhone(tester);
      await seed(tester);
      await _pumpApp(tester, db);
      await _openTagGroups(tester);
      await _tap(tester, find.byTooltip('Sửa nhóm Mức độ'));
      await _tap(tester, find.byTooltip('Xoá tag Vận dụng'));
      expect(
        find.text(
          'Chưa có câu hỏi hay bộ đề nào dùng tag này (0 câu hỏi, 0 bộ đề).',
        ),
        findsOneWidget,
      );
      await _tap(tester, find.text('Huỷ'));
      expect(find.byTooltip('Xoá tag Vận dụng'), findsOneWidget);
    });

    testWidgets('a group: the dialog counts each item once', (tester) async {
      setPhone(tester);
      await seed(tester);
      await _pumpApp(tester, db);
      await _openTagGroups(tester);
      await _tap(tester, find.byTooltip('Sửa nhóm Môn học'));
      await _tap(tester, find.byKey(const Key('tagGroupDelete')));
      expect(find.text('Xoá nhóm Môn học?'), findsOneWidget);
      expect(
        find.text(
          '6 tag của nhóm sẽ bị xoá và bỏ khỏi 2 câu hỏi và 1 bộ đề. '
          'Câu hỏi và bộ đề vẫn được giữ nguyên.',
        ),
        findsOneWidget,
      );
      await _tap(tester, find.widgetWithText(FilledButton, 'Xoá'));
      expect(find.text('Sửa nhóm tag'), findsNothing);
      expect((await _groups(tester, db)).keys, ['Khối lớp', 'Mức độ']);
      expect(find.text('Môn học'), findsNothing);
    });
  });

  testWidgets('switching to "Chỉ 1 tag" warns and keeps items with several', (
    tester,
  ) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    await runDb(tester, () async {
      final groups = {
        for (final g in await TagRepository(db).watchTagGroups().first)
          g.group.name: g,
      };
      await QuestionBankRepository(db).addBankQuestion(
        content: 'Câu',
        options: _options,
        tagIds: {
          _tagId(groups, 'Môn học', 'Toán'),
          _tagId(groups, 'Môn học', 'Vật lý'),
        },
      );
    });
    await _pumpApp(tester, db);
    await _openTagGroups(tester);
    await _tap(tester, find.byTooltip('Sửa nhóm Môn học'));

    await _tap(tester, find.text('Chỉ 1 tag'));
    expect(
      find.text(
        '1 câu hỏi và 0 bộ đề đang có hơn 1 tag trong nhóm này. '
        'Giữ nguyên các mục đó, chỉ áp dụng cho lần gắn sau?',
      ),
      findsOneWidget,
    );
    await _tap(tester, find.text('Giữ nguyên, áp dụng sau'));
    await _tap(tester, find.byKey(const Key('tagGroupSave')));

    final subject = (await _groups(tester, db))['Môn học']!;
    expect(subject.group.singleSelect, isTrue);
    final links = await runDb(
      tester,
      () => db.select(db.bankQuestionTags).get(),
    );
    expect(links, hasLength(2));
  });

  testWidgets('leaving with unsaved changes asks first', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    await _pumpApp(tester, db);
    await _openTagGroups(tester);
    await _tap(tester, find.byTooltip('Sửa nhóm Mức độ'));
    await tester.enterText(
      find.byKey(const Key('tagGroupNameField')),
      'Mức độ nhận thức',
    );
    await tester.pump();
    expect(find.text('Sửa nhóm tag'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('Bỏ thay đổi?'), findsOneWidget);
    await _tap(tester, find.text('Bỏ thay đổi'));
    expect(find.text('Sửa nhóm tag'), findsNothing);
    expect((await _groups(tester, db)).keys, contains('Mức độ'));
  });
}
