import 'dart:io';
import 'dart:typed_data';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/router.dart';
import 'package:bode1001/core/pdf/exam_package_pdf.dart' show ExamPackageKind;
import 'package:bode1001/core/pdf/exam_paper_pdf.dart' show ExamPaper;
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/settings_repository.dart';
import 'package:bode1001/data/repositories/variant_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/variant.dart';
import 'package:bode1001/features/pdf/exam_paper_providers.dart';
import 'package:bode1001/features/pdf/export/export_options.dart';
import 'package:bode1001/features/pdf/export/pdf_exporter.dart';
import 'package:bode1001/features/pdf/sample_sheet_providers.dart';
import 'package:bode1001/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:material_ui/material_ui.dart';

import '../../support/layout_checks.dart';
import '../../support/test_database.dart';
import '../../support/three_part_set.dart';

const _full = SheetPartCounts(multipleChoice: 2, trueFalse: 2, shortAnswer: 2);

Finder _key(String key) => find.byKey(ValueKey(key));

String _text(WidgetTester tester, String key) =>
    tester.widget<Text>(_key(key)).data!;

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await settle(tester);
}

void main() {
  setUpAll(loadAppFonts);

  late AppDatabase db;
  setUp(() {
    db = openTestDatabase();
    addTearDown(db.close);
  });

  Future<GoRouter> open(
    WidgetTester tester,
    String route, {
    List<Override> overrides = const [],
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        key: UniqueKey(),
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          variantRepositoryProvider.overrideWithValue(
            VariantRepository(db, newSeed: () => 59),
          ),
          exportFileStoreProvider.overrideWithValue(
            ExportFileStore(() async => Directory('/nonexistent/exports')),
          ),
          ...overrides,
        ],
        child: const BodeApp(),
      ),
    );
    await settle(tester);
    final router = ProviderScope.containerOf(
      tester.element(find.byType(BodeApp)),
    ).read(appRouterProvider)..push(route);
    await settle(tester);
    return router;
  }

  Future<List<Variant>> stored(WidgetTester tester, String id) =>
      runDb(tester, () => VariantRepository(db).watchVariants(id).first);

  testWidgets('US-59 journeys 1–3: shuffle four codes, preview 102 with its '
      'parts numbered from 1, and the answer table of all three', (
    tester,
  ) async {
    setPhone(tester);
    final set = await runDb(tester, () => addThreePartSet(db, counts: _full));
    await open(tester, AppRoutes.examSetQuestions(set.id));

    // Journey 1.
    await _tap(tester, _key('questionListShuffle'));
    expect(find.text('Đảo thứ tự đáp án và các ý'), findsOneWidget);
    await _tap(tester, _key('shuffleCreate'));
    // Six questions are few for four codes: said before anything is stored.
    if (find.text('Vẫn tạo').evaluate().isNotEmpty) {
      expect(await stored(tester, set.id), isEmpty);
      await _tap(tester, find.text('Vẫn tạo'));
    }
    await _tap(
      tester,
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Trộn đề'),
      ),
    );
    final variants = await stored(tester, set.id);
    expect(variants.map((v) => v.code), [101, 102, 103, 104]);
    final status = await runDb(
      tester,
      () async => (await ExamSetRepository(db).getExamSet(set.id))!.status,
    );
    expect(status, ExamSetStatus.locked);
    expect(_text(tester, 'variantParts-102'), 'I: 2 · II: 2 · III: 2');
    expect(_key('variantListAdd'), findsOneWidget);

    // Journey 3.
    await _tap(tester, find.text('Bảng đáp án'));
    for (final v in variants) {
      for (var r = 0; r < 2; r++) {
        expect(
          _text(tester, 'answerTableCell-multipleChoice-$r-${v.code}'),
          'ABCD'[v.answerKey[r]],
        );
        expect(
          _text(tester, 'answerTableCell-trueFalse-$r-${v.code}'),
          [for (final t in v.trueFalse!.answerKey[r]) t ? 'Đ' : 'S'].join(' '),
        );
        expect(
          _text(tester, 'answerTableCell-shortAnswer-$r-${v.code}'),
          v.shortAnswer!.answerKey[r].join(' / '),
        );
      }
    }
    expect(_text(tester, 'answerTablePart-trueFalse'), 'Phần II');
    expect(find.text('Câu 1'), findsNWidgets(3));
    expect(find.textContaining('Đ là Đúng, S là Sai'), findsOneWidget);

    // Journey 2.
    await _tap(tester, find.text('Danh sách mã'));
    await _tap(tester, _key('variant-102'));
    final v = variants[1];
    final list = find
        .descendant(
          of: _key('variantPreviewPage-102'),
          matching: find.byType(Scrollable),
        )
        .first;
    Future<void> reveal(String key) async {
      await tester.scrollUntilVisible(_key(key), 120, scrollable: list);
      await tester.pump();
    }

    for (final (part, title, id) in [
      ('multipleChoice', 'Phần I · 4 đáp án', 'I'),
      ('trueFalse', 'Phần II · Đúng/Sai', 'II'),
      ('shortAnswer', 'Phần III · Trả lời ngắn', 'III'),
    ]) {
      await reveal('variantPreviewPart-$part');
      expect(_text(tester, 'variantPreviewPart-$part'), title);
      for (final n in [1, 2]) {
        await reveal('variantPreviewQuestion-$id-$n');
        final card = _key('variantPreviewQuestion-$id-$n');
        expect(
          find.descendant(of: card, matching: find.text('Câu $n')),
          findsOneWidget,
        );
        final (order, first) = switch (part) {
          'multipleChoice' => (v.questionOrder, 0),
          'trueFalse' => (v.trueFalse!.questionOrder, 2),
          _ => (v.shortAnswer!.questionOrder, 4),
        };
        final original = order[n - 1] - first + 1;
        expect(
          _text(tester, 'variantPreviewOriginal-$id-$n'),
          'Câu $original gốc',
        );
        if (part == 'trueFalse') {
          for (final (k, s) in v.trueFalse!.statementOrders[n - 1].indexed) {
            await reveal('variantPreviewOption-$id-$n-$k');
            final row = _key('variantPreviewOption-$id-$n-$k');
            // Statements a and c are written as Đúng.
            for (final text in [
              '${'abcd'[k]})',
              'Ý ${'abcd'[s]}',
              s.isEven ? 'Đúng' : 'Sai',
            ]) {
              expect(
                find.descendant(of: row, matching: find.text(text)),
                findsOneWidget,
              );
            }
          }
        }
        if (part == 'shortAnswer') {
          await reveal('variantPreviewShortAnswer-$id-$n');
          expect(
            _text(tester, 'variantPreviewShortAnswer-$id-$n'),
            original == 1 ? 'Đáp số: 0,5 hoặc 0,50' : 'Đáp số: -12',
          );
        }
      }
    }
  });

  testWidgets('US-59-AC4 "Trộn đề" says what each part lacks and opens the '
      'question to write', (tester) async {
    setPhone(tester);
    final set = await runDb(
      tester,
      () => addThreePartSet(
        db,
        counts: const SheetPartCounts(
          multipleChoice: 2,
          trueFalse: 3,
          shortAnswer: 4,
        ),
      ),
    );
    await open(tester, AppRoutes.examSetQuestions(set.id));
    const lacking = 'Còn thiếu: Phần II 1 câu, Phần III 2 câu.';
    expect(find.text(lacking), findsOneWidget);
    await tester.tap(_key('questionListShuffle'), warnIfMissed: false);
    await settle(tester);
    expect(
      find.descendant(of: find.byType(SnackBar), matching: find.text(lacking)),
      findsOneWidget,
    );
    expect(find.byType(BottomSheet), findsNothing);
    expect(await stored(tester, set.id), isEmpty);
    await _tap(tester, find.text('Đi tới Phần II, câu 3'));
    expect(find.text('Câu 3/3'), findsOneWidget);
  });

  testWidgets('unfinished questions are named besides the missing ones', (
    tester,
  ) async {
    setPhone(tester);
    final set = await runDb(tester, () async {
      final set = await addThreePartSet(
        db,
        counts: const SheetPartCounts(
          multipleChoice: 2,
          trueFalse: 2,
          shortAnswer: 3,
        ),
      );
      await db.customStatement(
        "UPDATE question SET content = '' WHERE position = 0",
      );
      return set;
    });
    await open(tester, AppRoutes.examSetQuestions(set.id));
    expect(
      find.text(
        'Còn thiếu: Phần III 1 câu. Ngoài ra còn 1 câu chưa hoàn chỉnh.',
      ),
      findsOneWidget,
    );
  });

  group('a shuffled "3 phần" set still says it cannot', () {
    late ExamSet set;

    for (final (name, route, title) in [
      (
        'be graded with the camera',
        AppRoutes.gradingCamera,
        'Chưa chấm được bộ đề 3 phần',
      ),
      (
        'be graded from pictures',
        AppRoutes.galleryGrading,
        'Chưa chấm được bộ đề 3 phần',
      ),
      ('show results', AppRoutes.examSetResults, 'Chưa chấm được bộ đề 3 phần'),
      (
        'have its answers fixed',
        AppRoutes.answerFix,
        'Chưa sửa được đáp án bộ đề 3 phần',
      ),
    ]) {
      testWidgets(name, (tester) async {
        setPhone(tester);
        set = await runDb(tester, () => addShuffledThreePartSet(db));
        // The set is known by the time the screen opens, as in the app.
        final router = await open(tester, AppRoutes.examSetQuestions(set.id));
        final files = [XFile('/nowhere.jpg')];
        router.push(route(set.id), extra: files);
        await settle(tester);
        expect(find.text(title), findsOneWidget);
        expect(
          await runDb(tester, () => db.select(db.submissions).get()),
          isEmpty,
        );
      });
    }

    testWidgets('be picked in "Chấm bài"; its menu offers neither grading nor '
        'fixing answers', (tester) async {
      setPhone(tester);
      set = await runDb(tester, () => addShuffledThreePartSet(db));
      final router = await open(tester, AppRoutes.examSetQuestions(set.id));
      await _tap(tester, find.byIcon(Icons.more_vert));
      expect(_key('examSetActionReshuffle'), findsOneWidget);
      expect(_key('examSetActionGrade'), findsNothing);
      expect(_key('examSetActionFixAnswer'), findsNothing);
      await tester.tapAt(const Offset(20, 20));
      await settle(tester);

      router.go(AppRoutes.grading);
      await settle(tester);
      expect(find.text(set.title), findsNothing);
      expect(
        find.textContaining('Bộ đề 3 phần chưa chấm được'),
        findsOneWidget,
      );
    });
  });

  group('US-60: PDFs of a "3 phần" set', () {
    testWidgets('journey 1: "Xuất PDF" and blank sheets are offered and pass '
        'the choice on; grading is still said to be missing', (tester) async {
      setPhone(tester);
      final set = await runDb(tester, () => addShuffledThreePartSet(db));
      final exporter = _RecordingExporter(db);
      final router = await open(
        tester,
        AppRoutes.examSetQuestions(set.id),
        overrides: [pdfExporterProvider.overrideWithValue(exporter)],
      );
      await _tap(tester, find.byType(Tab).at(1));
      expect(
        find.textContaining('Chấm bài sẽ có ở bản cập nhật sau'),
        findsOneWidget,
      );
      expect(_key('variantListAdd'), findsOneWidget);

      await _tap(tester, _key('variantListExport'));
      await _tap(tester, _key('exportCreate'));
      expect(_key('exportDone'), findsOneWidget);
      expect(exporter.calls.last.kind, ExamPackageKind.combined);
      expect(exporter.calls.last.codes, [101, 102]);

      router.pop();
      await settle(tester);
      await _tap(tester, _key('blankMenu'));
      await _tap(tester, find.text('In phiếu trống'));
      await _tap(tester, _key('exportCreate'));
      expect(_key('exportDone'), findsOneWidget);
      expect(exporter.calls.last.kind, ExamPackageKind.shared);
    });

    testWidgets('"Xem PDF" of a code gets its paper with all parts', (
      tester,
    ) async {
      setPhone(tester);
      final set = await runDb(tester, () => addShuffledThreePartSet(db));
      final papers = <ExamPaper>[];
      await open(
        tester,
        AppRoutes.variantPreview(set.id, 102),
        overrides: [
          paperImageLoaderProvider.overrideWithValue(
            (paths) async => {for (final p in paths) p: Uint8List(1)},
          ),
          examPaperRendererProvider.overrideWithValue((paper) async {
            papers.add(paper);
            return Uint8List(1);
          }),
          pdfPreviewBuilderProvider.overrideWithValue((_) => const Text('PDF')),
        ],
      );
      await _tap(tester, _key('variantPreviewPdf'));
      expect(find.text('PDF'), findsOneWidget);
      final questions = papers.single.questions;
      expect([for (final q in questions) q.number], [1, 2, 1, 2, 1, 2]);
      expect(
        [for (final q in questions) q.heading?.title.split('.').first],
        ['PHẦN I', null, 'PHẦN II', null, 'PHẦN III', null],
      );
    });
  });

  testWidgets('list, table and preview fit 320 dp at 2.0 text', (tester) async {
    setPhone(tester, logicalSize: const Size(320, 640), textScale: 2);
    final set = await runDb(
      tester,
      () => addShuffledThreePartSet(db, variants: 7),
    );
    final router = await open(tester, AppRoutes.examSetQuestions(set.id));
    await _tap(tester, find.byType(Tab).at(1));
    expect(tester.takeException(), isNull);
    await _tap(tester, find.text('Bảng đáp án'));
    expect(tester.takeException(), isNull);
    expectNoClippedText(tester, within: _key('variantListBody'));
    router.push(AppRoutes.variantPreview(set.id, 101));
    await settle(tester);
    final page = _key('variantPreviewPage-101');
    for (var i = 0; i < 8; i++) {
      await tester.drag(page, const Offset(0, -500));
      await tester.pump();
      expect(tester.takeException(), isNull);
      expectNoClippedText(tester, within: page);
    }
    expect(_key('variantPreviewShortAnswer-III-2'), findsOneWidget);
  });
}

class _RecordingExporter extends PdfExporter {
  _RecordingExporter(AppDatabase db)
    : super(
        examSets: ExamSetRepository(db),
        variants: VariantRepository(db),
        settings: SettingsRepository(db),
        loadImages: (_) async => const {},
        build: (_, _) async => const [],
        store: ExportFileStore(() async => Directory('/nonexistent/exports')),
      );

  final calls = <ExportOptions>[];

  @override
  Future<List<SavedPdf>> export(
    String examSetId,
    ExportOptions options,
    AppLocalizations l10n, {
    void Function(int done, int total)? onProgress,
  }) async {
    calls.add(options);
    return const [];
  }
}
