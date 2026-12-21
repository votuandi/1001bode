import 'dart:async';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/core/camera/scan_camera.dart';
import 'package:bode1001/core/feedback/grading_feedback.dart';
import 'package:bode1001/core/vision/live_frame_analyzer.dart';
import 'package:bode1001/core/vision/sheet_scan_service.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/variant_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/submission.dart';
import 'package:bode1001/domain/variant.dart';
import 'package:bode1001/features/grading/gallery_grading_screen.dart';
import 'package:bode1001/features/grading/grading_camera_screen.dart';
import 'package:bode1001/features/grading/live_scan_session.dart';
import 'package:bode1001/features/grading/scan_target.dart';
import 'package:bode1001/features/grading/submission_recorder.dart';
import 'package:bode1001/features/results/results_tab.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:material_ui/material_ui.dart';
import 'package:omr/omr.dart';

import '../../support/fake_scan_camera.dart';
import '../../support/layout_checks.dart';
import '../../support/scan_results.dart';
import '../../support/test_database.dart';

const _options = [
  OptionDraft(content: 'A', isCorrect: true),
  OptionDraft(content: 'B'),
  OptionDraft(content: 'C'),
  OptionDraft(content: 'D'),
];

final _now = DateTime(2026, 12, 19, 10);

/// Picture [i]: its first byte tells the fake reader which picture it is.
XFile _file(int i) =>
    XFile.fromData(Uint8List.fromList([i % 256]), name: '$i.jpg');

const _noCorner = ScanFailure(
  error: ScanErrorCode.markerNotFound,
  detail: 'test',
  elapsedMs: 1,
  missingMarkerIds: [2],
);

Submission _saved(String id, String? code, {double score = 5}) => Submission(
  id: id,
  variantId: 'v1',
  studentCode: code,
  rawMarks: const [],
  score: score,
  status: SubmissionStatus.auto,
  scannedAt: _now,
);

class _FakeStore implements GalleryBatchStore {
  final earlier = <Submission>[];
  final saved = <Submission>[];
  final deleted = <String>{};
  int loads = 0;

  @override
  Future<List<Submission>> load(String examSetId) async {
    loads++;
    return [...earlier, ...saved];
  }

  @override
  Future<void> delete(Set<String> ids) async => deleted.addAll(ids);
}

class _SilentFeedback implements GradingFeedback {
  @override
  Future<void> play({
    required bool sound,
    required bool vibration,
    required bool needsReview,
  }) async {}
}

class _Harness {
  _Harness() : db = openTestDatabase() {
    examSets = ExamSetRepository(db, clock: () => _now);
    variants = VariantRepository(db);
  }

  final AppDatabase db;
  late final ExamSetRepository examSets;
  late final VariantRepository variants;
  final camera = FakeScanCamera();
  final store = _FakeStore();
  final targets = <String, ExamSetTarget>{};

  /// What the picker returns; throws when it is an exception.
  Object picked = <XFile>[];
  int picks = 0;

  /// Pictures the reader refuses.
  Set<int> failing = {};

  /// Student number read on picture i (none by default).
  Map<int, String> students = {};

  /// When set, every read waits for it.
  Completer<void>? gate;
  final scanned = <int>[];
  final scannedSets = <String>[];

