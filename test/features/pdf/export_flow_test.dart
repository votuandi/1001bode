import 'dart:async';
import 'dart:io';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/router.dart';
import 'package:bode1001/core/pdf/exam_package_pdf.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/settings_repository.dart';
import 'package:bode1001/data/repositories/variant_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/features/pdf/export/export_options.dart';
import 'package:bode1001/features/pdf/export/pdf_exporter.dart';
import 'package:bode1001/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/layout_checks.dart';
import '../../support/test_database.dart';

const _stem = 'KiemTra15Phut_Toan_Lop10';

SavedPdf _saved(ExportedPdfKind kind, String name, {int copies = 1}) =>
    SavedPdf(
      kind: kind,
      fileName: name,
      path: '/cache/$name',
      pageCount: kind == ExportedPdfKind.answerKey ? 1 : 90,
      sizeBytes: kind == ExportedPdfKind.answerKey ? 20 * 1024 : 3355443,
      codes: const [101, 102, 103],
      copies: copies,
    );

/// Records the options and answers when the test says so.
class _FakeExporter extends PdfExporter {
  _FakeExporter(AppDatabase db)
    : super(
        examSets: ExamSetRepository(db),
        variants: VariantRepository(db),
        settings: SettingsRepository(db),
        loadImages: (_) async => const {},
        build: (_, _) async => const [],
        store: ExportFileStore(() async => Directory.systemTemp),
      );

  final calls = <ExportOptions>[];
  void Function(int, int)? progress;
  Completer<List<SavedPdf>>? pending;

  @override
  Future<List<SavedPdf>> export(
    String examSetId,
    ExportOptions options,
    AppLocalizations l10n, {
    void Function(int done, int total)? onProgress,
  }) {
    calls.add(options);
    progress = onProgress;
    return (pending = Completer()).future;
  }
}

class _FakeActions extends PdfFileActions {
  final printed = <List<String>>[];
  final shared = <List<String>>[];
  final saved = <List<String>>[];

  @override
  Future<void> print(List<SavedPdf> files) async =>
      printed.add([for (final f in files) f.fileName]);

  @override
  Future<void> share(List<SavedPdf> files) async =>
      shared.add([for (final f in files) f.fileName]);

  @override
  Future<bool> save(List<SavedPdf> files) async {
    saved.add([for (final f in files) f.fileName]);
    return true;
  }
}

class _Harness {
  _Harness() : db = openTestDatabase();

  final AppDatabase db;
  late final exporter = _FakeExporter(db);
  final actions = _FakeActions();

  Future<ExamSet> seed(WidgetTester tester) async =>
      (await tester.runAsync(() async {
        final repo = ExamSetRepository(db);
        final set = await repo.createExamSet(
          title: 'Kiểm tra 15 phút',
          subject: 'Toán',
          grade: 10,
          questionCount: 8,
        );
        for (var i = 0; i < 8; i++) {
          await repo.addQuestion(
            set.id,
            content: 'Câu $i',
            options: [
              for (var k = 0; k < 4; k++)
                OptionDraft(content: 'Đáp án $i-$k', isCorrect: k == i % 4),
            ],
          );
        }
        return set;
      }))!;

  Future<void> open(WidgetTester tester, String id) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          variantRepositoryProvider.overrideWithValue(
            VariantRepository(db, newSeed: () => 7),
          ),
          pdfExporterProvider.overrideWithValue(exporter),
          pdfFileActionsProvider.overrideWithValue(actions),
          exportFileStoreProvider.overrideWithValue(
            ExportFileStore(() async => Directory('/nonexistent/exports')),
          ),
        ],
        child: const BodeApp(),
      ),
    );
    await settle(tester);
    ProviderScope.containerOf(tester.element(find.byType(BodeApp)))
        .read(appRouterProvider)
        .push(AppRoutes.examSetQuestions(id));
    await settle(tester);
    // Shuffle four codes; the "Mã đề" tab opens.
    await _tapKey(tester, 'questionListShuffle');
    await _tapKey(tester, 'shuffleCreate');
    await _tap(
      tester,
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Trộn đề'),
      ),
    );
  }
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await settle(tester);
}

Future<void> _tapKey(WidgetTester tester, String key) =>
    _tap(tester, find.byKey(Key(key)));

