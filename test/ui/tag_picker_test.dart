import 'package:bode1001/app/router.dart';
import 'package:bode1001/app/theme.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/repositories/tag_repository.dart';
import 'package:bode1001/domain/tag.dart';
import 'package:bode1001/l10n/app_localizations.dart';
import 'package:bode1001/ui/tag_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../support/layout_checks.dart';
import '../support/test_database.dart';

/// A screen with one button that opens the picker; the last result is kept
/// in [_Harness.result].
class _Harness {
  _Harness(this.db);

  final AppDatabase db;
  TagPickerResult? result;
  var closed = false;

  Future<void> pump(
    WidgetTester tester, {
    required TagTarget target,
    required List<Set<String>> items,
  }) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: Center(
              child: FilledButton(
                key: const Key('open'),
                onPressed: () async {
                  closed = false;
                  result = await showTagPicker(
                    context,
                    target: target,
                    itemTagIds: items,
                  );
                  closed = true;
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: AppRoutes.tagGroups,
          builder: (context, _) =>
              const Scaffold(body: Text('tag groups screen')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: MaterialApp.router(
          theme: buildBodeTheme(),
          locale: const Locale('vi'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        ),
      ),
    );
    await settle(tester);
    await tester.tap(find.byKey(const Key('open')));
    await settle(tester);
  }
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

String _id(Map<String, TagGroupWithTags> groups, String tag) =>
    groups.values.expand((g) => g.tags).firstWhere((t) => t.name == tag).id;

Finder _chip(String id) => find.byKey(ValueKey('tagPickerChip-$id'));

FilterChip _chipWidget(WidgetTester tester, String id) =>
    tester.widget<FilterChip>(_chip(id));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await settle(tester);
}

Finder _done(int count) =>
    find.widgetWithText(FilledButton, 'Xong · $count tag');

/// Top edge of each group section, by group name.
List<String> _groupOrder(
  WidgetTester tester,
  Map<String, TagGroupWithTags> groups,
) {
  final shown = [
    for (final g in groups.values)
      if (find
          .byKey(ValueKey('tagPickerGroup-${g.group.id}'))
          .evaluate()
          .isNotEmpty)
        (
          g.group.name,
          tester
              .getTopLeft(find.byKey(ValueKey('tagPickerGroup-${g.group.id}')))
              .dy,
        ),
  ]..sort((a, b) => a.$2.compareTo(b.$2));
  return [for (final (name, _) in shown) name];
}

/// Tag names of a group in reading order (rows top to bottom, then left to
/// right).
List<String> _tagOrder(WidgetTester tester, TagGroupWithTags group) {
  final chips =
      [for (final t in group.tags) (t.name, tester.getTopLeft(_chip(t.id)))]
        ..sort((a, b) {
          final dy = a.$2.dy.compareTo(b.$2.dy);
          return dy != 0 ? dy : a.$2.dx.compareTo(b.$2.dx);
        });
  return [for (final (name, _) in chips) name];
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('a question sees its groups and tags in the saved order '
      '(US-46-AC3, US-47-AC1)', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    final groups = await _groups(tester, db);
    final harness = _Harness(db);

    await harness.pump(
      tester,
      target: TagTarget.bankQuestion,
      items: [<String>{}],
    );
    expect(find.text('Gắn tag'), findsOneWidget);
    expect(_groupOrder(tester, groups), ['Khối lớp', 'Môn học', 'Mức độ']);
    expect(_tagOrder(tester, groups['Môn học']!), [
      'Toán',
      'Vật lý',
      'Hoá học',
      'Ngữ văn',
      'Địa lý',
      'Tiếng Anh',
    ]);
    expect(find.text('Chọn 1 tag'), findsNWidgets(2));
    expect(find.text('Chọn nhiều'), findsOneWidget);
  });

  testWidgets('order changed in Nhóm tag và tag shows in the picker '
      '(US-46-AC3)', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    var groups = await _groups(tester, db);
    final repo = TagRepository(db);
    await runDb(tester, () async {
      await repo.reorderGroups([
        groups['Mức độ']!.group.id,
        groups['Khối lớp']!.group.id,
        groups['Môn học']!.group.id,
      ]);
      await repo.reorderTags(groups['Môn học']!.group.id, [
        for (final t in groups['Môn học']!.tags.reversed) t.id,
      ]);
    });
    groups = await _groups(tester, db);

    await _Harness(db)
        .pump(tester, target: TagTarget.bankQuestion, items: [<String>{}]);
    expect(_groupOrder(tester, groups), ['Mức độ', 'Khối lớp', 'Môn học']);
    expect(_tagOrder(tester, groups['Môn học']!), [
      'Tiếng Anh',
      'Địa lý',
      'Ngữ văn',
      'Hoá học',
      'Vật lý',
      'Toán',
    ]);
  });

