import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/router.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/submission_repository.dart';
import 'package:bode1001/data/repositories/variant_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/submission.dart';
import 'package:bode1001/domain/variant_plan.dart';
import 'package:bode1001/features/variant/shuffle_sheet.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/layout_checks.dart';
import '../../support/test_database.dart';

List<OptionDraft> _options(int n) => [
  for (var i = 0; i < 4; i++)
    OptionDraft(content: 'Câu $n đáp án $i', isCorrect: i == n % 4),
];

class _Harness {
  _Harness() : db = openTestDatabase() {
    repo = ExamSetRepository(db);
    variants = VariantRepository(db, newSeed: () => 7 + _seeds++);
  }

  final AppDatabase db;
  late final ExamSetRepository repo;
  late final VariantRepository variants;
  var _seeds = 0;
  late GoRouter router;

  Future<ExamSet> seed(
    WidgetTester tester, {
    int questions = 20,
    int? variantCount,
  }) async => (await tester.runAsync(() async {
    final set = await repo.createExamSet(
      title: 'Kiểm tra 15 phút – Chương 1',
      subject: 'Toán',
      grade: 10,
      questionCount: questions,
      variantCount: variantCount,
    );
    for (var i = 1; i <= questions; i++) {
      await repo.addQuestion(
        set.id,
        content: 'Nội dung câu $i',
        options: _options(i),
      );
    }
    return set;
  }))!;

  Future<void> open(WidgetTester tester, String examSetId) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          variantRepositoryProvider.overrideWithValue(variants),
        ],
        child: const BodeApp(),
      ),
    );
    await settle(tester);
    router = ProviderScope.containerOf(tester.element(find.byType(BodeApp)))
        .read(appRouterProvider);
    router.push(AppRoutes.examSetQuestions(examSetId));
    await settle(tester);
  }

  Future<List<int>> codes(WidgetTester tester, String examSetId) => runDb(
    tester,
    () async => [
      for (final v in await variants.watchVariants(examSetId).first) v.code,
    ],
  );
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await settle(tester);
}

Future<void> _tapKey(WidgetTester tester, String key) =>
    _tap(tester, find.byKey(Key(key)));

Finder _inDialog(String text) =>
    find.descendant(of: find.byType(AlertDialog), matching: find.text(text));

Future<void> _enter(WidgetTester tester, String key, String text) async {
  await tester.enterText(
    find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextField)),
    text,
  );
  await settle(tester);
}

