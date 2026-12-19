import 'package:bode1001/app/app.dart';
import 'package:bode1001/core/camera/scan_camera.dart';
import 'package:bode1001/core/vision/live_frame_analyzer.dart';
import 'package:bode1001/core/vision/sheet_scan_service.dart';
import 'package:bode1001/app/theme.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/l10n/app_localizations.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/data/repositories/exam_set_repository.dart';
import 'package:bode1001/data/repositories/settings_repository.dart';
import 'package:bode1001/data/repositories/submission_repository.dart';
import 'package:bode1001/data/repositories/variant_repository.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/submission.dart';
import 'package:bode1001/domain/variant.dart';
import 'package:bode1001/features/grading/gallery_grading_screen.dart';
import 'package:bode1001/features/grading/grading_camera_screen.dart';
import 'package:bode1001/features/grading/live_scan_session.dart';
import 'package:bode1001/features/grading/scan_guide_overlay.dart';
import 'package:bode1001/features/grading/scan_target.dart';
import 'package:bode1001/features/grading/submission_recorder.dart';
import 'package:bode1001/core/feedback/grading_feedback.dart';
import 'package:bode1001/domain/grading.dart';
import 'package:bode1001/domain/grading_feedback_settings.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omr/omr.dart';

import '../../support/fake_scan_camera.dart';
import '../../support/scan_results.dart';
import '../../support/layout_checks.dart';
import '../../support/test_database.dart';

const _options = [
  OptionDraft(content: 'A', isCorrect: true),
  OptionDraft(content: 'B'),
  OptionDraft(content: 'C'),
  OptionDraft(content: 'D'),
];

final _now = DateTime(2026, 12, 17, 10);

/// Sheets of the set for the repeated-number question (Drift I/O hangs on
/// the fake clock).
class _FakeStore implements GalleryBatchStore {
  final sheets = <Submission>[];
  final deleted = <String>{};
  int loads = 0;

  @override
  Future<List<Submission>> load(String examSetId) async {
    loads++;
    return [...sheets];
  }

  @override
  Future<void> delete(Set<String> ids) async {
    deleted.addAll(ids);
    sheets.removeWhere((s) => ids.contains(s.id));
  }
}

class _Harness {
  _Harness({CameraAccess access = CameraAccess.granted, FakeScanCamera? camera})
    : db = openTestDatabase(),
      camera = camera ?? FakeScanCamera(),
      permission = FakeCameraPermission(
        access,
        onRequest: access == CameraAccess.denied ? CameraAccess.denied : null,
      ) {
    examSets = ExamSetRepository(db, clock: () => clock);
    variants = VariantRepository(db);
    submissions = SubmissionRepository(db);
  }

  final AppDatabase db;
  DateTime clock = _now;
  late final ExamSetRepository examSets;
  late final VariantRepository variants;
  late final SubmissionRepository submissions;
  final FakeScanCamera camera;
  final analyzer = FakeFrameAnalyzer();
  final FakeCameraPermission permission;
  final awake = FakeScreenAwake();
  Duration now = Duration.zero;
  int scans = 0;
  ExamSetTarget? lastTarget;
  final targets = <String, ExamSetTarget>{};
  ScanResult Function(ExamSetTarget target) scanResult = (_) =>
      const ScanFailure(
        error: ScanErrorCode.qrInvalid,
        detail: 'test',
        elapsedMs: 1,
      );

