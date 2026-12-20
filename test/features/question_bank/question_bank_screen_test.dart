import 'package:bode1001/app/app.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/question_bank_repository.dart';
import 'package:bode1001/data/repositories/tag_repository.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/tag.dart';
import 'package:bode1001/features/question_bank/bank_question_card.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/layout_checks.dart';
import '../../support/test_database.dart';

const _options = [
  OptionDraft(content: 'A'),
  OptionDraft(content: 'B', isCorrect: true),
  OptionDraft(content: 'C'),
  OptionDraft(content: 'D'),
];

Future<void> _pumpApp(WidgetTester tester, AppDatabase db) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(db)],
      child: const BodeApp(),
    ),
  );
  await settle(tester);
}

Future<void> _openBank(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Kho câu hỏi'),
    ),
  );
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

String _countText(WidgetTester tester) => tester
    .widget<Text>(find.byKey(const Key('bankCount')))
    .textSpan!
    .toPlainText();

/// Five questions: three Lớp 10 (two Toán), one Lớp 11 Toán, one untagged.
Future<Map<String, String>> _seed(WidgetTester tester, AppDatabase db) async {
  final groups = await _groups(tester, db);
  String t(String group, String tag) => _tagId(groups, group, tag);
  var clock = DateTime.utc(2026, 12, 1);
  return runDb(tester, () async {
    final bank = QuestionBankRepository(
      db,
      clock: () => clock = clock.add(const Duration(minutes: 1)),
    );
    final ids = <String, String>{};
    Future<void> add(String key, String content, Set<String> tags) async =>
        ids[key] = (await bank.addBankQuestion(
          content: content,
          options: _options,
          tagIds: tags,
        )).id;
    await add('bpt', 'Tập nghiệm của bất phương trình 2x − 4 > 0 là', {
      t('Khối lớp', 'Lớp 10'),
      t('Môn học', 'Toán'),
      t('Mức độ', 'Nhận biết'),
    });
    await add('tap', 'Cho tập A = {1; 2; 3}. Số tập con của A là', {
      t('Khối lớp', 'Lớp 10'),
      t('Môn học', 'Toán'),
      t('Mức độ', 'Thông hiểu'),
    });
    await add('ly', 'Đơn vị của lực là', {
      t('Khối lớp', 'Lớp 10'),
      t('Môn học', 'Vật lý'),
    });
    await add('l11', 'Giới hạn của dãy số', {
      t('Khối lớp', 'Lớp 11'),
      t('Môn học', 'Toán'),
    });
    await add('none', 'Câu chưa gắn tag', const {});
    final set = await ExamSetRepository(db).createExamSet(title: 'Đề cũ');
    await bank.copyToExamSet(ids['bpt']!, set.id);
    return ids;
  });
}

