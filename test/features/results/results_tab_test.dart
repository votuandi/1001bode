import 'package:bode1001/data/repositories/roster_repository.dart';

import 'dart:async';

import 'package:bode1001/ui/app_button.dart';
import 'package:bode1001/domain/results.dart';
import 'package:bode1001/domain/grading.dart';

import 'dart:convert';
import 'dart:typed_data';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/router.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/submission_repository.dart';
import 'package:bode1001/data/repositories/variant_repository.dart';
import 'package:bode1001/data/submission_images.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/score_export.dart';
import 'package:bode1001/domain/sheet_review.dart';
import 'package:bode1001/domain/submission.dart';
import 'package:bode1001/domain/variant.dart';
import 'package:bode1001/features/grading/submission_recorder.dart';
import 'package:bode1001/features/results/results_tab.dart';
import 'package:bode1001/features/results/score_export_sheet.dart';
import 'package:bode1001/ui/undo_snack_bar.dart';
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

final _now = DateTime(2026, 12, 19, 15);

/// Records which pictures were deleted instead of touching the disk.
class _Images extends SubmissionImageStore {
  final deleted = <String>[];

  @override
  Future<String> save(Uint8List jpeg) async => 'submission_images/x.jpg';

  @override
  Future<void> delete(String path) async => deleted.add(path);
}

class _Harness {
  _Harness() : db = openTestDatabase() {
    examSets = ExamSetRepository(db);
    variants = VariantRepository(db);
    submissions = SubmissionRepository(db);
  }

  final AppDatabase db;
  final images = _Images();
  late final ExamSetRepository examSets;
  late final VariantRepository variants;
  late final SubmissionRepository submissions;
  final variantIds = <int, String>{};

  /// Files handed to the share sheet: name, MIME type and bytes.
  final shared = <(String, String, Uint8List)>[];

  /// A locked set, 10 points, with variants 101–104.
  Future<ExamSet> seed(
    WidgetTester tester, {
    bool shuffled = true,
  }) async => (await tester.runAsync(() async {
    final set = await examSets.createExamSet(
      title: 'Kiểm tra 15 phút – Chương 1',
      subject: 'Toán',
      questionCount: 2,
    );
    for (var i = 0; i < 2; i++) {
      await examSets.addQuestion(set.id, content: 'Câu $i', options: _options);
    }
    if (!shuffled) return set;
    final saved = await variants.addVariants(set.id, [
      for (final code in [101, 102, 103, 104])
        VariantDraft(
          code: code,
          seed: code,
          questionOrder: const [0, 1],
          optionOrders: const [
            [0, 1, 2, 3],
            [0, 1, 2, 3],
          ],
          answerKey: const [0, 0],
          contentHash: 'h',
        ),
    ]);
    for (final v in saved) {
      variantIds[v.code] = v.id;
    }
    final stored = (await examSets.getExamSet(set.id))!;
    await examSets.updateExamSet(stored.copyWith(status: ExamSetStatus.locked));
    return stored;
  }))!;

  Future<Submission> add(
    WidgetTester tester, {
    String? student,
    int code = 101,
    double? score,
    SubmissionStatus status = SubmissionStatus.auto,
    int minute = 0,
    String? image,
  }) async => (await runDb(
    tester,
    () => submissions.addSubmission(
      SubmissionDraft(
        variantId: variantIds[code]!,
        studentCode: student,
        rawMarks: const [],
        score: score,
        status: status,
        imagePath: image,
        scannedAt: DateTime(2026, 12, 19, 14, minute),
      ),
    ),
  ));

  /// The five sheets of C04.
  Future<void> addFive(WidgetTester tester) async {
    await add(tester, student: '012345', code: 102, score: 8.5, minute: 32);
    await add(
      tester,
      student: '012347',
      code: 104,
      score: 6,
      status: SubmissionStatus.needsReview,
      minute: 35,
      image: 'submission_images/b.jpg',
    );
    await add(
      tester,
      student: '012339',
      score: 7.5,
      status: SubmissionStatus.edited,
      minute: 31,
    );
    await add(tester, student: '452352', code: 103, score: 10, minute: 30);
    await add(tester, student: '012341', code: 102, score: 3.5, minute: 28);
  }