  /// What saving a read sheet gives (the real recorder is tested in
  /// submission_recorder_test.dart; Drift I/O hangs on the fake clock).
  CaptureOutcome Function(ScanSuccess read) record = (read) =>
      fakeGraded(read: read);
  int records = 0;
  final feedback = _FakeFeedback();
  final store = _FakeStore();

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
            () async => analyzer,
          ),
          cameraPermissionProvider.overrideWithValue(permission),
          screenAwakeProvider.overrideWithValue(awake),
          liveScanClockProvider.overrideWithValue(() => now),
          // Bộ nạp thật đọc Drift (kiểm ở scan_target_test.dart); đọc Drift
          // trong lúc chụp sẽ treo trên đồng hồ giả của widget test.
          scanTargetLoaderProvider.overrideWithValue(
            (id) async => targets[id] ?? (throw StateError('no target')),
          ),
          examSetScannerProvider.overrideWithValue((target, jpeg) async {
            scans++;
            lastTarget = target;
            return scanResult(target);
          }),
          recordSheetProvider.overrideWithValue((examSetId, read) async {
            records++;
            return record(read);
          }),
          gradingFeedbackProvider.overrideWithValue(feedback),
          galleryBatchStoreProvider.overrideWithValue(store),
        ],
        child: const BodeApp(),
      ),
    );
    await settle(tester);
    await tester.tap(find.text('Chấm bài').last);
    await settle(tester);
  }

  Future<ExamSet> draft(String title) => examSets.createExamSet(
    title: title,
    subject: 'Văn',
    grade: 9,
    questionCount: 2,
  );

  /// A shuffled set with [graded] sheets scanned at [scannedAt].
  Future<ExamSet> shuffled(
    String title, {
    int graded = 0,
    DateTime? scannedAt,
    DateTime? editedAt,
    String? subject = 'Toán',
  }) async {
    clock = editedAt ?? _now.subtract(const Duration(days: 3));
    final set = await examSets.createExamSet(
      title: title,
      subject: subject,
      grade: subject == null ? null : 10,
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
    for (var i = 0; i < graded; i++) {
      await submissions.addSubmission(
        SubmissionDraft(
          variantId: saved[i % 4].id,
          studentCode: '00000$i',
          rawMarks: const [
            [0.9, 0, 0, 0],
            [0, 0.9, 0, 0],
          ],
          score: 5,
          correctCount: 1,
          status: SubmissionStatus.auto,
          scannedAt: scannedAt ?? _now,
        ),
      );
    }
    await examSets.updateExamSet(set.copyWith(status: ExamSetStatus.locked));
    targets[set.id] = ExamSetTarget(
      shortId: set.shortId,
      variantQuestionCounts: {for (final v in saved) v.code: 2},
    );
    return set;
  }

  /// One camera frame [after] ms later, then let the UI catch up.
  Future<void> frame(
    WidgetTester tester,
    FrameAnalysis a, {
    int after = 125,
  }) async {
    now += Duration(milliseconds: after);
    analyzer.next = a;
    camera.emit();
    await tester.pump();
    await tester.pump();
  }
}

Future<void> _openCamera(WidgetTester tester, _Harness h, String title) async {
  await h.pump(tester);
  await tester.tap(find.byKey(const Key('gradingOpenCamera')));
  await settle(tester);
  expect(find.byType(GradingCameraScreen), findsOneWidget);
}

class _FakeFeedback implements GradingFeedback {
  final calls = <({bool sound, bool vibration, bool needsReview})>[];

  @override
  Future<void> play({
    required bool sound,
    required bool vibration,
    required bool needsReview,
  }) async =>
      calls.add((sound: sound, vibration: vibration, needsReview: needsReview));
}

Set<MarkerCorner> _lit(WidgetTester tester) =>
    tester.widget<ScanGuideOverlay>(find.byType(ScanGuideOverlay)).found;