  Future<void> pump(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    addTearDown(db.close);
    setPhone(tester, logicalSize: size, textScale: textScale);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          examSetRepositoryProvider.overrideWithValue(examSets),
          clockProvider.overrideWithValue(() => _now),
          scanCameraFactoryProvider.overrideWithValue(() => camera),
          liveFrameAnalyzerFactoryProvider.overrideWithValue(
            () async => FakeFrameAnalyzer(),
          ),
          cameraPermissionProvider.overrideWithValue(
            FakeCameraPermission(CameraAccess.granted),
          ),
          screenAwakeProvider.overrideWithValue(FakeScreenAwake()),
          liveScanClockProvider.overrideWithValue(() => Duration.zero),
          gradingFeedbackProvider.overrideWithValue(_SilentFeedback()),
          scanTargetLoaderProvider.overrideWithValue(
            (id) async => targets[id] ?? (throw StateError('no target')),
          ),
          examSetScannerProvider.overrideWithValue((target, image) async {
            final i = image.first;
            scanned.add(i);
            scannedSets.add(target.shortId);
            await gate?.future;
            if (failing.contains(i)) return _noCorner;
            return fakeScanSuccess(student: students[i], code: '10${i % 4}');
          }),
          recordSheetProvider.overrideWithValue((examSetId, read) async {
            final id = 'n${store.saved.length}';
            final sheet = _saved(id, read.studentId.value, score: 7.5);
            store.saved.add(sheet);
            return fakeGraded(read: read, id: id, score: 7.5);
          }),
          galleryBatchStoreProvider.overrideWithValue(store),
          pickSheetImagesProvider.overrideWithValue(() async {
            picks++;
            final p = picked;
            if (p is Exception) throw p;
            return p as List<XFile>;
          }),
        ],
        child: const BodeApp(),
      ),
    );
    await settle(tester);
    await tester.tap(find.text('Chấm bài').last);
    await settle(tester);
  }

  /// A locked set with four variants of two questions.
  Future<ExamSet> shuffled(String title) async {
    final set = await examSets.createExamSet(
      title: title,
      subject: 'Toán',
      grade: 10,
      questionCount: 2,
    );
    await examSets.addQuestion(set.id, content: 'Câu 1', options: _options);
    await examSets.addQuestion(set.id, content: 'Câu 2', options: _options);
    final saved = await variants.addVariants(set.id, [
      for (final code in [101, 102, 103, 104])
        VariantDraft(
          code: code,
          seed: code,
          questionOrder: const [1, 0],
          optionOrders: const [
            [3, 2, 1, 0],
            [0, 1, 2, 3],
          ],
          answerKey: const [3, 0],
          contentHash: 'h',
        ),
    ]);
    await examSets.updateExamSet(set.copyWith(status: ExamSetStatus.locked));
    targets[set.id] = ExamSetTarget(
      shortId: set.shortId,
      variantQuestionCounts: {for (final v in saved) v.code: 2},
    );
    return set;
  }

  Future<void> openCamera(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('gradingOpenCamera')));
    await settle(tester);
    expect(find.byType(GradingCameraScreen), findsOneWidget);
  }
}

