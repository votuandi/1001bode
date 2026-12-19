import 'dart:async';
import 'dart:typed_data';

import 'package:bode1001/core/camera/scan_camera.dart';
import 'package:bode1001/domain/student_code_conflicts.dart';
import 'package:bode1001/domain/submission.dart';
import 'package:bode1001/features/grading/live_scan_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omr/omr.dart';

import '../../support/fake_scan_camera.dart';
import '../../support/scan_results.dart';

const _failure = ScanFailure(
  error: ScanErrorCode.markerNotFound,
  detail: 'test',
  missingMarkerIds: [2],
  elapsedMs: 1,
);

class _Harness {
  _Harness({
    CameraAccess access = CameraAccess.granted,
    CameraAccess? onRequest,
    String? openError,
    ScanResult result = _failure,
    ReadHandler? onRead,
    ConflictFinder? findConflict,
    SubmissionsDeleter? deleteSubmissions,
    bool Function()? autoAdvance,
  }) : permission = FakeCameraPermission(access, onRequest: onRequest),
       camera = FakeScanCamera(openError: openError) {
    session = LiveScanSession(
      cameraFactory: () => camera,
      analyzerFactory: () async => analyzer,
      permission: permission,
      screenAwake: awake,
      onCapture: (jpeg) async {
        captured.add(jpeg);
        return result;
      },
      onRead: onRead,
      findConflict: findConflict,
      deleteSubmissions: deleteSubmissions,
      clock: () => now,
      resultDuration: const Duration(milliseconds: 50),
      autoAdvance: autoAdvance,
    );
  }

  final FakeCameraPermission permission;
  final FakeScanCamera camera;
  final analyzer = FakeFrameAnalyzer();
  final awake = FakeScreenAwake();
  final captured = <Uint8List>[];
  late final LiveScanSession session;
  Duration now = Duration.zero;

  /// Một khung camera tới sau [after], rồi chờ kết quả phân tích.
  Future<void> frame(FrameAnalysis a, {int after = 125}) async {
    now += Duration(milliseconds: after);
    analyzer.next = a;
    camera.emit();
    await pumpEventQueue();
  }
}