void main() {
  group('C01 Chấm bài tab', () {
    testWidgets('without a shuffled set it says how to start', (tester) async {
      final h = _Harness();
      await runDb(tester, () => h.draft('Bộ đề viết dở'));
      await h.pump(tester);
      expect(find.text('Chưa có bộ đề để chấm'), findsOneWidget);
      expect(find.text('Bộ đề viết dở'), findsNothing);
      await tester.tap(find.text('Mở Bộ đề'));
      await settle(tester);
      expect(find.text('Bộ đề viết dở'), findsOneWidget);
    });

    testWidgets('lists shuffled sets, the last graded one first', (
      tester,
    ) async {
      final h = _Harness();
      await runDb(tester, () async {
        await h.draft('Bộ nháp');
        await h.shuffled(
          'Kiểm tra cuối kỳ I',
          graded: 2,
          scannedAt: _now.subtract(const Duration(days: 2)),
        );
        await h.shuffled(
          'Kiểm tra 15 phút – Chương 1',
          graded: 3,
          scannedAt: _now.subtract(const Duration(hours: 1)),
        );
        await h.shuffled(
          'Kiểm tra 1 tiết – Ngữ pháp',
          subject: null,
          editedAt: _now.subtract(const Duration(days: 1)),
        );
      });
      await h.pump(tester);

      final hero = find.byKey(const Key('gradingContinueCard'));
      expect(
        find.descendant(
          of: hero,
          matching: find.text('Kiểm tra 15 phút – Chương 1'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: hero,
          matching: find.text('Toán · Lớp 10 · 4 mã đề · 3 bài đã chấm'),
        ),
        findsOneWidget,
      );
      expect(find.text('Bộ đề đã trộn'), findsOneWidget);
      final grammar = tester.getTopLeft(
        find.text('Kiểm tra 1 tiết – Ngữ pháp'),
      );
      final finalExam = tester.getTopLeft(find.text('Kiểm tra cuối kỳ I'));
      expect(grammar.dy, lessThan(finalExam.dy));
      expect(find.text('4 mã'), findsOneWidget);
      expect(find.text('Toán · Lớp 10 · 4 mã'), findsOneWidget);
      expect(find.text('0 bài'), findsOneWidget);
      expect(find.text('2 bài'), findsOneWidget);
      expect(find.text('Bộ nháp'), findsNothing);
      expect(
        find.text('Bộ đề nháp không hiện ở đây. Trộn đề để bắt đầu chấm.'),
        findsOneWidget,
      );
      expectNoClippedText(tester);

      await tester.tap(find.byTooltip('Chấm Kiểm tra cuối kỳ I'));
      await settle(tester);
      expect(find.byType(GradingCameraScreen), findsOneWidget);
      expect(find.text('Kiểm tra cuối kỳ I'), findsOneWidget);
      expect(find.text('4 mã đề · 2 câu'), findsOneWidget);
    });
  });

  group('C02 camera', () {
    testWidgets('a refusal explains and offers Settings (journey 3)', (
      tester,
    ) async {
      final h = _Harness(access: CameraAccess.denied);
      await runDb(tester, () => h.shuffled('Bộ A'));
      await _openCamera(tester, h, 'Bộ A');
      expect(h.permission.requests, 1);
      expect(find.text('Cần quyền camera để chấm bài'), findsOneWidget);
      expect(h.camera.log, isEmpty);
      await tester.tap(find.text('Mở Cài đặt'));
      await tester.pump();
      expect(h.permission.settingsOpened, 1);
      await tester.tap(find.text('Để sau'));
      await settle(tester);
      expect(find.byType(GradingCameraScreen), findsNothing);
    });

    testWidgets('a busy camera says so and can retry', (tester) async {
      final h = _Harness(camera: FakeScanCamera(openError: 'busy'));
      await runDb(tester, () => h.shuffled('Bộ A'));
      await _openCamera(tester, h, 'Bộ A');
      expect(find.text('Không mở được camera'), findsOneWidget);
      expect(h.awake.on, isFalse);
      await tester.tap(find.text('Thử lại'));
      await settle(tester);
      expect(h.camera.log, ['open', 'close', 'open', 'close']);
      // Nothing to stop: back leaves without asking.
      await tester.tap(find.byTooltip('Đóng'));
      await settle(tester);
      expect(find.byType(GradingCameraScreen), findsNothing);
    });

    testWidgets('US-23-AC1/AC3: opens the preview, keeps the screen on, torch '
        'and counter', (tester) async {
      final h = _Harness();
      await runDb(tester, () => h.shuffled('Bộ A', graded: 12));
      await _openCamera(tester, h, 'Bộ A');
      expect(h.camera.log, ['open', 'startFrames']);
      expect(find.byKey(const Key('fakePreview')), findsOneWidget);
      expect(h.awake.on, isTrue);
      expect(find.text('Đã chấm: 12'), findsOneWidget);
      expect(find.text('Đưa phiếu vào khung'), findsOneWidget);
      expect(
        find.text(
          'Tự chấm khi thấy đủ 4 góc · giữ điện thoại song song mặt giấy',
        ),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('scanTorchBottom')));
      await tester.pump();
      expect(h.camera.torch, isTrue);
      expect(find.byTooltip('Tắt đèn flash'), findsNWidgets(2));
      await tester.tap(find.byKey(const Key('scanTorchTop')));
      await tester.pump();
      expect(h.camera.torch, isFalse);
      expectNoClippedText(tester);
    });

    testWidgets('US-23-AC2: every status of the status line', (tester) async {
      final h = _Harness();
      await runDb(tester, () => h.shuffled('Bộ A'));
      await _openCamera(tester, h, 'Bộ A');

      await h.frame(tester, frameWith(const {}));
      expect(find.text('Đưa phiếu vào khung'), findsOneWidget);
      expect(_lit(tester), isEmpty);

      await h.frame(
        tester,
        frameWith({MarkerCorner.topLeft, MarkerCorner.topRight}),
      );
      expect(find.text('Đưa cả phiếu vào khung'), findsOneWidget);
      expect(_lit(tester), {MarkerCorner.topLeft, MarkerCorner.topRight});

      await h.frame(tester, frameWith(allCorners, spread: 0.25));
      expect(find.text('Đưa máy lại gần phiếu'), findsOneWidget);
      expect(_lit(tester), allCorners);

      await h.frame(tester, frameWith(allCorners, sharpness: 0.1));
      expect(
        find.text('Ảnh mờ, giữ máy yên để camera lấy nét'),
        findsOneWidget,
      );

      await h.frame(tester, frameWith(allCorners, dx: 0.05));
      expect(find.text('Giữ yên…'), findsOneWidget);

      await h.frame(tester, frameWith(const {}, meanLuma: 20));
      expect(find.text('Quá tối, bật đèn flash?'), findsOneWidget);
      // Journey 6: the dark status carries the torch button.
      await tester.tap(find.byKey(const Key('scanStatusTorch')));
      await tester.pump();
      expect(h.camera.torch, isTrue);
      expect(find.byKey(const Key('scanStatusTorch')), findsNothing);
      expectNoClippedText(tester);
    });

    testWidgets('holding still captures, flashes and reports the result', (
      tester,
    ) async {
      final h = _Harness();
      await runDb(tester, () => h.shuffled('Bộ A'));
      await _openCamera(tester, h, 'Bộ A');
      for (var i = 0; i < 6; i++) {
        await h.frame(tester, frameWith(allCorners));
      }
      expect(h.camera.pictures, 1);
      expect(h.scans, 1);
      await h.frame(tester, frameWith(allCorners));
      expect(find.text('Đưa phiếu tiếp theo vào khung'), findsOneWidget);
      expect(
        find.text(
          'Không đọc được mã QR của phiếu, hoặc QR không thuộc ứng dụng. '
          'Phiếu không được chấm.',
        ),
        findsOneWidget,
      );
      expectNoClippedText(tester);
      await settle(tester);

      await tester.tap(find.byKey(const Key('scanShutter')));
      await settle(tester);
      expect(h.camera.pictures, 2);
    });

    Future<void> captureOnce(WidgetTester tester, _Harness h) async {
      for (var i = 0; i < 6; i++) {
        await h.frame(tester, frameWith(allCorners));
      }
      await h.frame(tester, frameWith(allCorners));
    }

    testWidgets('US-24: the pipeline gets the open exam set', (tester) async {
      final h = _Harness();
      final set = await runDb(tester, () => h.shuffled('Bộ A'));
      await _openCamera(tester, h, 'Bộ A');
      await captureOnce(tester, h);
      expect(h.scans, 1);
      expect(h.lastTarget, same(h.targets[set.id]));
    });

    testWidgets('US-24 journey 2: a sheet of another set names that set', (
      tester,
    ) async {
      final h = _Harness();
      await runDb(tester, () => h.shuffled('Bộ A'));
      final other = await runDb(
        tester,
        () => h.draft('Kiểm tra 1 tiết – Hóa 11'),
      );
      h.scanResult = (_) => ScanFailure(
        error: ScanErrorCode.wrongExamSet,
        detail: 'test',
        elapsedMs: 1,
        foreignShortId: other.shortId,
      );
      await _openCamera(tester, h, 'Bộ A');
      await captureOnce(tester, h);
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pump();
      expect(
        find.text(
          "Phiếu thuộc bộ đề 'Kiểm tra 1 tiết – Hóa 11', "
          'không phải bộ đề đang chấm',
        ),
        findsOneWidget,
      );
      expectNoClippedText(tester);
    });

    testWidgets(
      'US-24: a set not on this phone, unknown variant, wrong count',
      (tester) async {
        final h = _Harness();
        await runDb(tester, () => h.shuffled('Bộ A'));
        var code = ScanErrorCode.wrongExamSet;
        h.scanResult = (_) => ScanFailure(
          error: code,
          detail: 'test',
          elapsedMs: 1,
          foreignShortId: code == ScanErrorCode.wrongExamSet ? 'ZZZZZZ' : null,
        );
        await _openCamera(tester, h, 'Bộ A');
        const messages = {
          ScanErrorCode.wrongExamSet:
              'Phiếu thuộc một bộ đề khác, không phải bộ đề đang chấm',
          ScanErrorCode.variantNotFound: 'Mã đề trên phiếu không có trong bộ đề này. Phiếu không được chấm.',
          ScanErrorCode.questionCountMismatch:
              'Số câu trên phiếu không khớp mã đề của bộ đề này. '
              'Phiếu không được chấm.',
        };
        for (final MapEntry(:key, :value) in messages.entries) {
          code = key;
          await captureOnce(tester, h);
          await tester.runAsync(() => Future<void>.delayed(Duration.zero));
          await tester.pump();
          expect(find.text(value), findsOneWidget, reason: key.code);
          // Đưa phiếu ra khỏi khung để nhận phiếu sau.
          await h.frame(tester, frameWith(const {}));
        }
      },
    );

    testWidgets('US-24 journey 3: a variant read from the grid says so', (
      tester,
    ) async {
      final h = _Harness();
      await runDb(tester, () => h.shuffled('Bộ A'));
      h.scanResult = (_) => fakeScanSuccess(source: VariantCodeSource.grid);
      await _openCamera(tester, h, 'Bộ A');
      await captureOnce(tester, h);
      expect(
        find.text('Đã đọc phiếu mã đề 102 · Đọc mã đề từ ô tô'),
        findsOneWidget,
      );
      expectNoClippedText(tester);
    });

    testWidgets('US-25 journey 1–2: score card after saving, sound and '
        'vibration, folds away after 2 seconds', (tester) async {
      final h = _Harness();
      await runDb(tester, () => h.shuffled('Bộ A'));
      h.scanResult = (_) => fakeScanSuccess();
      h.record = (read) => fakeGraded(
        read: read,
        outcomes: [
          for (var i = 0; i < 20; i++)
            i < 17 ? AnswerOutcome.correct : AnswerOutcome.wrong,
        ],
        score: 8.5,
      );
      await _openCamera(tester, h, 'Bộ A');
      await captureOnce(tester, h);
      expect(h.records, 1);
      expect(find.byKey(const Key('scanResultCard')), findsOneWidget);
      expect(find.text('8,5'), findsOneWidget);
      expect(find.text('/10'), findsOneWidget);
      expect(find.text('17/20 câu đúng'), findsOneWidget);
      expect(find.text('Mã 102'), findsOneWidget);
      expect(find.text('SBD 012345'), findsOneWidget);
      expect(
        find.text('Đã lưu · tự chuyển phiếu tiếp sau 2 giây'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('scanResultReview')), findsNothing);
      expect(find.bySemanticsLabel('Câu 18: sai'), findsOneWidget);
      expect(h.feedback.calls, [
        (sound: true, vibration: true, needsReview: false),
      ]);
      expectNoClippedText(tester);

      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      expect(find.byKey(const Key('scanResultCard')), findsNothing);
      expect(find.byKey(const Key('scanShutter')), findsOneWidget);
    });

    testWidgets('US-25 journey 6: a sheet to review has an orange card and '
        'another sound; "Tiếp tục" folds it', (tester) async {
      final h = _Harness();
      await runDb(tester, () => h.shuffled('Bộ A'));
      h.scanResult = (_) => fakeScanSuccess(student: null);
      h.record = (read) => fakeGraded(
        read: read,
        outcomes: const [
          AnswerOutcome.correct,
          AnswerOutcome.needsReview,
          AnswerOutcome.needsReview,
          AnswerOutcome.blank,
        ],
        score: 2.5,
        status: SubmissionStatus.needsReview,
      );
      await _openCamera(tester, h, 'Bộ A');
      await captureOnce(tester, h);
      expect(find.text('2 câu cần xem lại'), findsOneWidget);
      expect(find.text('SBD chưa đọc được'), findsOneWidget);
      expect(h.feedback.calls.single.needsReview, isTrue);

      await tester.tap(find.byKey(const Key('scanResultContinue')));
      await tester.pump();
      expect(find.byKey(const Key('scanResultCard')), findsNothing);
    });

    testWidgets('US-25-AC3 a repeated sheet is not saved again and makes no '
        'sound', (tester) async {
      final h = _Harness();
      await runDb(tester, () => h.shuffled('Bộ A'));
      h.scanResult = (_) => fakeScanSuccess();
      h.record = (read) => CaptureRepeated(read);
      await _openCamera(tester, h, 'Bộ A');
      await captureOnce(tester, h);
      expect(find.byKey(const Key('scanResultCard')), findsNothing);
      expect(
        find.text('Phiếu này vừa chấm xong, không lưu lại'),
        findsOneWidget,
      );
      expect(h.feedback.calls, isEmpty);
    });

    testWidgets('US-25-AC4 sound and vibration turned off in Settings stay '
        'off', (tester) async {
      final h = _Harness();
      await runDb(tester, () => h.shuffled('Bộ A'));
      await runDb(
        tester,
        () => SettingsRepository(h.db).saveGradingFeedback(
          const GradingFeedbackSettings(sound: false, vibration: false),
        ),
      );
      h.scanResult = (_) => fakeScanSuccess();
      await _openCamera(tester, h, 'Bộ A');
      await captureOnce(tester, h);
      expect(find.byKey(const Key('scanResultCard')), findsOneWidget);
      expect(h.feedback.calls, [
        (sound: false, vibration: false, needsReview: false),
      ]);
    });

    testWidgets('US-25 the card fits a 320 dp phone at text scale 2 with 60 '
        'questions', (tester) async {
      setPhone(tester, logicalSize: const Size(320, 640), textScale: 2);
      var continued = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: buildBodeTheme(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('vi'),
          home: Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: ResultCard(
                result: fakeGraded(
                  read: fakeScanSuccess(student: null),
                  outcomes: List.filled(60, AnswerOutcome.needsReview),
                  score: 10,
                  status: SubmissionStatus.needsReview,
                ),
                onContinue: () => continued++,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      expectNoClippedText(tester);
      await tester.scrollUntilVisible(
        find.byKey(const Key('scanResultContinue')),
        100,
        scrollable: find.descendant(
          of: find.byKey(const Key('scanResultCard')),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.tap(find.byKey(const Key('scanResultContinue')));
      expect(continued, 1);
    });

    group('US-53 repeated student number', () {
      Submission sheet(String id, String? code, double score) => Submission(
        id: id,
        variantId: 'v1',
        studentCode: code,
        rawMarks: const [],
        score: score,
        status: SubmissionStatus.auto,
        scannedAt: _now,
      );

      /// Bộ đề đã có bài 7,5 điểm của SBD [earlier]; camera đọc SBD
      /// [student] và lưu bài 8,5 điểm.
      Future<_Harness> withEarlier(
        WidgetTester tester, {
        String? earlier = '012345',
        String? student = '012345',
      }) async {
        final h = _Harness();
        await runDb(tester, () => h.shuffled('Bộ A'));
        h.store.sheets.add(sheet('old', earlier, 7.5));
        h.scanResult = (_) => fakeScanSuccess(student: student);
        h.record = (read) {
          final id = 'new${h.records}';
          h.store.sheets.add(sheet(id, read.studentId.value, 8.5));
          return fakeGraded(read: read, id: id, score: 8.5);
        };
        await _openCamera(tester, h, 'Bộ A');
        await captureOnce(tester, h);
        await tester.pump();
        return h;
      }

      final dialog = find.byKey(const Key('scanDuplicateDialog'));

      testWidgets('AC1: the card shows, then DS-06 with the number and the '
          'old score', (tester) async {
        final h = await withEarlier(tester);
        expect(h.records, 1);
        expect(find.byKey(const Key('scanResultCard')), findsOneWidget);
        expect(dialog, findsOneWidget);
        expect(find.text('SBD 012345 đã có bài'), findsOneWidget);
        expect(find.text('Bài cũ: 7,5 điểm'), findsOneWidget);
        expect(find.text('Bài mới: 8,5 điểm · vừa chấm'), findsOneWidget);
        expect(find.byKey(const Key('duplicateReplace')), findsOneWidget);
        expect(find.byKey(const Key('duplicateKeepOld')), findsOneWidget);
        expect(find.byKey(const Key('duplicateKeepBoth')), findsOneWidget);
        expectNoClippedText(tester, within: dialog);
      });

      testWidgets('AC1: no question for a number without another '
          'sheet', (tester) async {
        final other = await withEarlier(tester, student: '000001');
        expect(other.store.loads, 1);
        expect(dialog, findsNothing);
      });

      testWidgets('AC1: an unread number is not looked up', (tester) async {
        final h = await withEarlier(tester, earlier: null, student: null);
        expect(h.store.loads, 0);
        expect(dialog, findsNothing);
      });

      testWidgets('AC2/AC4 "Thay bằng bài mới" keeps only the new sheet', (
        tester,
      ) async {
        final h = await withEarlier(tester);
        await tester.tap(find.byKey(const Key('duplicateReplace')));
        await tester.pump();
        await tester.pump();
        expect(dialog, findsNothing);
        expect(h.store.deleted, {'old'});
        expect([for (final s in h.store.sheets) s.id], ['new1']);
      });

      testWidgets('AC2/AC4 "Giữ bài cũ" drops the new sheet and its card', (
        tester,
      ) async {
        final h = await withEarlier(tester);
        await tester.tap(find.byKey(const Key('duplicateKeepOld')));
        await tester.pump();
        await tester.pump();
        expect(dialog, findsNothing);
        expect(h.store.deleted, {'new1'});
        expect([for (final s in h.store.sheets) s.id], ['old']);
        expect(find.byKey(const Key('scanResultCard')), findsNothing);
      });

      testWidgets('AC2/AC4 "Lưu cả hai" or closing the dialog keeps both', (
        tester,
      ) async {
        final h = await withEarlier(tester);
        await tester.tap(find.byKey(const Key('duplicateKeepBoth')));
        await tester.pump();
        await tester.pump();
        expect(dialog, findsNothing);
        expect(h.store.deleted, isEmpty);

        // The next sheet of the same number asks again; back closes it.
        await h.frame(tester, frameWith(const {}));
        await captureOnce(tester, h);
        await tester.pump();
        expect(dialog, findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pump();
        await tester.pump();
        expect(dialog, findsNothing);
        expect(find.byType(GradingCameraScreen), findsOneWidget);
        expect(h.store.deleted, isEmpty);
        expect(h.store.sheets, hasLength(3));
      });

      testWidgets('AC3: the camera waits while the dialog is open, then goes '
          'on; the sheet still under it is not graded again', (tester) async {
        final h = await withEarlier(tester);
        final analysed = h.analyzer.calls;
        for (var i = 0; i < 10; i++) {
          await h.frame(tester, frameWith(allCorners));
        }
        expect(h.analyzer.calls, analysed);
        expect(h.scans, 1);

        await tester.tap(find.byKey(const Key('duplicateKeepBoth')));
        await tester.pump();
        await tester.pump();
        for (var i = 0; i < 10; i++) {
          await h.frame(tester, frameWith(allCorners));
        }
        expect(h.analyzer.calls, greaterThan(analysed));
        expect(h.scans, 1, reason: 'phiếu chưa rời khung thì không chụp lại');

        // A new sheet after the old one leaves is graded.
        await h.frame(tester, frameWith(const {}));
        await captureOnce(tester, h);
        expect(h.scans, 2);
      });
    });

    testWidgets('journey 8: back asks before stopping, then frees the camera', (
      tester,
    ) async {
      final h = _Harness();
      await runDb(tester, () => h.shuffled('Bộ A', graded: 12));
      await _openCamera(tester, h, 'Bộ A');
      await tester.tap(find.byTooltip('Đóng'));
      await settle(tester);
      expect(find.text('Dừng chấm?'), findsOneWidget);
      expect(find.text('Đã lưu 12 bài.'), findsOneWidget);
      await tester.tap(find.text('Chấm tiếp'));
      await settle(tester);
      expect(find.byType(GradingCameraScreen), findsOneWidget);
      expect(h.camera.log.last, 'startFrames');

      await tester.tap(find.byTooltip('Đóng'));
      await settle(tester);
      await tester.tap(find.text('Dừng'));
      await settle(tester);
      expect(find.byType(GradingCameraScreen), findsNothing);
      expect(find.text('Bộ đề đã trộn'), findsNothing);
      expect(h.camera.log.last, 'close');
      expect(h.analyzer.closed, isTrue);
      expect(h.awake.on, isFalse);
    });

    testWidgets('US-23-AC4: going to the background frees the camera and '
        'coming back reopens it', (tester) async {
      final h = _Harness();
      await runDb(tester, () => h.shuffled('Bộ A'));
      await _openCamera(tester, h, 'Bộ A');
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await tester.pump();
      expect(h.camera.log.last, 'close');
      expect(h.awake.on, isFalse);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await settle(tester);
      expect(h.camera.log.sublist(h.camera.log.length - 2), [
        'open',
        'startFrames',
      ]);
      expect(h.awake.on, isTrue);
    });

    testWidgets('the exam set menu opens the camera too', (tester) async {
      final h = _Harness();
      await runDb(tester, () => h.shuffled('Bộ A'));
      await h.pump(tester);
      await tester.tap(find.text('Bộ đề').last);
      await settle(tester);
      await tester.tap(find.text('Bộ A'));
      await settle(tester);
      await tester.tap(find.byTooltip('Thêm thao tác'));
      await settle(tester);
      await tester.tap(find.byKey(const Key('examSetActionGrade')));
      await settle(tester);
      expect(find.byType(GradingCameraScreen), findsOneWidget);
      expect(h.camera.log, ['open', 'startFrames']);
    });
  });
}

/// Phiếu đọc được, mã đề lấy từ lưới tô (QR không đọc được).