  testWidgets('an exam set sees only groups used for exam sets '
      '(US-47-AC1)', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    final groups = await _groups(tester, db);
    await _Harness(db)
        .pump(tester, target: TagTarget.examSet, items: [<String>{}]);
    // "Mức độ" is for questions only.
    expect(_groupOrder(tester, groups), ['Khối lớp', 'Môn học']);
  });

  for (final target in TagTarget.values) {
    testWidgets('one item ($target): radio, multi-select and the count on '
        'Xong (US-47-AC1, AC2)', (tester) async {
      setPhone(tester);
      final db = openTestDatabase();
      addTearDown(db.close);
      final groups = await _groups(tester, db);
      final harness = _Harness(db);
      final lop10 = _id(groups, 'Lớp 10');
      final lop11 = _id(groups, 'Lớp 11');
      final toan = _id(groups, 'Toán');
      final vatLy = _id(groups, 'Vật lý');

      await harness.pump(
        tester,
        target: target,
        items: [
          {lop10, toan},
        ],
      );
      expect(_chipWidget(tester, lop10).selected, isTrue);
      expect(_chipWidget(tester, toan).selected, isTrue);
      expect(_done(2), findsOneWidget);

      await _tap(tester, _chip(lop11));
      expect(_chipWidget(tester, lop11).selected, isTrue);
      expect(_chipWidget(tester, lop10).selected, isFalse);
      expect(_done(2), findsOneWidget);

      await _tap(tester, _chip(vatLy));
      expect(_chipWidget(tester, toan).selected, isTrue);
      expect(_chipWidget(tester, vatLy).selected, isTrue);
      expect(_done(3), findsOneWidget);

      await _tap(tester, find.byKey(const Key('tagPickerDone')));
      expect(harness.closed, isTrue);
      expect(harness.result!.applyTo({lop10, toan}), {lop11, toan, vatLy});
    });
  }

  testWidgets('several questions: partial tags are dashed and the first tap '
      'puts them on all (US-47-AC3)', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    final groups = await _groups(tester, db);
    final harness = _Harness(db);
    final lop10 = _id(groups, 'Lớp 10');
    final toan = _id(groups, 'Toán');
    final nhanBiet = _id(groups, 'Nhận biết');
    final items = [
      {toan, lop10},
      {toan},
      {toan, nhanBiet},
    ];

    await harness.pump(tester, target: TagTarget.bankQuestion, items: items);
    expect(_chipWidget(tester, toan).shape, isA<StadiumBorder>());
    expect(_chipWidget(tester, lop10).shape, isA<DashedStadiumBorder>());
    expect(_chipWidget(tester, lop10).selected, isFalse);
    expect(find.bySemanticsLabel('Lớp 10, có ở một số mục'), findsOneWidget);
    expect(find.bySemanticsLabel('Toán, đã chọn'), findsOneWidget);
    expect(_done(3), findsOneWidget);

    await _tap(tester, _chip(lop10));
    expect(_chipWidget(tester, lop10).selected, isTrue);
    expect(_chipWidget(tester, lop10).shape, isA<StadiumBorder>());

    await _tap(tester, find.byKey(const Key('tagPickerDone')));
    // Nhận biết was left partial: it stays only where it was.
    expect(items.map(harness.result!.applyTo).toList(), [
      {toan, lop10},
      {toan, lop10},
      {toan, nhanBiet, lop10},
    ]);
  });

  testWidgets('search filters tags and creates a missing one in the chosen '
      'group, selected at once', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    var groups = await _groups(tester, db);
    final harness = _Harness(db);

    await harness.pump(
      tester,
      target: TagTarget.bankQuestion,
      items: [<String>{}],
    );
    await tester.enterText(find.byKey(const Key('tagPickerSearch')), 'lop 1');
    await settle(tester);
    expect(_groupOrder(tester, groups), ['Khối lớp']);
    expect(_chip(_id(groups, 'Lớp 10')), findsOneWidget);
    expect(_chip(_id(groups, 'Lớp 9')), findsNothing);
    expect(find.byKey(const Key('tagPickerCreate')), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('tagPickerSearch')),
      'Hình học',
    );
    await settle(tester);
    expect(find.text('Tạo tag ‘Hình học’ trong nhóm…'), findsOneWidget);
    await _tap(tester, find.byKey(const Key('tagPickerCreate')));
    expect(find.text('Tạo tag ‘Hình học’ trong nhóm'), findsOneWidget);
    await tester.tap(
      find.byKey(ValueKey('tagPickerCreateIn-${groups['Môn học']!.group.id}')),
    );
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await settle(tester);

    groups = await _groups(tester, db);
    final hinhHoc = _id(groups, 'Hình học');
    expect(groups['Môn học']!.tags.last.name, 'Hình học');
    expect(_chipWidget(tester, hinhHoc).selected, isTrue);
    expect(_done(1), findsOneWidget);

    // The name of a tag that exists offers no "create" row.
    await tester.enterText(find.byKey(const Key('tagPickerSearch')), 'toán');
    await settle(tester);
    expect(find.byKey(const Key('tagPickerCreate')), findsNothing);
  });

  testWidgets('closing without Xong saves nothing', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    final groups = await _groups(tester, db);
    final harness = _Harness(db);
    final toan = _id(groups, 'Toán');

    await harness.pump(
      tester,
      target: TagTarget.bankQuestion,
      items: [
        {toan},
      ],
    );
    await _tap(tester, _chip(toan));
    expect(_done(0), findsOneWidget);
    await tester.tapAt(const Offset(195, 10));
    await settle(tester);
    expect(harness.closed, isTrue);
    expect(harness.result, isNull);
  });

  testWidgets('Quản lý tag opens Nhóm tag và tag', (tester) async {
    setPhone(tester);
    final db = openTestDatabase();
    addTearDown(db.close);
    final harness = _Harness(db);

    await harness.pump(tester, target: TagTarget.examSet, items: [<String>{}]);
    await _tap(tester, find.byKey(const Key('tagPickerManage')));
    expect(find.text('tag groups screen'), findsOneWidget);
    expect(harness.result, isNull);
  });

  for (final (size, scale) in [
    (const Size(390, 844), 1.0),
    (const Size(320, 640), 2.0),
  ]) {
    testWidgets('no clipped text (${size.width.toInt()} dp, $scale×)', (
      tester,
    ) async {
      setPhone(tester, logicalSize: size, textScale: scale);
      final db = openTestDatabase();
      addTearDown(db.close);
      final groups = await _groups(tester, db);
      final harness = _Harness(db);

      await harness.pump(
        tester,
        target: TagTarget.bankQuestion,
        items: [
          {_id(groups, 'Toán'), _id(groups, 'Lớp 10')},
          {_id(groups, 'Toán')},
        ],
      );
      expectNoClippedText(tester, within: find.byType(TagPicker));
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(ListView), const Offset(0, -2000));
      await settle(tester);
      expectNoClippedText(tester, within: find.byType(TagPicker));
      expect(find.byKey(const Key('tagPickerDone')), findsOneWidget);
    });
  }
}
