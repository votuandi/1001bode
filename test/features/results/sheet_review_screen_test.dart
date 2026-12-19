import 'dart:async';
import 'dart:io';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/router.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/submission_repository.dart';
import 'package:bode1001/data/repositories/variant_repository.dart';
import 'package:bode1001/data/submission_images.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/grading.dart';
import 'package:bode1001/domain/submission.dart';
import 'package:bode1001/domain/variant.dart';
import 'package:bode1001/features/grading/submission_recorder.dart';
import 'package:bode1001/features/results/sheet_review_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import '../../support/layout_checks.dart';
import '../../support/test_database.dart';

const _review = SheetAnswer(needsReview: true);

/// 20 questions, key all A. The machine read Q4 and Q12 as B, was unsure
/// of Q7 and saw several marks on Q15: 16 right, 8 points.
final _machine = [
  for (var i = 0; i < 20; i++)
    switch (i) {
      3 || 11 => const SheetAnswer(choice: 1),
      6 => _review,
      14 => const SheetAnswer(multiple: true),
      _ => const SheetAnswer(choice: 0),
    },
];

/// The same reading with Q7 read as A: nothing unsure, 17 right, 8.5 points.
final _sure = [for (final (i, a) in _machine.indexed) i == 6 ? _a : a];

const _a = SheetAnswer(choice: 0);

final _rawMarks = [
  for (var i = 0; i < 20; i++) [0.9, 0.05, 0.05, 0.05],
];

class _Harness {
  _Harness() : db = openTestDatabase() {
    examSets = ExamSetRepository(db);
    variants = VariantRepository(db);
    submissions = SubmissionRepository(db);
  }

  final AppDatabase db;
  late final ExamSetRepository examSets;
  late final VariantRepository variants;
  late final SubmissionRepository submissions;
  SubmissionImageStore images = SubmissionImageStore(
    baseDirectory: () async => Directory.systemTemp,
  );
  late ExamSet set;
  late String variantId;

  Future<void> seed(WidgetTester tester) async {
    await tester.runAsync(() async {
      set = await examSets.createExamSet(title: 'Kiểm tra 15 phút');
      final [v] = await variants.addVariants(set.id, [
        VariantDraft(
          code: 104,
          seed: 104,
          questionOrder: List.generate(20, (i) => i),
          optionOrders: List.generate(20, (_) => const [0, 1, 2, 3]),
          answerKey: List.filled(20, 0),
          contentHash: 'h',
        ),
      ]);
      variantId = v.id;
      await examSets.updateExamSet(set.copyWith(status: ExamSetStatus.locked));
    });
  }

  Future<Submission> add(
    WidgetTester tester, {
    String? student = '012347',
    SubmissionStatus status = SubmissionStatus.needsReview,
    double score = 8,
    String? image,
    int minute = 0,
    List<SheetAnswer>? machine,
  }) async => (await runDb(
    tester,
    () => submissions.addSubmission(
      SubmissionDraft(
        variantId: variantId,
        studentCode: student,
        rawMarks: _rawMarks,
        score: score,
        correctCount: 16,
        status: status,
        imagePath: image,
        scannedAt: DateTime(2026, 12, 19, 14, minute),
        machineAnswers: machine ?? _machine,
      ),
    ),
  ));

  Future<Submission> stored(WidgetTester tester, String id) async =>
      (await runDb(tester, () => submissions.getForReview(id)))!.submission;

  /// Opens the "Kết quả" tab, then the sheet of [student].
  Future<void> open(WidgetTester tester, {String student = '012347'}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          submissionImageStoreProvider.overrideWithValue(images),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 19, 15)),
        ],
        child: const BodeApp(),
      ),
    );
    await settle(tester);
    ProviderScope.containerOf(tester.element(find.byType(BodeApp)))
        .read(appRouterProvider)
        .push(AppRoutes.examSetQuestions(set.id));
    await settle(tester);
    await tester.tap(find.textContaining('Kết quả'));
    await settle(tester);
    await _reveal(tester, find.text('SBD $student'), const Key('resultsList'));
    await tester.tap(find.text('SBD $student'));
    await settle(tester);
    expect(find.byType(SheetReviewScreen), findsOneWidget);
  }
}

/// The spoken score; scrolls back to the top card first.
Future<String> _score(WidgetTester tester) async {
  final score = find.byKey(const Key('reviewScore'));
  if (score.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      score,
      -200,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('sheetReviewList')),
            matching: find.byType(Scrollable),
          )
          .first,
      maxScrolls: 100,
    );
    await settle(tester);
  }
  return tester.getSemantics(score).label;
}

/// Scrolls [target] into the middle of the scrollable [list], built or not.
Future<void> _reveal(WidgetTester tester, Finder target, Key list) async {
  final scrollable = find.descendant(
    of: find.byKey(list),
    matching: find.byType(Scrollable),
  );
  if (target.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      target,
      200,
      scrollable: scrollable.first,
      maxScrolls: 100,
    );
  }
  unawaited(Scrollable.ensureVisible(tester.element(target), alignment: 0.5));
  await settle(tester);
}

