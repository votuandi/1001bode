import 'dart:typed_data';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/router.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/variant_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/variant.dart';
import 'package:bode1001/features/variant/answer_table_image.dart';
import 'package:bode1001/features/variant/answer_table_view.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import '../../support/layout_checks.dart';
import '../../support/test_database.dart';

const _questions = 20;

/// Original question n (1-based) has answer (n % 4) correct.
List<OptionDraft> _options(int n) => [
  for (var i = 0; i < 4; i++)
    OptionDraft(content: 'Câu $n đáp án gốc $i', isCorrect: i == n % 4),
];

/// A stored variant made by hand, unlike anything the shuffler would build
/// from [seed]: question order rotated by [shift], options rotated by
/// [shift] too, so the preview can only match it by reading what is stored.
VariantDraft _draft(int code, int shift) {
  final order = [for (var i = 0; i < _questions; i++) (i + shift) % _questions];
  final optionOrders = [
    for (var i = 0; i < _questions; i++)
      [for (var k = 0; k < 4; k++) (k + shift) % 4],
  ];
  final key = [
    for (var i = 0; i < _questions; i++)
      optionOrders[i].indexOf((order[i] + 1) % 4),
  ];
  return VariantDraft(
    code: code,
    // One seed for all: a preview rebuilt from the seed would be the same
    // for every code.
    seed: 7,
    questionOrder: order,
    optionOrders: optionOrders,
    answerKey: key,
    contentHash: 'hash',
  );
}

class _Shared {
  final calls = <({List<Uint8List> pngs, List<String> names})>[];
}

class _Harness {
  _Harness() : db = openTestDatabase() {
    repo = ExamSetRepository(db);
    variants = VariantRepository(db);
  }

  final AppDatabase db;
  late final ExamSetRepository repo;
  late final VariantRepository variants;
  final shared = _Shared();
  late GoRouter router;

  Future<ExamSet> seed(WidgetTester tester, {int codes = 4}) async =>
      (await tester.runAsync(() async {
        final set = await repo.createExamSet(
          title: 'Kiểm tra 15 phút – Chương 1',
          subject: 'Toán',
          grade: 10,
          questionCount: _questions,
        );
        for (var i = 1; i <= _questions; i++) {
          await repo.addQuestion(
            set.id,
            content: 'Nội dung câu $i',
            options: _options(i),
          );
        }
        await variants.addVariants(set.id, [
          for (var k = 0; k < codes; k++) _draft(101 + k, 3 + 5 * k),
        ]);
        return set;
      }))!;

  Future<void> pump(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          imageSharerProvider.overrideWithValue((pngs, names, origin) async {
            shared.calls.add((pngs: pngs, names: names));
          }),
        ],
        child: const BodeApp(),
      ),
    );
    await settle(tester);
    router = ProviderScope.containerOf(tester.element(find.byType(BodeApp)))
        .read(appRouterProvider);
  }

  Future<void> openTab(WidgetTester tester, String examSetId) async {
    await pump(tester);
    router.push(AppRoutes.examSetQuestions(examSetId));
    await settle(tester);
    await tester.tap(find.text('Mã đề'));
    await settle(tester);
  }

  Future<void> openPreview(WidgetTester tester, String id, int code) async {
    await pump(tester);
    router.push(AppRoutes.variantPreview(id, code));
    await settle(tester);
  }
}

Finder _inOption(int question, int option, Finder matching) => find.descendant(
  of: find.byKey(ValueKey('variantPreviewOption-$question-$option')),
  matching: matching,
);

