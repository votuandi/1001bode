// US-23 trên máy ảo: camera giả phát khung tổng hợp dựng từ PDF phiếu thật
// (SheetLayout) qua bộ phân tích isolate thật, bộ chấm thật và giữ sáng màn
// hình thật. Không thay kiểm trên máy thật (camera, lấy nét, nhiệt độ).

import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/core/camera/scan_camera.dart';
import 'package:bode1001/core/pdf/answer_sheet_pdf.dart';
import 'package:bode1001/core/vision/live_frame_analyzer.dart';
import 'package:bode1001/data/database.dart';
import 'package:bode1001/data/providers.dart';
import 'package:bode1001/domain/exam_set.dart';
import 'package:bode1001/domain/question.dart';
import 'package:bode1001/domain/variant.dart';
import 'package:bode1001/features/grading/grading_camera_screen.dart';
import 'package:bode1001/features/grading/scan_guide_overlay.dart';
import 'package:bode1001/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omr/omr.dart';
import 'package:opencv_dart/opencv.dart' as cv;
import 'package:printing/printing.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Thời gian chạy liên tục để đo bộ nhớ (AC4); máy thật chạy 10 phút.
const _soakSeconds = int.fromEnvironment('BODE_SOAK_SECONDS', defaultValue: 90);

/// Khung cảm biến ngang 1280×720 như ResolutionPreset.high.
const _sensorW = 1280;
const _sensorH = 720;

const _answers = {1: 0, 2: 1, 3: 2, 4: 3, 5: 0, 8: 3, 9: 0, 10: 1, 20: 3};

enum _Scene { empty, partial, far, dark, blurry, still, shaking }

/// Camera giả phát ~30 khung/giây của cảnh hiện tại.
class _SyntheticCamera implements ScanCamera {
  _SyntheticCamera(this.frames, this.photo);

  final Map<_Scene, List<Uint8List>> frames;
  final Uint8List photo;
  _Scene scene = _Scene.empty;
  Timer? _timer;
  final _random = math.Random(23);
  int emitted = 0;
  bool torch = false;
  bool open_ = false;
  int pictures = 0;

  @override
  Future<void> open() async => open_ = true;

  @override
  Widget buildPreview() =>
      const ColoredBox(key: Key('syntheticPreview'), color: Color(0xFF1C2433));

  @override
  Future<void> startFrames(void Function(LumaFrame frame) onFrame) async {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 33), (_) {
      final list = frames[scene]!;
      emitted++;
      onFrame(
        LumaFrame(
          bytes: list[_random.nextInt(list.length)],
          width: _sensorW,
          height: _sensorH,
        ),
      );
    });
  }

  @override
  Future<void> stopFrames() async {
    _timer?.cancel();
    _timer = null;
  }

  @override
  Future<void> setTorch(bool on) async => torch = on;

  @override
  Future<Uint8List> takePicture() async {
    pictures++;
    return photo;
  }

  @override
  Future<void> close() async {
    await stopFrames();
    open_ = false;
  }
}

/// Bộ phân tích isolate thật, đếm số khung và thời gian xử lý.
class _CountingAnalyzer implements LiveFrameAnalyzer {
  _CountingAnalyzer(this._inner);

  final LiveFrameAnalyzer _inner;
  final latencies = <int>[];
  final sentAt = <DateTime>[];

  @override
  Future<FrameAnalysis?> analyze(LumaFrame frame) async {
    sentAt.add(DateTime.now());
    final watch = Stopwatch()..start();
    final r = await _inner.analyze(frame);
    latencies.add(watch.elapsedMilliseconds);
    return r;
  }

  @override
  Future<void> close() => _inner.close();
}

class _GrantedPermission implements CameraPermission {
  @override
  Future<void> openSettings() async {}

  @override
  Future<CameraAccess> request() async => CameraAccess.granted;