Future<void> _tap(WidgetTester tester, String key) async {
  final target = find.byKey(Key(key));
  if (find.byKey(const Key('sheetReviewList')).evaluate().isNotEmpty &&
      key.startsWith('reviewOption')) {
    await _reveal(tester, target, const Key('sheetReviewList'));
  }
  await tester.tap(target);
  await settle(tester);
}

void main() {
  late _Harness h;

  setUp(() => h = _Harness());
  tearDown(() => h.db.close());

  testWidgets('unsure questions come first, score and count shown', (
    tester,
  ) async {
    setPhone(tester);
    await h.seed(tester);
    await h.add(tester);
    await h.open(tester);

    expect(find.text('SBD 012347'), findsOneWidget);
    expect(find.text('Mã đề 104 · Cần xem lại'), findsOneWidget);
    expect(await _score(tester), 'Điểm 8 trên 10');
    expect(find.text('16/20 câu đúng'), findsOneWidget);
    expect(find.text('Cần xem lại · 1 câu'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('reviewCard')),
        matching: find.byKey(const Key('reviewRow-7')),
      ),
      findsOneWidget,
    );
    expect(find.text('Các câu còn lại'), findsOneWidget);
    expect(find.text('Không có ảnh phiếu'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('US-27-AC2 the score changes as soon as a question changes', (
    tester,
  ) async {
    setPhone(tester);
    await h.seed(tester);
    await h.add(tester);
    await h.open(tester);

    await _tap(tester, 'reviewOption-7-A');
    expect(await _score(tester), 'Điểm cũ 8, điểm mới 8,5 trên 10');
    expect(find.text('17/20 câu đúng'), findsOneWidget);

    await _tap(tester, 'reviewOption-12-A');
    expect(await _score(tester), 'Điểm cũ 8, điểm mới 9 trên 10');

    // Tapping the chosen option again leaves the question blank.
    await _tap(tester, 'reviewOption-1-A');
    expect(await _score(tester), 'Điểm cũ 8, điểm mới 8,5 trên 10');
    expect(find.text('17/20 câu đúng'), findsOneWidget);
  });

  testWidgets('US-27-AC1 fixes are saved apart from raw_marks; restore', (
    tester,
  ) async {
    setPhone(tester);
    await h.seed(tester);
    final sheet = await h.add(tester);
    await h.open(tester);

    expect(
      tester
          .widget<TextButton>(find.byKey(const Key('reviewRestore')))
          .onPressed,
      isNull,
    );
    await _tap(tester, 'reviewOption-7-A');
    await tester.enterText(
      find.byKey(const Key('reviewStudentCode')),
      '012346',
    );
    await settle(tester);
    await _tap(tester, 'reviewSave');

    // Back on the list, labelled "Đã sửa".
    expect(find.byType(SheetReviewScreen), findsNothing);
    expect(find.text('SBD 012346'), findsOneWidget);
    expect(find.text('Đã sửa'), findsWidgets);
    var stored = await h.stored(tester, sheet.id);
    expect(stored.status, SubmissionStatus.edited);
    expect(stored.score, 8.5);
    expect(stored.correctCount, 17);
    expect(stored.studentCode, '012346');
    expect(stored.manualAnswers![6], const SheetAnswer(choice: 0));
    expect(stored.rawMarks, _rawMarks);
    expect(stored.machineAnswers, _machine);
    expect(stored.machineStudentCode, '012347');

    // "Khôi phục kết quả máy" brings back the machine result.
    await tester.tap(find.text('SBD 012346'));
    await settle(tester);
    expect(await _score(tester), 'Điểm 8,5 trên 10');
    expect(find.byTooltip('Khôi phục kết quả máy'), findsOneWidget);
    await _tap(tester, 'reviewRestore');
    expect(await _score(tester), 'Điểm cũ 8,5, điểm mới 8 trên 10');
    expect(find.text('012347'), findsOneWidget);
    await _tap(tester, 'reviewSave');
    stored = await h.stored(tester, sheet.id);
    expect(stored.manualAnswers, isNull);
    expect(stored.studentCode, '012347');
    expect(stored.status, SubmissionStatus.needsReview);
    expect(stored.score, 8);
  });

  testWidgets('a student number already used in the set is refused', (
    tester,
  ) async {
    setPhone(tester);
    await h.seed(tester);
    await h.add(tester);
    await h.add(
      tester,
      student: '012345',
      status: SubmissionStatus.auto,
      minute: 1,
    );
    await h.open(tester);

    await tester.enterText(
      find.byKey(const Key('reviewStudentCode')),
      '012345',
    );
    await settle(tester);
    expect(find.text('SBD 012345 đã có trong bộ đề này'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('reviewSave')))
          .onPressed,
      isNull,
    );
    await tester.enterText(find.byKey(const Key('reviewStudentCode')), '0123');
    await settle(tester);
    expect(find.text('Số báo danh gồm 6 chữ số'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('reviewStudentCode')),
      '012346',
    );
    await settle(tester);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('reviewSave')))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('"Xác nhận đúng" marks the sheet auto without a new score', (
    tester,
  ) async {
    setPhone(tester);
    await h.seed(tester);
    final sheet = await h.add(tester, machine: _sure, score: 8.5);
    await h.open(tester);

    await _tap(tester, 'reviewConfirm');
    expect(find.byType(SheetReviewScreen), findsNothing);
    final stored = await h.stored(tester, sheet.id);
    expect(stored.status, SubmissionStatus.auto);
    expect(stored.score, 8.5);
    expect(stored.manualAnswers, isNull);
  });

  testWidgets('rule 2: an unsure question left blocks "Xác nhận đúng" and '
      'keeps the sheet to review', (tester) async {
    setPhone(tester);
    await h.seed(tester);
    final sheet = await h.add(tester);
    await h.open(tester);

    expect(find.byKey(const Key('reviewConfirm')), findsNothing);
    // Fixing Q12 only: Q7 is still unsure.
    await _tap(tester, 'reviewOption-12-A');
    await _tap(tester, 'reviewSave');
    final stored = await h.stored(tester, sheet.id);
    expect(stored.status, SubmissionStatus.needsReview);
    expect(stored.manualAnswers![6], _review);
    expect(stored.score, 8.5);
  });

  testWidgets('US-27-AC4 leaving with unsaved changes asks "Bỏ thay đổi?"', (
    tester,
  ) async {
    setPhone(tester);
    await h.seed(tester);
    final sheet = await h.add(tester);
    await h.open(tester);

    // Nothing changed: leaves without asking.
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(find.byType(SheetReviewScreen), findsNothing);

    await tester.tap(find.text('SBD 012347'));
    await settle(tester);
    await _tap(tester, 'reviewOption-7-A');
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(find.text('Bỏ thay đổi?'), findsOneWidget);
    await tester.tap(find.text('Ở lại'));
    await settle(tester);
    expect(find.byType(SheetReviewScreen), findsOneWidget);
    expect(await _score(tester), 'Điểm cũ 8, điểm mới 8,5 trên 10');

    // Android system back asks too.
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('Bỏ thay đổi?'), findsOneWidget);
    await tester.tap(find.text('Bỏ thay đổi'));
    await settle(tester);
    expect(find.byType(SheetReviewScreen), findsNothing);
    final stored = await h.stored(tester, sheet.id);
    expect(stored.score, 8);
    expect(stored.manualAnswers, isNull);
    expect(stored.status, SubmissionStatus.needsReview);
  });

  testWidgets('US-27-AC3 the sheet picture zooms up to 4×, sharp filtering', (
    tester,
  ) async {
    setPhone(tester);
    final dir = (await tester.runAsync(
      () => Directory.systemTemp.createTemp('bode_review'),
    ))!;
    addTearDown(() => tester.runAsync(() => dir.delete(recursive: true)));
    h.images = SubmissionImageStore(baseDirectory: () async => dir);
    await tester.runAsync(() async {
      final file = File('${dir.path}/$submissionImagesFolder/a.jpg');
      await file.parent.create(recursive: true);
      await file.writeAsBytes(
        img.encodeJpg(img.Image(width: 1131, height: 1600)),
      );
    });
    await h.seed(tester);
    await h.add(tester, image: '$submissionImagesFolder/a.jpg');
    await h.open(tester);

    expect(find.text('Không có ảnh phiếu'), findsNothing);
    await tester.tap(find.byKey(const Key('reviewZoom')));
    await settle(tester);
    final viewer = tester.widget<InteractiveViewer>(
      find.byKey(const Key('reviewImageViewer')),
    );
    expect(viewer.maxScale, 4);
    expect(viewer.minScale, 1);
    final image = tester.widget<Image>(
      find.descendant(
        of: find.byKey(const Key('reviewImageViewer')),
        matching: find.byType(Image),
      ),
    );
    expect(image.filterQuality, FilterQuality.high);
    expect((image.image as FileImage).file.path, endsWith('a.jpg'));
  });

  testWidgets('narrow screen and large text: nothing overflows or is cut', (
    tester,
  ) async {
    setPhone(tester, logicalSize: const Size(320, 640), textScale: 2);
    await h.seed(tester);
    await h.add(tester);
    await h.open(tester);
    expect(tester.takeException(), isNull);
    expectNoClippedText(tester, within: find.byType(SheetReviewScreen));
    await _tap(tester, 'reviewOption-7-D');
    expect(tester.takeException(), isNull);
  });
}