void main() {
  testWidgets('US-44 chọn in 45 phiếu dùng chung', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.open(tester, set.id);
    await _tapKey(tester, 'blankMenu');
    await _tap(tester, find.text('In phiếu trống'));
    expect(find.text('Dùng chung, học sinh tự tô mã đề'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, '45');
    await settle(tester);
    await _tapKey(tester, 'exportCreate');
    final options = h.exporter.calls.single;
    expect(options.kind, ExamPackageKind.shared);
    expect(options.copies, 45);
    expect(options.includeAnswerKey, isFalse);
  });
  testWidgets('journey 1–4: S12 picks, S13 shows progress then the files; '
      'print, share and save act on them', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.open(tester, set.id);

    await _tapKey(tester, 'variantListExport');
    // Defaults: every code, "Gộp để in", interleaved, answer key on.
    for (final code in [101, 102, 103, 104]) {
      final chip = tester.widget<FilterChip>(
        find.byKey(ValueKey('exportCode-$code')),
      );
      expect(chip.selected, isTrue, reason: '$code');
    }
    expect(find.text('Gộp để in'), findsOneWidget);
    expect(find.text('Số bản mỗi mã'), findsOneWidget);
    expect(
      find.text('101, 102, 103, 104, 101… để em ngồi cạnh khác mã'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<CheckboxListTile>(find.byKey(const Key('exportAnswerKey')))
          .value,
      isTrue,
    );

    await _tap(tester, find.byKey(const ValueKey('exportCode-104')));
    await tester.enterText(
      find.descendant(
        of: find.byKey(const Key('exportCopies')),
        matching: find.byType(TextField),
      ),
      '10',
    );
    await settle(tester);
    await _tapKey(tester, 'exportCreate');

    expect(h.exporter.calls, hasLength(1));
    final options = h.exporter.calls.single;
    expect(options.codes, [101, 102, 103]);
    expect(options.kind, ExamPackageKind.combined);
    expect(options.copies, 10);
    expect(options.interleave, isTrue);
    expect(options.includeAnswerKey, isTrue);

    // Journey 2: progress.
    expect(find.text('Đang tạo 1/3 mã…'), findsOneWidget);
    h.exporter.progress!(3, 3);
    await tester.pump();
    expect(find.text('Đang lưu file…'), findsOneWidget);
    h.exporter.pending!.complete([
      _saved(ExportedPdfKind.combined, '${_stem}_gop_in.pdf', copies: 10),
      _saved(ExportedPdfKind.answerKey, '${_stem}_dap_an.pdf'),
    ]);
    await settle(tester);

    expect(find.text('Đã tạo xong 2 file'), findsOneWidget);
    expect(find.text('3 mã đề × 10 bản, xếp xen kẽ'), findsOneWidget);
    expect(find.text('${_stem}_gop_in.pdf'), findsOneWidget);
    expect(find.text('30 bản · 90 trang · 3,2 MB'), findsOneWidget);
    expect(find.text('1 trang · bảng đáp án 3 mã'), findsOneWidget);
    expect(find.textContaining('tỷ lệ 100%'), findsOneWidget);

    // Journey 3–5.
    await _tapKey(tester, 'exportPrint');
    expect(h.actions.printed, [
      ['${_stem}_gop_in.pdf'],
    ]);
    await _tapKey(tester, 'exportShare');
    expect(h.actions.shared, [
      ['${_stem}_gop_in.pdf', '${_stem}_dap_an.pdf'],
    ]);
    await _tapKey(tester, 'exportSave');
    expect(h.actions.saved, hasLength(1));
    expect(find.text('Đã lưu 2 file vào Download'), findsOneWidget);
  });

  testWidgets('no code picked: "Tạo file PDF" is off; a failed export shows '
      'the error and can be retried', (tester) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.open(tester, set.id);

    await _tapKey(tester, 'variantListExport');
    for (final code in [101, 102, 103, 104]) {
      await _tap(tester, find.byKey(ValueKey('exportCode-$code')));
    }
    expect(find.text('Chọn ít nhất một mã đề'), findsOneWidget);
    final create = find.descendant(
      of: find.byKey(const Key('exportCreate')),
      matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
    );
    expect(tester.widget<ButtonStyleButton>(create).onPressed, isNull);

    await _tap(tester, find.byKey(const ValueKey('exportCode-102')));
    await _tap(tester, find.text('Chỉ phiếu trả lời'));
    expect(find.text('Số bản mỗi mã'), findsNothing);
    await _tapKey(tester, 'exportCreate');
    expect(h.exporter.calls.single.kind, ExamPackageKind.sheetsOnly);
    expect(h.exporter.calls.single.codes, [102]);

    h.exporter.pending!.completeError(StateError('boom'));
    await settle(tester);
    expect(find.text('Không tạo được file PDF'), findsOneWidget);

    await _tapKey(tester, 'exportRetry');
    expect(h.exporter.calls, hasLength(2));
    h.exporter.pending!.complete([
      _saved(ExportedPdfKind.sheets, '${_stem}_phieu_tra_loi.pdf'),
    ]);
    await settle(tester);
    expect(find.text('Đã tạo xong 1 file'), findsOneWidget);
    expect(find.text('Phiếu trả lời của 1 mã đề'), findsOneWidget);
  });
}