  Future<void> open(
    WidgetTester tester,
    String examSetId, {
    Stream<List<GradedSubmission>>? results,
  }) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          if (results != null)
            examSetResultsProvider(examSetId).overrideWith((ref) => results),
          submissionImageStoreProvider.overrideWithValue(images),
          clockProvider.overrideWithValue(() => _now),
          scoreFileSharerProvider.overrideWithValue(
            (bytes, name, mime, _) async => shared.add((name, mime, bytes)),
          ),
        ],
        child: const BodeApp(),
      ),
    );
    await settle(tester);
    ProviderScope.containerOf(tester.element(find.byType(BodeApp)))
        .read(appRouterProvider)
        .push(AppRoutes.examSetQuestions(examSetId));
    await settle(tester);
    await tester.tap(find.textContaining('Kết quả'));
    await settle(tester);
  }

  Future<int> count(WidgetTester tester, String examSetId) async =>
      (await runDb(
        tester,
        () => submissions.watchResults(examSetId).first,
      )).length;
}

String _summary(WidgetTester tester) {
  final node = tester.getSemantics(
    find.byKey(const Key('resultsSummaryCount')),
  );
  // The tile sits under the row that carries the label.
  var n = node;
  while (n.parent != null && !n.label.contains('bài ·')) {
    n = n.parent!;
  }
  return n.label;
}

Finder _student(String code) => find.text('SBD $code', skipOffstage: false);

/// Student-number lines of every built row, on screen or in the cache area.
Finder _rows() => find.textContaining(RegExp(r'^SBD \d'), skipOffstage: false);

List<String> _order(WidgetTester tester) {
  double top(Element e) =>
      (e.renderObject! as RenderBox).localToGlobal(Offset.zero).dy;
  final rows = _rows().evaluate().toList()
    ..sort((a, b) => top(a).compareTo(top(b)));
  return [for (final e in rows) (e.widget as Text).data!.substring(4)];
}

Future<void> _tap(WidgetTester tester, String key) async {
  final target = find.byKey(Key(key));
  // Centred, so the bottom bar never covers it.
  unawaited(Scrollable.ensureVisible(tester.element(target), alignment: 0.5));
  await settle(tester);
  await tester.tap(target);
  await settle(tester);
}