void main() {
  testWidgets('journey 1, US-18-AC1: the preview shows the stored order, '
      'options and answer key', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    final stored = await runDb(
      tester,
      () => h.variants.findByCode(set.id, 102),
    );

    await h.openPreview(tester, set.id, 102);

    expect(find.text('Mã đề 102'), findsOneWidget);
    expect(find.text('102 / 4 mã'), findsOneWidget);
    for (final printed in [0, 1]) {
      final original = stored!.questionOrder[printed];
      final number = printed + 1;
      expect(
        find.descendant(
          of: find.byKey(ValueKey('variantPreviewQuestion-$number')),
          matching: find.text('Nội dung câu ${original + 1}'),
        ),
        findsOneWidget,
      );
      expect(
        find.byKey(ValueKey('variantPreviewOriginal-$number')),
        findsOneWidget,
      );
      expect(find.text('Câu ${original + 1} gốc'), findsOneWidget);
      for (var k = 0; k < 4; k++) {
        final optionOriginal = stored.optionOrders[printed][k];
        expect(
          _inOption(
            number,
            k,
            find.text('Câu ${original + 1} đáp án gốc $optionOriginal'),
          ),
          findsOneWidget,
        );
        expect(
          _inOption(number, k, find.byIcon(Icons.check)),
          k == stored.answerKey[printed] ? findsOneWidget : findsNothing,
          reason: 'question $number option $k',
        );
      }
    }

    // "Hiện câu gốc" off hides the original numbers.
    await tester.tap(find.byKey(const Key('variantPreviewShowOriginal')));
    await settle(tester);
    expect(
      find.byKey(const ValueKey('variantPreviewOriginal-1')),
      findsNothing,
    );
  });

  testWidgets('journey 2: swiping and the arrows move between codes', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    final v103 = await runDb(tester, () => h.variants.findByCode(set.id, 103));
    await h.openPreview(tester, set.id, 102);

    await tester.fling(
      find.byKey(const Key('variantPreviewPages')),
      const Offset(-300, 0),
      1000,
    );
    await settle(tester);
    expect(find.text('Mã đề 103'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('variantPreviewPage-103')),
        matching: find.text('Nội dung câu ${v103!.questionOrder.first + 1}'),
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('variantPreviewPrevious')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('variantPreviewPrevious')));
    await settle(tester);
    expect(find.text('Mã đề 101'), findsOneWidget);
    // First code: nothing before it.
    final previous = tester.widget<IconButton>(
      find.byKey(const Key('variantPreviewPrevious')),
    );
    expect(previous.onPressed, isNull);
  });

  testWidgets('S09: a card per code opens its preview; the most alike pair '
      'is summed up', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.openTab(tester, set.id);

    for (var code = 101; code <= 104; code++) {
      expect(find.byKey(ValueKey('variant-$code')), findsOneWidget);
    }
    expect(find.text('Bộ đề đã khoá sau khi trộn.'), findsNothing);
    // "Xuất PDF" (US-21) sits above the cards; the summary is under them.
    final summary = find.textContaining(
      RegExp(r'^Hai mã giống nhau nhiều nhất: \d{3} và'),
    );
    await tester.scrollUntilVisible(
      summary,
      100,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('variantListBody')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    expect(summary, findsOneWidget);
    await tester.drag(
      find.byKey(const Key('variantListBody')),
      const Offset(0, 1000),
    );
    await settle(tester);

    await tester.tap(find.byKey(const ValueKey('variant-103')));
    await settle(tester);
    expect(find.text('Mã đề 103'), findsOneWidget);
    expect(find.byKey(const Key('variantPreviewPages')), findsOneWidget);
  });

  testWidgets('journey 3, US-18-AC2: up to six codes fill the width; the '
      'cells are the stored letters', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester, codes: 6);
    final stored = await runDb(
      tester,
      () => h.variants.watchVariants(set.id).first,
    );
    await h.openTab(tester, set.id);
    await tester.tap(find.text('Bảng đáp án'));
    await settle(tester);

    final scroll = tester.state<ScrollableState>(
      find.descendant(
        of: find.byKey(const Key('answerTableScroll')),
        matching: find.byType(Scrollable),
      ),
    );
    expect(scroll.position.maxScrollExtent, 0);
    for (final v in stored) {
      for (final row in [0, 1, 2]) {
        final cell = find.byKey(ValueKey('answerTableCell-$row-${v.code}'));
        expect(
          tester.widget<Text>(cell).data,
          'ABCD'[v.answerKey[row]],
          reason: 'code ${v.code} row $row',
        );
      }
    }
  });

  testWidgets('US-18-AC2: more than six codes scroll sideways and the '
      'question column stays pinned', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester, codes: 9);
    await h.openTab(tester, set.id);
    await tester.tap(find.text('Bảng đáp án'));
    await settle(tester);

    final scroll = tester.state<ScrollableState>(
      find.descendant(
        of: find.byKey(const Key('answerTableScroll')),
        matching: find.byType(Scrollable),
      ),
    );
    expect(scroll.position.maxScrollExtent, greaterThan(0));
    final screenRight =
        tester.view.physicalSize.width / tester.view.devicePixelRatio;
    final row1 = find.text('Câu 1');
    final pinnedBefore = tester.getTopLeft(row1);
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('answerTableCode-109'))).dx,
      greaterThanOrEqualTo(screenRight),
    );

    await tester.drag(
      find.byKey(const Key('answerTableScroll')),
      const Offset(-600, 0),
    );
    await settle(tester);

    expect(tester.getTopLeft(row1), pinnedBefore);
    final last = tester.getRect(
      find.byKey(const ValueKey('answerTableCode-109')),
    );
    expect(last.right, lessThanOrEqualTo(screenRight));
    // The first code slid under the pinned column.
    expect(
      tester.getTopLeft(find.byKey(const ValueKey('answerTableCode-101'))).dx,
      lessThan(
        tester.getTopRight(find.byKey(const Key('answerTableQuestions'))).dx,
      ),
    );
  });

  testWidgets('journey 4, US-18-AC3: "Chia sẻ bảng đáp án" shares an A4 PNG', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.openTab(tester, set.id);
    await tester.tap(find.text('Bảng đáp án'));
    await settle(tester);

    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('answerTableShare')));
      for (var i = 0; i < 50 && h.shared.calls.isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
    });
    await settle(tester);

    expect(h.shared.calls, hasLength(1));
    final call = h.shared.calls.single;
    expect(call.names, ['bang-dap-an.png']);
    final layout = AnswerTableImageLayout.plan(
      questionCount: _questions,
      codeCount: 4,
    );
    final image = img.decodePng(call.pngs.single)!;
    expect(image.width, layout.widthPx.toInt());
    expect(image.height, layout.heightPx.toInt());
    expect(find.text('Không tạo được ảnh bảng đáp án. Thử lại.'), findsNothing);
  });

  testWidgets('a failed share says so', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(h.db),
          imageSharerProvider.overrideWithValue(
            (pngs, names, origin) async => throw StateError('no share sheet'),
          ),
        ],
        child: const BodeApp(),
      ),
    );
    await settle(tester);
    ProviderScope.containerOf(tester.element(find.byType(BodeApp)))
        .read(appRouterProvider)
        .push(AppRoutes.examSetQuestions(set.id));
    await settle(tester);
    await tester.tap(find.text('Mã đề'));
    await settle(tester);
    await tester.tap(find.text('Bảng đáp án'));
    await settle(tester);

    await tester.runAsync(() async {
      await tester.tap(find.byKey(const Key('answerTableShare')));
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await settle(tester);

    expect(
      find.text('Không tạo được ảnh bảng đáp án. Thử lại.'),
      findsOneWidget,
    );
  });

  testWidgets('a variant that does not fit the questions shows an error, '
      'not a guess', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester, codes: 1);
    await tester.runAsync(
      () => h.variants.addVariants(set.id, [
        VariantDraft(
          code: 102,
          seed: 7,
          questionOrder: [for (var i = 0; i < _questions; i++) i + 40],
          optionOrders: List.filled(_questions, [0, 1, 2, 3]),
          answerKey: List.filled(_questions, 0),
          contentHash: 'hash',
        ),
      ]),
    );

    await h.openPreview(tester, set.id, 102);

    expect(find.text('Mã đề không khớp bộ đề'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('variantPreviewQuestion-1')),
      findsNothing,
    );
  });

  for (final (name, open)
      in <(String, Future<void> Function(WidgetTester, _Harness, String))>[
        ('list', (t, h, id) => h.openTab(t, id)),
        (
          'answer table',
          (t, h, id) async {
            await h.openTab(t, id);
            await t.tap(find.text('Bảng đáp án'));
            await settle(t);
          },
        ),
        ('preview', (t, h, id) => h.openPreview(t, id, 101)),
      ]) {
    testWidgets('the $name fits a 320 dp phone at text scale 2.0', (
      tester,
    ) async {
      setPhone(tester, logicalSize: const Size(320, 640), textScale: 2);
      final h = _Harness();
      addTearDown(h.db.close);
      final set = await h.seed(tester, codes: 8);

      await open(tester, h, set.id);

      expect(tester.takeException(), isNull);
      // The app bar title of the exam set may be cut; the content may not.
      expectNoClippedText(
        tester,
        within: find.byKey(
          Key(name == 'preview' ? 'variantPreviewPages' : 'variantListBody'),
        ),
      );
    });
  }
}