void main() {
  test('asks for the camera, opens it and keeps the screen on', () async {
    final h = _Harness(
      access: CameraAccess.denied,
      onRequest: CameraAccess.granted,
    );
    await h.session.start();
    expect(h.permission.requests, 1);
    expect(h.session.view.phase, LiveScanPhase.scanning);
    expect(h.camera.log, ['open', 'startFrames']);
    expect(h.awake.on, isTrue);
    expect(h.session.camera, same(h.camera));
  });

  test(
    'a refusal shows the explanation, Settings can allow it later',
    () async {
      final h = _Harness(access: CameraAccess.denied);
      await h.session.start();
      expect(h.session.view.phase, LiveScanPhase.denied);
      expect(h.camera.log, isEmpty);
      expect(h.awake.on, isFalse);

      await h.session.openSettings();
      expect(h.permission.settingsOpened, 1);
      h.permission.current = CameraAccess.granted;
      await h.session.retryAfterSettings();
      expect(h.session.view.phase, LiveScanPhase.scanning);
    },
  );

  test('a permanent refusal does not ask again', () async {
    final h = _Harness(access: CameraAccess.permanentlyDenied);
    await h.session.start();
    expect(h.permission.requests, 0);
    expect(h.session.view.phase, LiveScanPhase.denied);
  });

  test('a busy camera is reported, not left black', () async {
    final h = _Harness(openError: 'CameraAccessDenied');
    await h.session.start();
    expect(h.session.view.phase, LiveScanPhase.unavailable);
    expect(h.camera.log, ['open', 'close']);
  });

  test(
    'sends at most 8 frames a second and none while one is analysed',
    () async {
      final h = _Harness();
      await h.session.start();
      // 30 khung/giây trong 1 giây.
      for (var i = 0; i < 30; i++) {
        await h.frame(frameWith(const {}), after: 33);
      }
      expect(h.analyzer.calls, inInclusiveRange(5, 8));

      h.analyzer
        ..calls = 0
        ..hold = true;
      for (var i = 0; i < 10; i++) {
        await h.frame(frameWith(const {}), after: 200);
      }
      expect(h.analyzer.calls, 1, reason: 'khung đến khi isolate bận bị bỏ');
      h.analyzer
        ..hold = false
        ..release();
    },
  );

  test('maps frames to the status line and the lit corners', () async {
    final h = _Harness();
    await h.session.start();
    Future<LiveScanStatus> status(FrameAnalysis a) async {
      await h.frame(a);
      return h.session.view.tracking.status;
    }

    expect(await status(frameWith(const {})), LiveScanStatus.noSheet);
    expect(
      await status(frameWith({MarkerCorner.topLeft, MarkerCorner.topRight})),
      LiveScanStatus.partialSheet,
    );
    expect(h.session.view.tracking.foundCorners, {
      MarkerCorner.topLeft,
      MarkerCorner.topRight,
    });
    expect(
      await status(frameWith(allCorners, spread: 0.25)),
      LiveScanStatus.tooFar,
    );
    expect(
      await status(frameWith(allCorners, meanLuma: 20)),
      LiveScanStatus.tooDark,
    );
    expect(
      await status(frameWith(allCorners, sharpness: 0.1)),
      LiveScanStatus.blurry,
    );
    expect(
      await status(frameWith(allCorners, dx: 0.05)),
      LiveScanStatus.shaking,
    );
  });

  test(
    'captures by itself after half a second still, once per sheet',
    () async {
      final h = _Harness();
      await h.session.start();
      for (var i = 0; i < 8; i++) {
        await h.frame(frameWith(allCorners));
      }
      expect(h.camera.pictures, 1);
      expect(h.captured, hasLength(1));
      expect(h.session.view.captureCount, 1);
      expect(h.session.view.lastCapture, isA<CaptureRejected>());
      expect(h.session.view.capturing, isFalse);
      expect(h.session.view.tracking.status, LiveScanStatus.awaitingNextSheet);

      await h.frame(frameWith(const {}));
      for (var i = 0; i < 8; i++) {
        await h.frame(frameWith(allCorners));
      }
      expect(h.camera.pictures, 2);
    },
  );

  test('the shutter captures at once', () async {
    final h = _Harness();
    await h.session.start();
    await h.session.captureNow();
    expect(h.camera.pictures, 1);
    expect(h.session.view.lastCapture, isA<CaptureRejected>());
  });

  test('US-25-AC2 the result card shows only once the sheet is saved, '
      'then folds away by itself', () async {
    final saving = Completer<CaptureOutcome>();
    final h = _Harness(
      result: fakeScanSuccess(),
      onRead: (read) => saving.future,
    );
    await h.session.start();
    final capture = h.session.captureNow();
    await pumpEventQueue();
    expect(h.session.view.capturing, isTrue);
    expect(h.session.view.showResult, isFalse);

    saving.complete(fakeGraded());
    await capture;
    expect(h.session.view.lastCapture, isA<CaptureGraded>());
    expect(h.session.view.showResult, isTrue);

    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(h.session.view.showResult, isFalse);
  });

  test('US-34 with "Tự chuyển phiếu tiếp" off the result card stays until '
      '"Tiếp tục"; the setting is read at each sheet', () async {
    var autoAdvance = false;
    final h = _Harness(
      result: fakeScanSuccess(),
      onRead: (_) async => fakeGraded(),
      autoAdvance: () => autoAdvance,
    );
    await h.session.start();
    await h.session.captureNow();
    expect(h.session.view.showResult, isTrue);
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(h.session.view.showResult, isTrue);
    h.session.dismissResult();
    expect(h.session.view.showResult, isFalse);

    autoAdvance = true;
    await h.session.captureNow();
    expect(h.session.view.showResult, isTrue);
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(h.session.view.showResult, isFalse);
  });

  test('"Tiếp tục" folds the card; a repeated sheet shows no card', () async {
    CaptureOutcome next = fakeGraded();
    final h = _Harness(result: fakeScanSuccess(), onRead: (_) async => next);
    await h.session.start();
    await h.session.captureNow();
    expect(h.session.view.showResult, isTrue);
    h.session.dismissResult();
    expect(h.session.view.showResult, isFalse);

    next = CaptureRepeated(fakeScanSuccess());
    await h.session.captureNow();
    expect(h.session.view.lastCapture, isA<CaptureRepeated>());
    expect(h.session.view.showResult, isFalse);
  });

  test('torch follows the button and survives a camera restart', () async {
    final h = _Harness();
    await h.session.start();
    await h.session.toggleTorch();
    expect(h.camera.torch, isTrue);
    expect(h.session.view.torchOn, isTrue);
    await h.session.stop();
    await h.session.start();
    expect(h.camera.torch, isTrue);
    await h.session.toggleTorch();
    expect(h.camera.torch, isFalse);
  });

  test(
    'going to the background frees the camera and lets the screen sleep',
    () async {
      final h = _Harness();
      await h.session.start();
      await h.session.stop();
      expect(h.camera.log.last, 'close');
      expect(h.awake.on, isFalse);
      expect(h.session.camera, isNull);
      // Khung muộn sau khi đóng không đổi gì.
      await h.frame(frameWith(allCorners));
      expect(h.analyzer.calls, 0);
    },
  );

  group('US-53 repeated student number', () {
    final old = Submission(
      id: 'old',
      variantId: 'v1',
      studentCode: '012345',
      rawMarks: const [],
      score: 7.5,
      status: SubmissionStatus.auto,
      scannedAt: DateTime(2026, 12, 19),
    );

    _Harness harness({
      required List<String> deleted,
      Future<StudentCodeConflict?> Function(Submission)? find,
    }) => _Harness(
      result: fakeScanSuccess(),
      onRead: (read) async => fakeGraded(read: read, id: 'new'),
      findConflict:
          find ??
          (saved) async => StudentCodeConflict(
            studentCode: '012345',
            earlier: [old],
            added: [saved],
          ),
      deleteSubmissions: (ids) async => deleted.addAll(ids),
    );

    test('a saved sheet whose number has a sheet pauses the camera until '
        'answered', () async {
      final deleted = <String>[];
      final h = harness(deleted: deleted);
      await h.session.start();
      await h.session.captureNow();
      final view = h.session.view;
      expect(view.lastCapture, isA<CaptureGraded>());
      expect(view.showResult, isTrue, reason: 'thẻ kết quả hiện như thường');
      expect(view.conflict?.studentCode, '012345');
      expect(view.conflict?.earlier, [old]);

      // Paused: no frame analysed, the shutter does nothing.
      for (var i = 0; i < 8; i++) {
        await h.frame(frameWith(allCorners));
      }
      expect(h.analyzer.calls, 0);
      await h.session.captureNow();
      expect(h.captured, hasLength(1));

      await h.session.resolveConflict(DuplicateStudentChoice.keepBoth);
      expect(deleted, isEmpty);
      expect(h.session.view.conflict, isNull);
      await h.frame(frameWith(allCorners));
      expect(h.analyzer.calls, 1, reason: 'đóng hộp thoại thì chấm tiếp');
    });

    test('"Thay bằng bài mới" drops the old sheet', () async {
      final deleted = <String>[];
      final h = harness(deleted: deleted);
      await h.session.start();
      await h.session.captureNow();
      await h.session.resolveConflict(DuplicateStudentChoice.replaceWithNew);
      expect(deleted, ['old']);
      expect(h.session.view.showResult, isTrue);
    });

    test('"Giữ bài cũ" drops the new sheet and folds its card', () async {
      final deleted = <String>[];
      final h = harness(deleted: deleted);
      await h.session.start();
      await h.session.captureNow();
      await h.session.resolveConflict(DuplicateStudentChoice.keepOld);
      expect(deleted, ['new']);
      expect(h.session.view.showResult, isFalse);
      expect(h.session.view.conflict, isNull);
    });

    test(
      'no question when nothing shares the number or the lookup fails',
      () async {
        final h = harness(deleted: [], find: (_) async => null);
        await h.session.start();
        await h.session.captureNow();
        expect(h.session.view.conflict, isNull);

        final failing = harness(
          deleted: [],
          find: (_) async => throw StateError('db'),
        );
        await failing.session.start();
        await failing.session.captureNow();
        expect(failing.session.view.lastCapture, isA<CaptureGraded>());
        expect(failing.session.view.conflict, isNull);
      },
    );

    test('the question survives the app going to the background', () async {
      final h = harness(deleted: []);
      await h.session.start();
      await h.session.captureNow();
      await h.session.stop();
      await h.session.start();
      expect(h.session.view.conflict, isNotNull);
      await h.frame(frameWith(allCorners));
      expect(h.analyzer.calls, 0);
    });
  });

  test('dispose closes camera, analyzer and the wake lock', () async {
    final h = _Harness();
    await h.session.start();
    h.session.dispose();
    await pumpEventQueue();
    expect(h.camera.log.last, 'close');
    expect(h.analyzer.closed, isTrue);
    expect(h.awake.on, isFalse);
  });
}