  @override
  Future<CameraAccess> status() async => CameraAccess.granted;
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  // The integration binding has no default timeout (Timeout.none): a stuck
  // await would hang the whole suite. One run takes ~2 min on the emulator.
  testWidgets(
    'US-23: camera chấm bài trên khung tổng hợp từ SheetLayout',
    timeout: const Timeout(Duration(minutes: 6)),
    (tester) async {
      final layout = layoutFor(questionCount: 20);
      final db = AppDatabase(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
      addTearDown(db.close);
      final container = ProviderContainer(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
      );
      debugPrint('US-23: tạo bộ đề');
      final set = (await tester.runAsync(
        () => _seed(container).timeout(
          const Duration(minutes: 1),
          onTimeout: () => fail('tạo bộ đề quá 1 phút'),
        ),
      ))!;
      final payload = SheetQrPayload(
        shortId: set.shortId,
        variantCode: '101',
        questionCount: 20,
      );
      debugPrint('US-23: dựng khung tổng hợp');
      final (frames, photo) = (await tester.runAsync(
        () => _scenes(layout, payload),
      ))!;
      debugPrint('US-23: mở app');
      container.dispose();

      final camera = _SyntheticCamera(frames, photo);
      late _CountingAnalyzer analyzer;
      final timings = <FrameTiming>[];
      void onTimings(List<FrameTiming> t) => timings.addAll(t);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            scanCameraFactoryProvider.overrideWithValue(() => camera),
            cameraPermissionProvider.overrideWithValue(_GrantedPermission()),
            liveFrameAnalyzerFactoryProvider.overrideWithValue(() async {
              return analyzer = _CountingAnalyzer(
                await IsolateLiveFrameAnalyzer.spawn(),
              );
            }),
          ],
          child: const BodeApp(),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chấm bài').last);
      await tester.pumpAndSettle();
      expect(find.text(set.title), findsOneWidget);

      // AC1: từ lúc chạm "Mở camera" tới khi xem trước hiện và có trạng thái.
      final open = Stopwatch()..start();
      await tester.tap(find.byKey(const Key('gradingOpenCamera')));
      await _waitFor(tester, find.byKey(const Key('syntheticPreview')));
      await _waitFor(tester, find.text('Đưa phiếu vào khung'));
      open.stop();
      debugPrint(
        'US-23 mở camera (camera giả, máy ảo): ${open.elapsedMilliseconds} ms',
      );
      expect(open.elapsedMilliseconds, lessThan(1500));
      expect(find.byType(GradingCameraScreen), findsOneWidget);

      // AC3: màn hình không tự tắt trong lúc chấm.
      expect(await WakelockPlus.enabled, isTrue);

      SchedulerBinding.instance.addTimingsCallback(onTimings);

      // AC2: đủ các trường hợp của dòng trạng thái, từ khung thật qua isolate.
      Set<MarkerCorner> lit() =>
          tester.widget<ScanGuideOverlay>(find.byType(ScanGuideOverlay)).found;

      camera.scene = _Scene.partial;
      await _waitFor(tester, find.text('Đưa cả phiếu vào khung'));
      expect(lit(), {MarkerCorner.topLeft, MarkerCorner.topRight});

      camera.scene = _Scene.far;
      await _waitFor(tester, find.text('Đưa máy lại gần phiếu'));
      expect(lit(), MarkerCorner.values.toSet());

      camera.scene = _Scene.dark;
      await _waitFor(tester, find.text('Quá tối, bật đèn flash?'));
      await tester.tap(find.byKey(const Key('scanStatusTorch')));
      await tester.pump();
      expect(camera.torch, isTrue);
      await tester.tap(find.byKey(const Key('scanTorchBottom')));
      await tester.pump();
      expect(camera.torch, isFalse);

      camera.scene = _Scene.blurry;
      await _waitFor(
        tester,
        find.text('Ảnh mờ, giữ máy yên để camera lấy nét'),
      );

      camera.scene = _Scene.shaking;
      await _waitFor(tester, find.text('Giữ yên…'));
      await _hold(tester, const Duration(seconds: 2));
      expect(camera.pictures, 0, reason: 'máy rung thì không tự chụp');

      camera.scene = _Scene.empty;
      await _waitFor(tester, find.text('Đưa phiếu vào khung'));

      // Giữ yên → tự chụp, chấm ảnh thật trong isolate, báo mã đề.
      camera.scene = _Scene.still;
      await _waitFor(tester, find.byKey(const Key('scanCaptureResult')));
      expect(camera.pictures, 1);
      expect(find.text('Đã đọc phiếu mã đề 101'), findsOneWidget);
      expect(find.text('Đưa phiếu tiếp theo vào khung'), findsOneWidget);
      await _hold(tester, const Duration(seconds: 2));
      expect(camera.pictures, 1, reason: 'một phiếu chỉ chụp một lần');

      // AC1: 5–10 khung/giây được phân tích dù camera phát 30 khung/giây;
      // isolate không chặn giao diện.
      final sent = analyzer.sentAt;
      final span = sent.last.difference(sent.first).inMilliseconds / 1000;
      final rate = (sent.length - 1) / span;
      final sortedLatency = [...analyzer.latencies]..sort();
      debugPrint(
        'US-23 phân tích: ${rate.toStringAsFixed(1)} khung/giây, '
        'camera phát ${camera.emitted}, độ trễ trung vị '
        '${sortedLatency[sortedLatency.length ~/ 2]} ms',
      );
      expect(rate, lessThanOrEqualTo(8.5));
      expect(camera.emitted, greaterThan(sent.length * 2));

      // AC4: chạy liên tục, bộ nhớ không tăng dần.
      final rss = <int>[];
      final soak = Stopwatch()..start();
      var cycle = 0;
      while (soak.elapsed.inSeconds < _soakSeconds) {
        camera.scene = _Scene.values[cycle++ % _Scene.values.length];
        await _hold(tester, const Duration(seconds: 1));
        if (cycle % 5 == 0) rss.add(ProcessInfo.currentRss);
      }
      final third = math.max(1, rss.length ~/ 3);
      int median(List<int> v) => ([...v]..sort())[v.length ~/ 2];
      final early = median(rss.sublist(0, third));
      final late = median(rss.sublist(rss.length - third));
      debugPrint(
        'US-23 RSS (MB) trong $_soakSeconds s: '
        '${rss.map((b) => b ~/ (1 << 20)).join(', ')}',
      );
      expect(
        late - early,
        lessThan(40 << 20),
        reason: 'bộ nhớ tăng ${(late - early) >> 20} MB',
      );
      expect(camera.pictures, greaterThan(1));

      SchedulerBinding.instance.removeTimingsCallback(onTimings);
      final builds = [for (final t in timings) t.buildDuration.inMilliseconds]
        ..sort();
      final p90 = builds[(builds.length * 0.9).floor()];
      debugPrint(
        'US-23 khung giao diện: ${builds.length}, build p90 $p90 ms, '
        'lớn nhất ${builds.last} ms',
      );
      // OpenCV không chạy trên isolate giao diện: dựng khung không bị chặn.
      // Bản debug trên máy ảo chậm hơn máy thật nhiều; độ mượt 60 khung/giây
      // kiểm trên máy thật (bản profile).
      expect(p90, lessThan(50));

      // Hành trình 8: hỏi trước khi dừng, rồi trả camera và cho màn hình tắt.
      await tester.tap(find.byTooltip('Đóng'));
      await tester.pumpAndSettle();
      expect(find.text('Dừng chấm?'), findsOneWidget);
      await tester.tap(find.text('Dừng'));
      await tester.pumpAndSettle();
      expect(find.byType(GradingCameraScreen), findsNothing);
      expect(camera.open_, isFalse);
      expect(await WakelockPlus.enabled, isFalse);
      binding.reportData = {
        'open_ms': open.elapsedMilliseconds,
        'analysis_fps': rate,
        'rss_mb': [for (final b in rss) b >> 20],
        'build_p90_ms': p90,
      };
    },
  );
}