void main() {
  testWidgets('US-44 choose code explicitly before grading a blank sheet', (
    tester,
  ) async {
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await runDb(
      tester,
      () => h.submissions.queueForReview(
        setId: set.id,
        studentCode: '123456',
        rawMarks: const [
          [1, 0, 0, 0],
          [1, 0, 0, 0],
        ],
        answers: const [SheetAnswer(choice: 0), SheetAnswer(choice: 0)],
        imagePath: null,
        scannedAt: _now,
        blankCode: true,
      ),
    );
    await h.open(tester, set.id);
    await tester.tap(find.text('Chưa tô mã đề'));
    await settle(tester);
    expect(find.text('Chọn mã đề'), findsOneWidget);
    await tester.tap(find.text('Mã 103'));
    await settle(tester);
    final saved = await runDb(
      tester,
      () => h.submissions.watchResults(set.id).first,
    );
    expect(saved.single.variantCode, 103);
    expect(saved.single.submission.status, SubmissionStatus.needsReview);
  });
  testWidgets(
    'US-42-AC1/2 statistics show original options and pending count',
    (tester) async {
      setPhone(tester);
      final h = _Harness();
      addTearDown(h.db.close);
      final set = await h.seed(tester);
      await h.add(tester, score: 10, status: SubmissionStatus.needsReview);
      await runDb(
        tester,
        () => h.submissions.addSubmission(
          SubmissionDraft(
            variantId: h.variantIds[102]!,
            rawMarks: const [],
            machineAnswers: const [
              SheetAnswer(choice: 1),
              SheetAnswer(choice: 0),
            ],
            score: 5,
            status: SubmissionStatus.auto,
            scannedAt: _now,
          ),
        ),
      );
      await h.open(tester, set.id);
      await tester.tap(find.text('Thống kê'));
      await settle(tester);
      expect(find.text('Chưa tính 1 bài cần xem lại.'), findsOneWidget);
      expect(find.text('Mã đề 102 · TB 5'), findsOneWidget);
      await _tap(tester, 'hardest-0');
      expect(find.text('Câu 0'), findsOneWidget);
      expect(find.text('B · 100%'), findsOneWidget);
    },
  );
  testWidgets('US-42 pending only, narrow screen', (tester) async {
    await loadAppFonts();
    setPhone(tester, logicalSize: const Size(320, 640), textScale: 2);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.add(tester, score: 10, status: SubmissionStatus.needsReview);
    await h.open(tester, set.id);
    await tester.tap(find.text('Thống kê'));
    await settle(tester);
    expect(find.text('Chưa có bài đủ dữ liệu để thống kê.'), findsOneWidget);
    expectNoClippedText(tester, within: find.byType(ResultsTab));
  });

  testWidgets('journey 1: totals, banner, chips and rows', (tester) async {
    await loadAppFonts();
    setPhone(tester);
    final semantics = tester.ensureSemantics();
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.addFive(tester);
    await h.open(tester, set.id);

    expect(find.text('Kết quả 5'), findsOneWidget);
    expect(
      _summary(tester),
      '5 bài · TB 7,1 · Cao nhất 10 · Thấp nhất 3,5 · 1 bài cần xem lại',
    );
    expect(find.text('7,1'), findsOneWidget);
    expect(find.text('1 bài cần xem lại trước khi xuất điểm.'), findsOneWidget);
    expect(find.text('Tất cả 5'), findsOneWidget);
    expect(find.text('Cần xem lại 1'), findsOneWidget);
    for (final code in [101, 102, 103, 104]) {
      expect(find.text('Mã $code'), findsOneWidget);
    }
    expect(find.text('Mã 104 · 14:35'), findsOneWidget);
    expect(find.text('Tự động', skipOffstage: false), findsNWidgets(3));
    expect(find.text('Đã sửa'), findsOneWidget);
    expect(find.text('Chấm tiếp'), findsOneWidget);
    // Newest first.
    expect(_order(tester), ['012347', '012345', '012339', '452352', '012341']);
    semantics.dispose();
  });

  testWidgets('US-26-AC1 totals follow a new sheet and a fixed one', (
    tester,
  ) async {
    await loadAppFonts();
    setPhone(tester);
    final semantics = tester.ensureSemantics();
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.addFive(tester);
    await h.open(tester, set.id);

    final added = await h.add(
      tester,
      student: '099999',
      score: 2.5,
      minute: 40,
    );
    await settle(tester);
    expect(
      _summary(tester),
      '6 bài · TB 6,3 · Cao nhất 10 · Thấp nhất 2,5 · 1 bài cần xem lại',
    );
    expect(find.text('Kết quả 6'), findsOneWidget);

    await runDb(
      tester,
      () => h.submissions.saveReview(
        added.id,
        SheetReviewSave(
          studentCode: added.studentCode,
          manualAnswers: null,
          score: 9,
          correctCount: 9,
          status: SubmissionStatus.needsReview,
        ),
      ),
    );
    await settle(tester);
    expect(
      _summary(tester),
      '6 bài · TB 7,4 · Cao nhất 10 · Thấp nhất 3,5 · 2 bài cần xem lại',
    );
    expect(find.text('Cần xem lại 2'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('journey 2: "Cần xem lại" keeps only those, with the label', (
    tester,
  ) async {
    await loadAppFonts();
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.addFive(tester);
    await h.open(tester, set.id);

    await _tap(tester, 'resultsFilterReview');
    expect(_order(tester), ['012347']);
    expect(find.text('Cần xem lại'), findsOneWidget);

    await _tap(tester, 'resultsFilterAll');
    expect(_order(tester), hasLength(5));

    await _tap(tester, 'resultsReviewShow');
    expect(_order(tester), ['012347']);
  });

  testWidgets('filter by variant code, combined with the status', (
    tester,
  ) async {
    await loadAppFonts();
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.addFive(tester);
    await h.open(tester, set.id);

    await _tap(tester, 'resultsFilterCode-102');
    expect(_order(tester), ['012345', '012341']);

    await _tap(tester, 'resultsFilterReview');
    expect(_order(tester), isEmpty);
    expect(find.text('Không có bài phù hợp'), findsOneWidget);

    await _tap(tester, 'resultsClearFilters');
    expect(_order(tester), hasLength(5));
  });

  testWidgets('journey 3: sort by score low to high and others', (
    tester,
  ) async {
    await loadAppFonts();
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.addFive(tester);
    await h.open(tester, set.id);

    Future<void> sortBy(String name) async {
      await _tap(tester, 'resultsSort');
      await tester.tap(find.byKey(Key('resultsSort-$name')));
      await settle(tester);
    }

    await sortBy('scoreLow');
    expect(_order(tester), ['012341', '012347', '012339', '012345', '452352']);
    expect(find.text('Điểm thấp'), findsOneWidget);

    await sortBy('scoreHigh');
    expect(_order(tester), ['452352', '012345', '012339', '012347', '012341']);

    await sortBy('studentCode');
    expect(_order(tester), ['012339', '012341', '012345', '012347', '452352']);
  });

  testWidgets('journey 4: searching "0123" keeps student numbers with it', (
    tester,
  ) async {
    await loadAppFonts();
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.addFive(tester);
    await h.open(tester, set.id);

    await tester.enterText(find.byKey(const Key('resultsSearch')), '0123');
    await settle(tester);
    expect(_order(tester), ['012347', '012345', '012339', '012341']);
    expect(_student('452352'), findsNothing);
  });

  testWidgets('journey 5 / US-26-AC3: delete removes the row and, once undo '
      'expires, its picture', (tester) async {
    await loadAppFonts();
    setPhone(tester);
    final semantics = tester.ensureSemantics();
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.addFive(tester);
    await h.open(tester, set.id);

    await tester.fling(_student('012347'), const Offset(-500, 0), 1000);
    await settle(tester);

    expect(_student('012347'), findsNothing);
    expect(find.text('Đã xoá 1 bài'), findsOneWidget);
    expect(find.text('Hoàn tác'), findsOneWidget);
    expect(await h.count(tester, set.id), 4);
    expect(_summary(tester), startsWith('4 bài · TB 7,4'));
    expect(h.images.deleted, isEmpty, reason: 'undo is still possible');

    await tester.pump(undoSnackBarDuration + const Duration(seconds: 1));
    await settle(tester);
    expect(h.images.deleted, ['submission_images/b.jpg']);
    semantics.dispose();
  });

  testWidgets('US-26-AC3 undo puts the sheet back and keeps its picture', (
    tester,
  ) async {
    await loadAppFonts();
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.addFive(tester);
    await h.open(tester, set.id);

    await tester.fling(_student('012347'), const Offset(-500, 0), 1000);
    await settle(tester);
    await tester.tap(find.text('Hoàn tác'));
    await settle(tester);

    expect(_student('012347'), findsOneWidget);
    expect(await h.count(tester, set.id), 5);
    await tester.pump(undoSnackBarDuration + const Duration(seconds: 1));
    await settle(tester);
    expect(h.images.deleted, isEmpty);
  });

  testWidgets('journey 6: no sheets yet offers "Bắt đầu chấm"', (tester) async {
    await loadAppFonts();
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.open(tester, set.id);

    expect(find.text('Chưa có bài nào được chấm'), findsOneWidget);
    expect(find.text('Chấm tiếp'), findsNothing);
    await _tap(tester, 'resultsStartGrading');
    expect(find.text('Chưa có bài nào được chấm'), findsNothing);
  });

  testWidgets('a draft set without variants has no grading button', (
    tester,
  ) async {
    await loadAppFonts();
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester, shuffled: false);
    await h.open(tester, set.id);

    expect(find.text('Chưa có bài nào được chấm'), findsOneWidget);
    expect(find.byKey(const Key('resultsStartGrading')), findsNothing);
  });

  testWidgets('US-26-AC2 500 sheets: rows are built lazily and the list '
      'scrolls to the last one', (tester) async {
    await loadAppFonts();
    setPhone(tester);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await runDb(tester, () async {
      for (var i = 0; i < 500; i++) {
        await h.submissions.addSubmission(
          SubmissionDraft(
            variantId: h.variantIds[101 + i % 4]!,
            studentCode: (100000 + i).toString(),
            rawMarks: const [],
            score: (i % 41) / 4,
            status: i % 25 == 0
                ? SubmissionStatus.needsReview
                : SubmissionStatus.auto,
            scannedAt: DateTime(2026, 12, 19, 8).add(Duration(minutes: i)),
          ),
        );
      }
    });
    await h.open(tester, set.id);

    expect(find.text('Kết quả 500'), findsOneWidget);
    // Only what fits on screen (plus the cache area) is built.
    final built = _rows().evaluate().length;
    expect(built, lessThan(30));

    final list = find.byKey(const Key('resultsList'));
    for (var i = 0; i < 200 && _student('100000').evaluate().isEmpty; i++) {
      await tester.fling(list, const Offset(0, -3000), 8000);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
    }
    expect(_student('100000'), findsOneWidget, reason: 'oldest is last');
    expect(tester.takeException(), isNull);
    expect(_rows().evaluate().length, lessThan(30));
  });

  testWidgets('no text is cut at 320 dp and text size 200%', (tester) async {
    await loadAppFonts();
    setPhone(tester, logicalSize: const Size(320, 640), textScale: 2);
    final h = _Harness();
    addTearDown(h.db.close);
    final set = await h.seed(tester);
    await h.addFive(tester);
    await h.open(tester, set.id);

    expect(tester.takeException(), isNull);
    // The app bar title of the exam set may be cut; the results may not.
    expectNoClippedText(tester, within: find.byType(ResultsTab));
    expectNoClippedText(tester, within: find.byType(ResultsBottomBar));
  });

  group('US-29 export', () {
    Future<void> openSheet(WidgetTester tester) async {
      await tester.tap(find.text('Xuất Excel'));
      await settle(tester);
      expect(find.text('Xuất điểm'), findsOneWidget);
      expect(find.text('Excel (.xlsx)'), findsOneWidget);
      expect(find.text('CSV'), findsOneWidget);
      expect(find.text('Kèm đáp án từng câu'), findsOneWidget);
    }

    for (final state in ['loading', 'error', 'empty']) {
      testWidgets('US-41-R1 export when results are $state', (tester) async {
        await loadAppFonts();
        setPhone(tester);
        final h = _Harness();
        addTearDown(h.db.close);
        final set = await h.seed(tester);
        await runDb(tester, () async {
          final repo = RosterRepository(h.db);
          final id = await repo.save(null, '10A1', [('012345', 'An')]);
          await repo.link(set.id, {id});
        });
        if (state != 'empty') await h.add(tester, student: '012345', score: 8);
        final source = StreamController<List<GradedSubmission>>.broadcast();
        addTearDown(() {
          unawaited(source.close());
        });
        await h.open(
          tester,
          set.id,
          results: state == 'empty' ? null : source.stream,
        );
        if (state == 'error') {
          source.addError(StateError('read failed'));
          await settle(tester);
        }
        if (state != 'empty') {
          expect(
            tester
                .widget<AppButton>(find.widgetWithText(AppButton, 'Xuất Excel'))
                .onPressed,
            isNull,
          );
          expect(h.shared, isEmpty);
        } else {
          await openSheet(tester);
          await tester.tap(find.byKey(const Key('scoreExport-csv')));
          await settle(tester);
          await tester.tap(find.byKey(const Key('scoreExportSubmit')));
          await settle(tester);
          expect(
            utf8.decode(h.shared.single.$3),
            contains('012345,An,,,,Chưa có bài,'),
          );
        }
      });
    }
    testWidgets('US-29-AC3 warns about sheets to review before exporting', (
      tester,
    ) async {
      await loadAppFonts();
      setPhone(tester);
      final h = _Harness();
      addTearDown(h.db.close);
      final set = await h.seed(tester);
      await h.addFive(tester);
      await h.add(
        tester,
        student: '012350',
        score: 5,
        status: SubmissionStatus.needsReview,
        minute: 36,
      );
      await h.open(tester, set.id);

      await openSheet(tester);
      await tester.tap(find.byKey(const Key('scoreExportSubmit')));
      await settle(tester);
      expect(find.text('Còn 2 bài cần xem lại. Vẫn xuất?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('scoreExportReviewCancel')));
      await settle(tester);
      expect(h.shared, isEmpty, reason: 'cancel exports nothing');

      await openSheet(tester);
      await tester.tap(find.byKey(const Key('scoreExportSubmit')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('scoreExportReviewConfirm')));
      await settle(tester);
      expect(h.shared, hasLength(1));
      final (name, mime, bytes) = h.shared.single;
      expect(name, 'KiemTra15PhutChuong1_Toan_diem.xlsx');
      expect(mime, ScoreExportFormat.xlsx.mimeType);
      // A zip (the .xlsx container).
      expect(bytes.sublist(0, 2), [0x50, 0x4B]);
    });

    testWidgets(
      'US-41-AC2 named and missing pupils appear in results and CSV',
      (tester) async {
        await loadAppFonts();
        setPhone(tester);
        final h = _Harness();
        addTearDown(h.db.close);
        final set = await h.seed(tester);
        await runDb(tester, () async {
          final repo = RosterRepository(h.db);
          final a = await repo.save(null, '10A1', [('012345', 'An')]);
          final b = await repo.save(null, '10A2', [('012346', 'Bình')]);
          await repo.link(set.id, {a, b});
        });
        await h.add(tester, student: '012345', score: 8);
        await h.open(tester, set.id);
        await tester.tap(find.text('Chưa có bài: 1 em'));
        await settle(tester);
        expect(find.text('Bình'), findsOneWidget);
        await openSheet(tester);
        await tester.tap(find.byKey(const Key('scoreExport-csv')));
        await settle(tester);
        await tester.tap(find.byKey(const Key('scoreExportSubmit')));
        await settle(tester);
        final csv = utf8.decode(h.shared.single.$3);
        expect(csv, contains('012345,An,101,,8,'));
        expect(csv, contains('012346,Bình,,,,Chưa có bài,'));
      },
    );
    testWidgets('US-29-AC1 CSV with BOM, no warning when all are checked', (
      tester,
    ) async {
      await loadAppFonts();
      setPhone(tester);
      final h = _Harness();
      addTearDown(h.db.close);
      final set = await h.seed(tester);
      await h.add(tester, student: '012345', code: 102, score: 8.5);
      await h.add(tester, student: '012341', score: 3.5, minute: 1);
      await h.open(tester, set.id);

      await openSheet(tester);
      await tester.tap(find.byKey(const Key('scoreExport-csv')));
      await settle(tester);
      await tester.tap(find.byKey(const Key('scoreExportSubmit')));
      await settle(tester);
      expect(find.byKey(const Key('scoreExportReviewDialog')), findsNothing);
      final (name, mime, bytes) = h.shared.single;
      expect(name, 'KiemTra15PhutChuong1_Toan_diem.csv');
      expect(mime, 'text/csv');
      expect(bytes.sublist(0, 3), [0xEF, 0xBB, 0xBF]);
      final lines = utf8.decode(bytes.sublist(3)).split('\r\n');
      expect(lines[0], startsWith('STT,SBD,Họ tên,Mã đề'));
      // Sorted by student number; the score is a number (US-29-AC2).
      expect(lines[1], startsWith('1,012341,,101,,3.5,Tự động,'));
      expect(lines[2], startsWith('2,012345,,102,,8.5,Tự động,'));
    });

    testWidgets('sheet fits at 320 dp and text size 200%', (tester) async {
      await loadAppFonts();
      setPhone(tester, logicalSize: const Size(320, 640), textScale: 2);
      final h = _Harness();
      addTearDown(h.db.close);
      final set = await h.seed(tester);
      await h.addFive(tester);
      await h.open(tester, set.id);

      await tester.tap(find.text('Xuất Excel'));
      await settle(tester);
      expect(tester.takeException(), isNull);
      expectNoClippedText(tester, within: find.byType(ScoreExportSheet));
    });
  });
}