void main() {
  testWidgets('journey 1–4: the camera grades picked pictures, shows the '
      'summary, a failed row explains, then opens the results', (tester) async {
    final h = _Harness()
      ..picked = [for (var i = 0; i < 3; i++) _file(i)]
      ..failing = {1}
      ..students = {0: '000001', 2: '000002'};
    final set = await runDb(tester, () => h.shuffled('Bộ A'));
    await h.pump(tester);
    await h.openCamera(tester);

    await tester.tap(find.byTooltip('Chấm từ ảnh'));
    await settle(tester);
    expect(find.byType(GalleryGradingScreen), findsOneWidget);
    // The camera is given back while the pictures are graded.
    expect(h.camera.log.last, 'close');
    expect(h.scanned, [0, 1, 2]);
    expect(h.scannedSets, everyElement(set.shortId));
    expect(find.text('2 thành công · 1 lỗi'), findsOneWidget);
    expect(find.textContaining('7,5 điểm · SBD 000001'), findsOneWidget);
    expect(find.byKey(const Key('galleryDuplicateDialog')), findsNothing);

    await tester.tap(find.byKey(const Key('galleryItem2')));
    await settle(tester);
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.textContaining('góc dưới phải'),
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Đóng'));
    await settle(tester);

    await tester.tap(find.byKey(const Key('galleryShowResults')));
    await settle(tester);
    expect(find.byType(GalleryGradingScreen), findsNothing);
    expect(find.byType(GradingCameraScreen), findsNothing);
    expect(find.byType(ResultsTab), findsOneWidget);
  });

  testWidgets('back from the summary returns to the camera, which reopens', (
    tester,
  ) async {
    final h = _Harness()..picked = [_file(0)];
    await runDb(tester, () => h.shuffled('Bộ A'));
    await h.pump(tester);
    await h.openCamera(tester);
    await tester.tap(find.byTooltip('Chấm từ ảnh'));
    await settle(tester);
    await tester.tap(find.byType(BackButton));
    await settle(tester);
    expect(find.byType(GradingCameraScreen), findsOneWidget);
    expect(h.camera.log.last, isNot('close'));
  });

  testWidgets('picking nothing stays on the camera', (tester) async {
    final h = _Harness();
    await runDb(tester, () => h.shuffled('Bộ A'));
    await h.pump(tester);
    await h.openCamera(tester);
    await tester.tap(find.byTooltip('Chấm từ ảnh'));
    await settle(tester);
    expect(h.picks, 1);
    expect(find.byType(GalleryGradingScreen), findsNothing);
    expect(find.byType(GradingCameraScreen), findsOneWidget);
  });

  testWidgets('a picker error says so', (tester) async {
    final h = _Harness()
      ..picked = PlatformException(code: 'photo_access_denied');
    await runDb(tester, () => h.shuffled('Bộ A'));
    await h.pump(tester);
    await h.openCamera(tester);
    await tester.tap(find.byTooltip('Chấm từ ảnh'));
    await settle(tester);
    expect(find.textContaining('Không mở được thư viện ảnh'), findsOneWidget);
  });

  testWidgets('US-30-AC1: at most 50 pictures, the rest is said', (
    tester,
  ) async {
    final h = _Harness()..picked = [for (var i = 0; i < 52; i++) _file(i)];
    await runDb(tester, () => h.shuffled('Bộ A'));
    await h.pump(tester);
    await h.openCamera(tester);
    await tester.tap(find.byTooltip('Chấm từ ảnh'));
    await settle(tester);
    expect(h.scanned, hasLength(50));
    expect(find.text('50 thành công · 0 lỗi'), findsOneWidget);
    expect(
      find.text('Mỗi lần chấm tối đa 50 ảnh. 2 ảnh chọn thêm không được chấm.'),
      findsOneWidget,
    );
  });

  testWidgets('US-30-AC1: shows progress and "Huỷ" stops mid-batch', (
    tester,
  ) async {
    final h = _Harness()
      ..picked = [for (var i = 0; i < 15; i++) _file(i)]
      ..gate = Completer<void>();
    await runDb(tester, () => h.shuffled('Bộ A'));
    await h.pump(tester);
    await h.openCamera(tester);
    await tester.tap(find.byTooltip('Chấm từ ảnh'));
    await settle(tester);
    expect(find.text('Đang chấm 0/15'), findsOneWidget);

    // Picture 0 is being read: open the gate for one picture at a time.
    var gate = h.gate!;
    h.gate = Completer<void>();
    gate.complete();
    await settle(tester);
    expect(find.text('Đang chấm 1/15'), findsOneWidget);

    await tester.tap(find.byKey(const Key('galleryCancel')));
    await settle(tester);
    expect(find.text('Đang dừng sau ảnh này…'), findsOneWidget);
    gate = h.gate!;
    h.gate = null;
    gate.complete();
    await settle(tester);

    expect(h.scanned, [0, 1]);
    // The picture read after "Huỷ" is not saved; the first one stays.
    expect(h.store.saved, hasLength(1));
    expect(find.text('1 thành công · 0 lỗi'), findsOneWidget);
    expect(
      find.text('Đã dừng sau 1/15 ảnh. Các bài đã chấm vẫn được lưu.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('galleryShowResults')), findsOneWidget);
  });

  testWidgets('back while grading cancels instead of leaving', (tester) async {
    final h = _Harness()
      ..picked = [_file(0), _file(1)]
      ..gate = Completer<void>();
    await runDb(tester, () => h.shuffled('Bộ A'));
    await h.pump(tester);
    await h.openCamera(tester);
    await tester.tap(find.byTooltip('Chấm từ ảnh'));
    await settle(tester);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(GalleryGradingScreen), findsOneWidget);
    expect(find.text('Đang dừng sau ảnh này…'), findsOneWidget);
    h.gate!.complete();
    await settle(tester);
    expect(h.scanned, [0]);
    expect(find.byKey(const Key('galleryShowResults')), findsOneWidget);
  });

  group('US-30-AC2 repeated student numbers', () {
    testWidgets('are asked once, at the end, for every repeat', (tester) async {
      final h = _Harness()
        ..picked = [for (var i = 0; i < 3; i++) _file(i)]
        ..students = {0: '012345', 1: '000009', 2: '000009'};
      h.store.earlier.add(_saved('old', '012345', score: 6));
      await runDb(tester, () => h.shuffled('Bộ A'));
      await h.pump(tester);
      await h.openCamera(tester);
      await tester.tap(find.byTooltip('Chấm từ ảnh'));
      await settle(tester);

      expect(find.byKey(const Key('galleryDuplicateDialog')), findsOneWidget);
      expect(find.text('2 SBD đã có bài'), findsOneWidget);
      expect(find.text('SBD 012345: bài cũ 6 · bài mới 7,5'), findsOneWidget);
      expect(
        find.text('SBD 000009: bài cũ – · bài mới 7,5, 7,5'),
        findsOneWidget,
      );
      expect(h.store.loads, 1);

      // Only a choice closes it.
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.byKey(const Key('galleryDuplicateDialog')), findsOneWidget);

      await tester.tap(find.byKey(const Key('duplicateReplace')));
      await settle(tester);
      expect(find.byKey(const Key('galleryDuplicateDialog')), findsNothing);
      // The older sheet and the first of the two new ones go.
      expect(h.store.deleted, {'old', 'n1'});
      expect(find.text('Đã bỏ, giữ bài khác cùng SBD'), findsOneWidget);
    });

    testWidgets('"Giữ bài cũ" removes the new sheets', (tester) async {
      final h = _Harness()
        ..picked = [_file(0)]
        ..students = {0: '012345'};
      h.store.earlier.add(_saved('old', '012345'));
      await runDb(tester, () => h.shuffled('Bộ A'));
      await h.pump(tester);
      await h.openCamera(tester);
      await tester.tap(find.byTooltip('Chấm từ ảnh'));
      await settle(tester);
      await tester.tap(find.byKey(const Key('duplicateKeepOld')));
      await settle(tester);
      expect(h.store.deleted, {'n0'});
    });

    testWidgets('"Lưu cả hai" keeps every sheet', (tester) async {
      final h = _Harness()
        ..picked = [_file(0)]
        ..students = {0: '012345'};
      h.store.earlier.add(_saved('old', '012345'));
      await runDb(tester, () => h.shuffled('Bộ A'));
      await h.pump(tester);
      await h.openCamera(tester);
      await tester.tap(find.byTooltip('Chấm từ ảnh'));
      await settle(tester);
      await tester.tap(find.byKey(const Key('duplicateKeepBoth')));
      await settle(tester);
      expect(h.store.deleted, isEmpty);
      expect(find.byKey(const Key('galleryDuplicateDialog')), findsNothing);
    });
  });

  testWidgets('C01: "Chấm từ ảnh trong thư viện" asks which set first', (
    tester,
  ) async {
    final h = _Harness()..picked = [_file(0)];
    final sets = await runDb(tester, () async {
      final a = await h.shuffled('Bộ A');
      final b = await h.shuffled('Bộ B');
      return [a, b];
    });
    await h.pump(tester);
    await tester.scrollUntilVisible(
      find.byKey(const Key('gradingFromGallery')),
      100,
    );
    await tester.tap(find.byKey(const Key('gradingFromGallery')));
    await settle(tester);
    expect(find.text('Chọn bộ đề để chấm'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: find.text('Bộ A'),
      ),
    );
    await settle(tester);
    expect(find.byType(GalleryGradingScreen), findsOneWidget);
    expect(h.scannedSets, [sets.first.shortId]);
  });

  testWidgets('C01: with one set it goes straight to the picker', (
    tester,
  ) async {
    final h = _Harness()..picked = [_file(0)];
    await runDb(tester, () => h.shuffled('Bộ A'));
    await h.pump(tester);
    await tester.tap(find.byKey(const Key('gradingFromGallery')));
    await settle(tester);
    expect(find.text('Chọn bộ đề để chấm'), findsNothing);
    expect(find.byType(GalleryGradingScreen), findsOneWidget);
    expect(find.text('1 thành công · 0 lỗi'), findsOneWidget);
  });

  testWidgets('summary and the repeat question fit a 320 dp phone at text '
      'scale 2', (tester) async {
    final h = _Harness()
      ..picked = [for (var i = 0; i < 3; i++) _file(i)]
      ..failing = {1}
      ..students = {0: '012345', 2: '000009'};
    h.store.earlier
      ..add(_saved('a', '012345'))
      ..add(_saved('b', '000009'));
    await runDb(tester, () => h.shuffled('Bộ A'));
    await h.pump(tester, size: const Size(320, 640), textScale: 2);
    await tester.scrollUntilVisible(
      find.byKey(const Key('gradingFromGallery')),
      100,
    );
    await Scrollable.ensureVisible(
      tester.element(find.byKey(const Key('gradingFromGallery'))),
      alignment: 0.5,
    );
    await settle(tester);
    await tester.tap(find.byKey(const Key('gradingFromGallery')));
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('galleryDuplicateDialog')), findsOneWidget);
    expectNoClippedText(
      tester,
      within: find.byKey(const Key('galleryDuplicateDialog')),
    );
    await tester.scrollUntilVisible(
      find.byKey(const Key('duplicateKeepBoth')),
      100,
      scrollable: find.descendant(
        of: find.byKey(const Key('galleryDuplicateDialog')),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.tap(find.byKey(const Key('duplicateKeepBoth')));
    await settle(tester);
    expect(tester.takeException(), isNull);
    expectNoClippedText(tester, within: find.byType(GalleryGradingScreen));
  });
}