Future<void> _waitFor(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 15),
}) async {
  final watch = Stopwatch()..start();
  while (finder.evaluate().isEmpty) {
    if (watch.elapsed > timeout) {
      fail('không thấy $finder sau ${timeout.inSeconds} s');
    }
    await tester.pump(const Duration(milliseconds: 50));
  }
}

Future<void> _hold(WidgetTester tester, Duration d) async {
  final watch = Stopwatch()..start();
  while (watch.elapsed < d) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

const _options = [
  OptionDraft(content: 'A', isCorrect: true),
  OptionDraft(content: 'B'),
  OptionDraft(content: 'C'),
  OptionDraft(content: 'D'),
];

Future<ExamSet> _seed(ProviderContainer c) async {
  final sets = c.read(examSetRepositoryProvider);
  final set = await sets.createExamSet(
    title: 'Kiểm tra 15 phút – Chương 1',
    subject: 'Toán',
    grade: 10,
    questionCount: 20,
  );
  for (var i = 0; i < 20; i++) {
    await sets.addQuestion(set.id, content: 'Câu $i', options: _options);
  }
  await c.read(variantRepositoryProvider).addVariants(set.id, [
    VariantDraft(
      code: 101,
      seed: 1,
      questionOrder: [for (var i = 0; i < 20; i++) i],
      optionOrders: [
        for (var i = 0; i < 20; i++) [0, 1, 2, 3],
      ],
      answerKey: List.filled(20, 0),
      contentHash: 'h',
    ),
  ]);
  await sets.updateExamSet(set.copyWith(status: ExamSetStatus.locked));
  return set;
}

/// Khung xám cảm biến (ngang) của từng cảnh và ảnh chụp JPEG để chấm.
Future<(Map<_Scene, List<Uint8List>>, Uint8List)> _scenes(
  SheetLayout layout,
  SheetQrPayload payload,
) async {
  final l10n = lookupAppLocalizations(const Locale('vi'));
  final pdf = await buildAnswerSheetPdf(
    layout: layout,
    payload: payload,
    texts: AnswerSheetTexts(
      title: l10n.sheetPdfTitle,
      name: l10n.sheetPdfName,
      className: l10n.sheetPdfClass,
      studentId: l10n.sheetPdfStudentId,
      variantCode: l10n.sheetPdfVariantCode,
      instructions: l10n.sheetPdfInstructions,
    ),
    fonts: await AnswerSheetFonts.load(),
  );
  final raster = (await Printing.raster(pdf, dpi: 200).toList()).single;
  // OpenCV work runs in a worker isolate: a native call that never returns
  // there cannot freeze the test isolate, so the timeout below still fires.
  final pixels = raster.pixels;
  final (width, height) = (raster.width, raster.height);
  return Isolate.run(() => _composeScenes(layout, pixels, width, height))
      .timeout(
        const Duration(minutes: 2),
        onTimeout: () => fail('dựng khung tổng hợp quá 2 phút'),
      );
}

/// Phiếu đã tô (JPEG) và các khung cảm biến của từng cảnh, từ ảnh RGBA
/// [pixels] của trang phiếu.
(Map<_Scene, List<Uint8List>>, Uint8List) _composeScenes(
  SheetLayout layout,
  Uint8List pixels,
  int width,
  int height,
) {
  final page = _onWhitePaper(pixels, width, height);
  final sx = width / layout.pageWidth;
  final sy = height / layout.pageHeight;
  for (final MapEntry(key: q, value: c) in _answers.entries) {
    final b = layout.bubblesForQuestion(q)[c];
    cv.circle(
      page,
      cv.Point((b.center.x * sx).round(), (b.center.y * sy).round()),
      (b.radius * 0.9 * sx).round(),
      cv.Scalar.all(40),
      thickness: -1,
    );
  }
  final (ok, photo) = cv.imencode('.jpg', page);
  if (!ok) throw StateError('không mã hoá được ảnh phiếu');

  // Khung dọc 720×1280 (điện thoại cầm dọc), rồi xoay về chiều cảm biến.
  Uint8List place({
    double fill = 0.85,
    double dy = 0,
    double dx = 0,
    double gain = 1,
    double blur = 0,
    bool sheet = true,
  }) {
    final canvas = cv.Mat.fromScalar(
      _sensorW,
      _sensorH,
      cv.MatType.CV_8UC1,
      cv.Scalar.all(90),
    );
    var frame = canvas;
    if (sheet) {
      final s = fill * math.min(_sensorH / page.cols, _sensorW / page.rows);
      final w = page.cols * s;
      final h = page.rows * s;
      final m = cv.Mat.fromList(2, 3, cv.MatType.CV_64FC1, [
        s,
        0.0,
        (_sensorH - w) / 2 + dx,
        0.0,
        s,
        (_sensorW - h) / 2 + dy,
      ]);
      frame = cv.warpAffine(
        page,
        m,
        (_sensorH, _sensorW),
        borderMode: cv.BORDER_TRANSPARENT,
        dst: canvas,
      );
      m.dispose();
    }
    if (blur > 0) {
      final b = cv.gaussianBlur(frame, (0, 0), blur);
      frame = b;
    }
    if (gain != 1) {
      frame = frame.convertTo(cv.MatType.CV_8UC1, alpha: gain);
    }
    final sensor = cv.rotate(frame, cv.ROTATE_90_CLOCKWISE);
    final bytes = Uint8List.fromList(sensor.data);
    sensor.dispose();
    return bytes;
  }

  final frames = {
    _Scene.empty: [place(sheet: false)],
    // Nửa dưới phiếu ra ngoài khung: chỉ còn 2 marker trên.
    _Scene.partial: [place(fill: 0.95, dy: 700)],
    _Scene.far: [place(fill: 0.4)],
    _Scene.dark: [place(gain: 0.18)],
    _Scene.blurry: [place(blur: 7)],
    _Scene.still: [place()],
    // Tay rung: mỗi khung lệch ngẫu nhiên tới 30 px.
    _Scene.shaking: [
      for (final d in [-30.0, -18.0, -6.0, 6.0, 18.0, 30.0])
        place(dx: d, dy: -d),
    ],
  };
  page.dispose();
  return (frames, photo);
}

/// Ảnh RGBA nền trong suốt sang ảnh xám trên giấy trắng.
cv.Mat _onWhitePaper(Uint8List rgba, int width, int height) {
  final out = Uint8List(width * height);
  for (var i = 0, j = 0; i < out.length; i++, j += 4) {
    final luma =
        (rgba[j] * 299 + rgba[j + 1] * 587 + rgba[j + 2] * 114) ~/ 1000;
    final alpha = rgba[j + 3];
    out[i] = (luma * alpha + 255 * (255 - alpha)) ~/ 255;
  }
  return cv.Mat.fromList(height, width, cv.MatType.CV_8UC1, out);
}