void main() {
  testWidgets('journey 1–3, US-17-AC1–AC3: six variants 101–106, the set is '
      'locked and read-only', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.open(tester, set.id);

    await _tapKey(tester, 'questionListShuffle');
    expect(find.text('20 câu · 10 điểm · tạo các mã đề khác nhau'), findsOne);
    expect(find.text('Sẽ tạo: 101, 102, 103, 104'), findsOneWidget);
    expect(find.text('Đảo thứ tự câu'), findsOneWidget);
    expect(find.text('Đảo thứ tự đáp án'), findsOneWidget);
    expect(find.text('Tạo 4 mã đề'), findsOneWidget);

    await _enter(tester, 'shuffleCount', '6');
    expect(find.text('Sẽ tạo: 101, 102, 103, 104, 105, 106'), findsOneWidget);
    await _tapKey(tester, 'shuffleCreate');

    // DS-06: the first shuffle asks before locking.
    expect(find.text('Trộn đề và khoá bộ đề?'), findsOneWidget);
    await _tap(tester, _inDialog('Trộn đề'));

    expect(find.text('Đã tạo 6 mã đề'), findsOneWidget);
    // S09 (US-18): a card per code.
    for (var code = 101; code <= 106; code++) {
      expect(
        find.byKey(ValueKey('variant-$code'), skipOffstage: false),
        findsOneWidget,
      );
    }
    expect(await h.codes(tester, set.id), [101, 102, 103, 104, 105, 106]);
    final stored = await runDb(tester, () => h.repo.getExamSet(set.id));
    expect(stored!.status, ExamSetStatus.locked);

    // Questions tab: read-only.
    await _tap(tester, find.text('Câu hỏi 20/20'));
    expect(find.text('Đã khoá'), findsOneWidget);
    expect(find.byKey(const Key('questionListShuffle')), findsNothing);
    expect(find.byKey(const Key('questionListDuplicate')), findsOneWidget);

    // Journey 7: the exam-set card shows the count and a lock.
    h.router.go(AppRoutes.examSets);
    await settle(tester);
    expect(find.text('Đã trộn 6 mã'), findsOneWidget);
    expect(find.byIcon(Icons.lock_outline), findsOneWidget);
  });

  testWidgets('US-34 the first "Trộn đề" offers the set\'s "Số mã đề" from '
      'Cài đặt', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester, variantCount: 6);
    await h.open(tester, set.id);

    await _tapKey(tester, 'questionListShuffle');
    expect(find.text('Sẽ tạo: 101, 102, 103, 104, 105, 106'), findsOneWidget);
    expect(find.text('Tạo 6 mã đề'), findsOneWidget);
  });

  testWidgets('journey 4: a short exam warns before creating; "Sửa lại" '
      'suggests fewer variants', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester, questions: 5);
    await h.open(tester, set.id);

    await _tapKey(tester, 'questionListShuffle');
    await _enter(tester, 'shuffleCount', '10');
    await _tapKey(tester, 'shuffleCreate');

    expect(find.text('Đề hơi ngắn so với số mã'), findsOneWidget);
    expect(
      find.textContaining('Đề chỉ có 5 câu nên 10 mã đề sẽ khá giống nhau.'),
      findsOneWidget,
    );
    expect(await h.codes(tester, set.id), isEmpty);

    await _tap(tester, _inDialog('Sửa lại'));
    // Back in the sheet with fewer variants.
    expect(find.text('Tạo 10 mã đề'), findsNothing);
    expect(find.textContaining(RegExp(r'^Tạo \d mã đề$')), findsOneWidget);
    await _enter(tester, 'shuffleCount', '10');
    await _tapKey(tester, 'shuffleCreate');
    await _tap(tester, _inDialog('Vẫn tạo'));
    await _tap(tester, _inDialog('Trộn đề'));
    expect(await h.codes(tester, set.id), hasLength(10));
  });

  testWidgets('journey 5: "Thêm mã đề" adds 107–108 and keeps 101–106', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.open(tester, set.id);
    await _tapKey(tester, 'questionListShuffle');
    await _enter(tester, 'shuffleCount', '6');
    await _tapKey(tester, 'shuffleCreate');
    await _tap(tester, _inDialog('Trộn đề'));
    final before = await runDb(
      tester,
      () => h.variants.watchVariants(set.id).first,
    );

    await _tapKey(tester, 'variantListAdd');
    expect(find.text('Sẽ tạo: 107, 108'), findsOneWidget);
    await _tapKey(tester, 'shuffleCreate');
    // Already locked: no second lock dialog.
    expect(find.byType(AlertDialog), findsNothing);
    expect(
      find.byKey(const ValueKey('variant-108'), skipOffstage: false),
      findsOneWidget,
    );

    final after = await runDb(
      tester,
      () => h.variants.watchVariants(set.id).first,
    );
    expect(
      [for (final v in after) v.code],
      [101, 102, 103, 104, 105, 106, 107, 108],
    );
    for (var i = 0; i < before.length; i++) {
      expect(after[i].id, before[i].id);
      expect(after[i].answerKey, before[i].answerKey);
    }
  });

  testWidgets('US-21-AC4: once exported, "Trộn lại toàn bộ" says the set '
      'was handed out', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.open(tester, set.id);
    await _tapKey(tester, 'questionListShuffle');
    await _tapKey(tester, 'shuffleCreate');
    await _tap(tester, _inDialog('Trộn đề'));
    await runDb(tester, () => h.repo.markPublished(set.id));
    await settle(tester);

    await _tap(tester, find.byTooltip('Thêm thao tác'));
    await _tapKey(tester, 'examSetActionReshuffle');
    expect(find.text('Đề đã phát hành. Trộn lại toàn bộ?'), findsOneWidget);
    expect(
      find.textContaining(
        RegExp(
          r'^4 mã đề hiện có sẽ bị xoá và tạo lại\. Bộ đề đã xuất PDF từ ngày '
          r'\d{1,2}/\d{1,2}/\d{4}: các bản đã in sẽ không chấm được nữa\.$',
        ),
      ),
      findsOneWidget,
    );
    await _tap(tester, _inDialog('Trộn lại'));
    await _tapKey(tester, 'shuffleCreate');
    final after = await runDb(tester, () => h.repo.getExamSet(set.id));
    expect(after!.published, isFalse);
  });

  testWidgets('US-17-AC4 "Trộn lại toàn bộ" warns about exported PDFs and '
      'replaces every variant', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.open(tester, set.id);
    await _tapKey(tester, 'questionListShuffle');
    await _tapKey(tester, 'shuffleCreate');
    await _tap(tester, _inDialog('Trộn đề'));
    final before = await runDb(
      tester,
      () => h.variants.watchVariants(set.id).first,
    );

    await _tap(tester, find.byTooltip('Thêm thao tác'));
    await _tapKey(tester, 'examSetActionReshuffle');
    expect(find.text('Trộn lại toàn bộ?'), findsOneWidget);
    expect(
      find.text(
        '4 mã đề hiện có sẽ bị xoá và tạo lại. Các PDF đã xuất trước đó '
        'sẽ không dùng được nữa.',
      ),
      findsOneWidget,
    );
    await _tap(tester, _inDialog('Trộn lại'));
    expect(find.text('Sẽ tạo: 101, 102, 103, 104'), findsOneWidget);
    await _tapKey(tester, 'shuffleCreate');

    final after = await runDb(
      tester,
      () => h.variants.watchVariants(set.id).first,
    );
    expect([for (final v in after) v.code], [101, 102, 103, 104]);
    expect(
      after.map((v) => v.id).toSet().intersection({
        for (final v in before) v.id,
      }),
      isEmpty,
    );
  });

  testWidgets(
    'US-44 reshuffle disabled with only a shared sheet awaiting its code',
    (tester) async {
      setPhone(tester);
      final h = _Harness();
      addTearDown(h.db.close);
      final set = await h.seed(tester);
      await runDb(tester, () async {
        final plan = await h.variants.planVariants(
          set.id,
          const ShuffleSettings(count: 4, startCode: 101),
        );
        await h.variants.saveVariants(set.id, plan);
      });
      await h.open(tester, set.id);
      await runDb(
        tester,
        () => SubmissionRepository(h.db).queueForReview(
          setId: set.id,
          studentCode: null,
          rawMarks: const [],
          answers: const [],
          imagePath: null,
          scannedAt: DateTime.utc(2026, 12, 23),
          blankCode: true,
        ),
      );
      await settle(tester);
      await _tap(tester, find.byTooltip('Thêm thao tác'));
      expect(
        tester
            .widget<ListTile>(find.byKey(const Key('examSetActionReshuffle')))
            .enabled,
        isFalse,
      );
      expect(find.text('Có phiếu đang chờ chọn mã đề'), findsOneWidget);
    },
  );

  testWidgets('journey 6: "Trộn lại toàn bộ" is greyed out once sheets are '
      'graded', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await tester.runAsync(() async {
      final plan = await h.variants.planVariants(
        set.id,
        const ShuffleSettings(count: 4, startCode: 101),
      );
      final [v, ...] = await h.variants.saveVariants(set.id, plan);
      final submissions = SubmissionRepository(h.db);
      for (var i = 0; i < 12; i++) {
        await submissions.addSubmission(
          SubmissionDraft(
            variantId: v.id,
            rawMarks: const [],
            status: SubmissionStatus.auto,
            scannedAt: DateTime.utc(2026, 12, 18, 8, i),
          ),
        );
      }
    });
    await h.open(tester, set.id);

    await _tap(tester, find.byTooltip('Thêm thao tác'));
    expect(find.text('Đã có 12 bài được chấm'), findsOneWidget);
    final tile = tester.widget<ListTile>(
      find.byKey(const Key('examSetActionReshuffle')),
    );
    expect(tile.enabled, isFalse);
  });

  testWidgets('codes must be three digits', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.open(tester, set.id);
    await _tapKey(tester, 'questionListShuffle');

    await _enter(tester, 'shuffleStartCode', '998');
    expect(find.text('Mã đề gồm 3 chữ số, từ 100 đến 999'), findsOneWidget);
    final create = tester.widget<FilledButton>(
      find.descendant(
        of: find.byKey(const Key('shuffleCreate')),
        matching: find.byType(FilledButton),
      ),
    );
    expect(create.onPressed, isNull);

    await _enter(tester, 'shuffleStartCode', '201');
    expect(find.text('Sẽ tạo: 201, 202, 203, 204'), findsOneWidget);
  });

  testWidgets('the sheet fits a 320 dp phone at text scale 2.0', (
    tester,
  ) async {
    await loadAppFonts();
    setPhone(tester, logicalSize: const Size(320, 640), textScale: 2);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.open(tester, set.id);
    await _tapKey(tester, 'questionListShuffle');

    expect(tester.takeException(), isNull);
    expectNoClippedText(tester, within: find.byType(ShuffleSheet));
    await tester.ensureVisible(find.byKey(const Key('shuffleCreate')));
    await settle(tester);
    expect(find.text('Tạo 4 mã đề'), findsOneWidget);
  });
}