void main() {
  setUpAll(loadAppFonts);

  group('journey 1: empty bank', () {
    for (final (size, scale) in [
      (const Size(390, 844), 1.0),
      (const Size(320, 640), 2.0),
    ]) {
      testWidgets('fourth tab shows the empty state with both actions '
          '(${size.width.toInt()} dp, $scale×)', (tester) async {
        setPhone(tester, logicalSize: size, textScale: scale);
        final db = openTestDatabase();
        addTearDown(db.close);
        await _pumpApp(tester, db);

        final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
        expect(bar.destinations, hasLength(4));
        await _openBank(tester);
        expect(find.text('Kho câu hỏi đang trống'), findsOneWidget);
        expect(find.text('Tạo câu hỏi'), findsOneWidget);
        expect(find.text('Lưu từ bộ đề có sẵn'), findsOneWidget);
        expectNoClippedText(tester);

        await _tap(tester, find.text('Tạo câu hỏi'));
        expect(
          find.text('Tính năng này có trong bản cập nhật tới.'),
          findsOneWidget,
        );
      });
    }
  });

  testWidgets('journey 2: cards show content, tags, answer and use', (
    tester,
  ) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    await _seed(tester, db);
    await _pumpApp(tester, db);
    await _openBank(tester);

    expect(find.byType(BankQuestionCard), findsNWidgets(5));
    expect(find.text('Tìm trong 5 câu hỏi'), findsOneWidget);
    expect(_countText(tester), '5 câu');
    expect(find.text('Mới sửa'), findsOneWidget);
    expect(find.text('Đáp án B · dùng trong 1 bộ đề'), findsOneWidget);
    expect(find.text('Đáp án B · chưa dùng'), findsNWidgets(4));
    // Last edited first.
    final first = tester.widget<BankQuestionCard>(
      find.byType(BankQuestionCard).first,
    );
    expect(first.summary.question.content, 'Câu chưa gắn tag');
    final bpt = find.ancestor(
      of: find.text('Tập nghiệm của bất phương trình 2x − 4 > 0 là'),
      matching: find.byType(BankQuestionCard),
    );
    for (final tag in ['Lớp 10', 'Toán', 'Nhận biết']) {
      expect(
        find.descendant(of: bpt, matching: find.text(tag)),
        findsOneWidget,
      );
    }
    expectNoClippedText(tester);
  });

  testWidgets('US-48-AC1 search without marks or capitals finds marked text', (
    tester,
  ) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    await _seed(tester, db);
    await _pumpApp(tester, db);
    await _openBank(tester);

    await tester.enterText(
      find.byKey(const Key('bankSearch')),
      'BAT phuong trinh',
    );
    await settle(tester);
    expect(find.byType(BankQuestionCard), findsOneWidget);
    expect(
      find.text('Tập nghiệm của bất phương trình 2x − 4 > 0 là'),
      findsOneWidget,
    );
    expect(_countText(tester), '1 / 5 câu');

    await tester.enterText(find.byKey(const Key('bankSearch')), 'don vi');
    await settle(tester);
    expect(find.text('Đơn vị của lực là'), findsOneWidget);

    // Journey 7: nothing matches → clear.
    await tester.enterText(find.byKey(const Key('bankSearch')), 'xyz');
    await settle(tester);
    expect(find.text('Không có câu nào khớp bộ lọc'), findsOneWidget);
    await _tap(tester, find.byKey(const Key('bankClearFilters')));
    expect(find.byType(BankQuestionCard), findsNWidgets(5));
  });

  testWidgets('journeys 3–5, US-48-AC3: filter, group and fold, remove a '
      'chip; the choice is back after reopening the app', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    await _seed(tester, db);
    await _pumpApp(tester, db);
    await _openBank(tester);

    await _tap(tester, find.byKey(const Key('bankFilterChip')));
    expect(find.text('Lọc, sắp xếp, nhóm'), findsOneWidget);
    await _tap(tester, find.widgetWithText(FilterChip, 'Lớp 10'));
    await _tap(tester, find.widgetWithText(FilterChip, 'Toán'));
    await _tap(tester, find.widgetWithText(ChoiceChip, 'Mức độ'));
    await _tap(tester, find.widgetWithText(ChoiceChip, 'A → Z'));
    expect(find.text('Xem 2 câu'), findsOneWidget);
    await _tap(tester, find.byKey(const Key('bankFilterApply')));

    expect(_countText(tester), '2 / 5 câu');
    expect(find.text('Nhóm: Mức độ'), findsOneWidget);
    expect(find.text('A → Z'), findsOneWidget);
    expect(find.widgetWithText(InputChip, 'Lớp 10'), findsOneWidget);
    expect(find.widgetWithText(InputChip, 'Toán'), findsOneWidget);
    final headers = find.byType(BankSectionHeader);
    expect(
      [
        for (final h in tester.widgetList<BankSectionHeader>(headers))
          '${h.title} ${h.count}',
      ],
      ['Nhận biết 1', 'Thông hiểu 1'],
    );

    // Journey 4: a header folds its section.
    await _tap(tester, find.widgetWithText(BankSectionHeader, 'Nhận biết'));
    expect(find.byType(BankQuestionCard), findsOneWidget);
    expect(
      find.text('Tập nghiệm của bất phương trình 2x − 4 > 0 là'),
      findsNothing,
    );
    await _tap(tester, find.widgetWithText(BankSectionHeader, 'Nhận biết'));
    expect(find.byType(BankQuestionCard), findsNWidgets(2));

    // Journey 5: removing "Lớp 10" widens the filter to every Toán question.
    await _tap(tester, find.byTooltip('Bỏ tag Lớp 10'));
    expect(_countText(tester), '3 / 5 câu');
    expect(
      find.widgetWithText(BankSectionHeader, 'Chưa gắn tag'),
      findsOneWidget,
    );

    // Close and open the app again on the same database.
    await tester.pumpWidget(const SizedBox());
    await settle(tester);
    await _pumpApp(tester, db);
    await _openBank(tester);
    expect(_countText(tester), '3 / 5 câu');
    expect(find.text('Nhóm: Mức độ'), findsOneWidget);
    expect(find.text('A → Z'), findsOneWidget);
    expect(find.widgetWithText(InputChip, 'Toán'), findsOneWidget);
    expect(find.widgetWithText(InputChip, 'Lớp 10'), findsNothing);
  });

  testWidgets('sort and group menus save at once', (tester) async {
    setPhone(tester, logicalSize: const Size(390, 1400));
    final db = openTestDatabase();
    addTearDown(db.close);
    await _seed(tester, db);
    await _pumpApp(tester, db);
    await _openBank(tester);

    await _tap(tester, find.byKey(const Key('bankSortButton')));
    await _tap(tester, find.widgetWithText(MenuItemButton, 'Dùng nhiều nhất'));
    final first = tester.widget<BankQuestionCard>(
      find.byType(BankQuestionCard).first,
    );
    expect(first.summary.examSetCount, 1);

    await _tap(tester, find.byKey(const Key('bankGroupChip')));
    await _tap(tester, find.widgetWithText(MenuItemButton, 'Khối lớp'));
    expect(
      [
        for (final h in tester.widgetList<BankSectionHeader>(
          find.byType(BankSectionHeader),
        ))
          '${h.title} ${h.count}',
      ],
      ['Lớp 10 3', 'Lớp 11 1', 'Chưa gắn tag 1'],
    );
  });

  testWidgets('journey 8, US-48-AC4: select by long press, tag, delete; the '
      'exam set keeps its copy', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    final ids = await _seed(tester, db);
    await _pumpApp(tester, db);
    await _openBank(tester);

    await tester.longPress(find.text('Câu chưa gắn tag'));
    await settle(tester);
    expect(find.text('Đã chọn 1 câu'), findsOneWidget);
    await _tap(tester, find.text('Đơn vị của lực là'));
    expect(find.text('Đã chọn 2 câu'), findsOneWidget);

    // Gắn tag: "Nhận biết" goes on both.
    await _tap(tester, find.byKey(const Key('bankTagSelected')));
    expect(find.text('Gắn tag'), findsWidgets);
    await _tap(tester, find.text('Nhận biết').last);
    await _tap(tester, find.textContaining('Xong'));
    expect(find.text('Đã chọn 2 câu'), findsNothing);
    final groups = await _groups(tester, db);
    final nb = _tagId(groups, 'Mức độ', 'Nhận biết');
    final tagsNow = await runDb(tester, () async {
      final bank = QuestionBankRepository(db);
      return [
        (await bank.getBankQuestion(ids['none']!))!.tagIds,
        (await bank.getBankQuestion(ids['ly']!))!.tagIds,
      ];
    });
    expect(tagsNow[0], {nb});
    expect(tagsNow[1], contains(nb));

    // Delete the question an exam set used, and one more.
    await tester.longPress(
      find.text('Tập nghiệm của bất phương trình 2x − 4 > 0 là'),
    );
    await settle(tester);
    await _tap(tester, find.text('Câu chưa gắn tag'));
    await _tap(tester, find.byKey(const Key('bankDeleteSelected')));
    expect(find.text('Xoá 2 câu hỏi khỏi kho?'), findsOneWidget);
    expect(
      find.text('Bộ đề đã dùng các câu này vẫn giữ nguyên bản sao của mình.'),
      findsOneWidget,
    );
    await _tap(tester, find.widgetWithText(FilledButton, 'Xoá'));
    expect(find.text('Đã xoá 2 câu hỏi'), findsOneWidget);
    expect(find.byType(BankQuestionCard), findsNWidgets(3));

    final copies = await runDb(
      tester,
      () =>
          db.customSelect('SELECT content, source_bank_id FROM question').get(),
    );
    expect(copies, hasLength(1));
    expect(
      copies.single.read<String>('content'),
      'Tập nghiệm của bất phương trình 2x − 4 > 0 là',
    );
    expect(copies.single.read<String>('source_bank_id'), ids['bpt']);
  });

  testWidgets('US-48-AC2 2,000 questions: only visible cards are built and '
      'the list scrolls to the end', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    final now = DateTime.utc(2026, 12, 1);
    await runDb(
      tester,
      () => db.batch((b) {
        for (var i = 0; i < 2000; i++) {
          b.insert(
            db.bankQuestions,
            BankQuestionsCompanion.insert(
              id: 'q$i',
              type: QuestionType.mcq4,
              content: 'Câu số $i',
              contentHash: 'h$i',
              createdAt: now.add(Duration(seconds: i)),
              updatedAt: now.add(Duration(seconds: i)),
            ),
          );
        }
      }),
    );
    await _pumpApp(tester, db);
    await _openBank(tester);

    expect(_countText(tester), '2000 câu');
    expect(find.byType(BankQuestionCard).evaluate().length, lessThan(30));
    await tester.fling(
      find.byKey(const Key('bankList')),
      const Offset(0, -20000),
      20000,
    );
    await settle(tester);
    await tester.scrollUntilVisible(
      find.text('Câu số 0'),
      2000,
      scrollable: find.byType(Scrollable).first,
      maxScrolls: 200,
    );
    expect(find.text('Câu số 0'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
