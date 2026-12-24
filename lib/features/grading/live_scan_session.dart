import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:omr/omr.dart';

import '../../core/camera/scan_camera.dart';
import '../../core/vision/live_frame_analyzer.dart';
import '../../domain/grading.dart';
import '../../domain/student_code_conflicts.dart';
import '../../domain/submission.dart';

/// Giai đoạn của màn camera.
enum LiveScanPhase {
  /// Đang hỏi quyền hoặc mở camera.
  starting,

  /// Quyền camera bị từ chối: màn giải thích kèm "Mở Cài đặt".
  denied,

  /// Không mở được camera (máy không có camera, camera đang bận).
  unavailable,

  /// Camera đang chạy, đang tìm phiếu.
  scanning,
}

/// Điều màn camera hiển thị.
@immutable
class LiveScanView {
  const LiveScanView({
    this.phase = LiveScanPhase.starting,
    this.tracking = LiveScanState.initial,
    this.torchOn = false,
    this.capturing = false,
    this.captureCount = 0,
    this.lastCapture,
    this.showResult = false,
    this.conflict,
  });

  final LiveScanPhase phase;
  final LiveScanState tracking;
  final bool torchOn;

  /// Đang chụp và chấm một phiếu.
  final bool capturing;

  /// Số lần chụp; mỗi lần tăng thì khung chớp trắng.
  final int captureCount;

  /// Kết quả của phiếu vừa chụp; null khi chưa chụp phiếu nào.
  final CaptureOutcome? lastCapture;

  /// Thẻ kết quả của [lastCapture] (một [CaptureGraded]) đang hiện.
  final bool showResult;

  /// Phiếu vừa lưu có SBD đã có bài khác trong bộ đề (US-53): hỏi giáo viên
  /// giữ bài nào; camera không chấm phiếu khác cho tới khi trả lời.
  final StudentCodeConflict? conflict;

  /// Camera đang chờ câu trả lời cho [conflict].
  bool get paused => conflict != null;

  LiveScanView copyWith({
    LiveScanPhase? phase,
    LiveScanState? tracking,
    bool? torchOn,
    bool? capturing,
    int? captureCount,
    CaptureOutcome? lastCapture,
    bool? showResult,
    StudentCodeConflict? Function()? conflict,
  }) => LiveScanView(
    phase: phase ?? this.phase,
    tracking: tracking ?? this.tracking,
    torchOn: torchOn ?? this.torchOn,
    capturing: capturing ?? this.capturing,
    captureCount: captureCount ?? this.captureCount,
    lastCapture: lastCapture ?? this.lastCapture,
    showResult: showResult ?? this.showResult,
    conflict: conflict == null ? this.conflict : conflict(),
  );
}

/// Kết quả xử lý một phiếu vừa chụp.
sealed class CaptureOutcome {
  const CaptureOutcome();
}

/// Bộ chấm đọc được phiếu.
final class CaptureRead extends CaptureOutcome {
  const CaptureRead(this.result);

  final ScanSuccess result;
}

/// Shared sheet stored for manual code selection, without a score.
final class CapturePending extends CaptureOutcome {
  const CapturePending(this.blank);
  final bool blank;
}

/// Phiếu đã chấm điểm và đã lưu vào `submission` (US-25).
final class CaptureGraded extends CaptureOutcome {
  const CaptureGraded({
    required this.read,
    required this.grade,
    required this.submission,
    this.studentName,
    this.outsideRoster = false,
  });

  final ScanSuccess read;
  final SheetGrade grade;
  final Submission submission;
  final String? studentName;
  final bool outsideRoster;

  /// Có câu, SBD hoặc mã đề cần giáo viên xem lại.
  bool get needsReview => submission.status == SubmissionStatus.needsReview;
}

/// Đúng phiếu vừa lưu, đọc lại trong 3 giây: không lưu lần nữa (US-25-AC3).
final class CaptureRepeated extends CaptureOutcome {
  const CaptureRepeated(this.read);

  final ScanSuccess read;
}

/// Bộ chấm từ chối ảnh với lý do cụ thể (không đoán, quy tắc 2).
final class CaptureRejected extends CaptureOutcome {
  const CaptureRejected(this.failure);

  final ScanFailure failure;
}

/// Không chụp được ảnh hoặc bộ chấm gặp lỗi.
final class CaptureFailed extends CaptureOutcome {
  const CaptureFailed();
}

/// Bộ đề 3 phần chưa chấm được (US-62): không lưu gì, báo rõ lý do.
final class CaptureUnsupported extends CaptureOutcome {
  const CaptureUnsupported();
}

/// Chấm ảnh phiếu vừa chụp (US-24 thay bằng pipeline production).
typedef CaptureHandler = Future<ScanResult> Function(Uint8List jpeg);

/// Chấm điểm và lưu phiếu đọc được (US-25); mặc định chỉ báo đã đọc.
typedef ReadHandler = Future<CaptureOutcome> Function(ScanSuccess read);

Future<CaptureOutcome> _reportRead(ScanSuccess read) async => CaptureRead(read);

/// Các bài cùng SBD với phiếu vừa lưu [saved]; null khi không trùng (US-53).
typedef ConflictFinder = Future<StudentCodeConflict?> Function(
  Submission saved,
);

/// Xoá các bài [ids] cùng ảnh của chúng.
typedef SubmissionsDeleter = Future<void> Function(Set<String> ids);

Future<StudentCodeConflict?> _noConflict(Submission _) async => null;
Future<void> _deleteNothing(Set<String> _) async {}

/// Một phiên camera chấm bài (C02, US-23): hỏi quyền, mở camera, giữ màn hình
/// sáng, gửi tối đa 8 khung/giây sang isolate (bỏ khung khi isolate còn bận),
/// gộp kết quả thành dòng trạng thái, tự chụp khi phiếu giữ yên 0,5 giây.
///
/// Không ghi log ảnh, SBD hay điểm (quy tắc 7).
class LiveScanSession extends ChangeNotifier {
  LiveScanSession({
    required this._cameraFactory,
    required this._analyzerFactory,
    required this._permission,
    required this._screenAwake,
    required this._onCapture,
    ReadHandler? onRead,
    ConflictFinder? findConflict,
    SubmissionsDeleter? deleteSubmissions,
    Duration Function()? clock,
    this.resultDuration = const Duration(seconds: 2),
    bool Function()? autoAdvance,
  }) : _onRead = onRead ?? _reportRead,
       _autoAdvance = autoAdvance ?? _always,
       _findConflict = findConflict ?? _noConflict,
       _deleteSubmissions = deleteSubmissions ?? _deleteNothing,
       _clock = clock ?? _monotonic;

  static bool _always() => true;

  static final _stopwatch = Stopwatch()..start();
  static Duration _monotonic() => _stopwatch.elapsed;

  final ScanCamera Function() _cameraFactory;
  final LiveFrameAnalyzerFactory _analyzerFactory;
  final CameraPermission _permission;
  final ScreenAwake _screenAwake;
  final CaptureHandler _onCapture;
  final ReadHandler _onRead;
  final ConflictFinder _findConflict;
  final SubmissionsDeleter _deleteSubmissions;
  final Duration Function() _clock;

  /// Thẻ kết quả tự thu lại sau chừng này nếu không chạm gì.
  final Duration resultDuration;

  /// "Tự chuyển phiếu tiếp sau 2 giây" (Cài đặt, US-34), đọc lúc chấm xong
  /// mỗi phiếu; tắt thì thẻ kết quả nằm đó đến khi bấm "Tiếp tục".
  final bool Function() _autoAdvance;
  Timer? _resultTimer;
  final _tracker = LiveScanTracker();

  ScanCamera? _camera;
  LiveFrameAnalyzer? _analyzer;
  bool _busy = false;
  Duration? _lastSent;
  bool _disposed = false;

  /// Tăng mỗi lần mở hoặc đóng camera: việc bất đồng bộ của lần mở cũ thấy
  /// số khác thì dừng.
  int _generation = 0;

  LiveScanView _view = const LiveScanView();
  LiveScanView get view => _view;

  /// Camera đang mở; màn hình dùng để dựng khung xem trước.
  ScanCamera? get camera =>
      _view.phase == LiveScanPhase.scanning ? _camera : null;

  void _emit(LiveScanView next) {
    if (_disposed) return;
    _view = next;
    notifyListeners();
  }

  /// Hỏi quyền (lần đầu là hộp thoại hệ thống) rồi mở camera.
  Future<void> start() async {
    final generation = ++_generation;
    _emit(_view.copyWith(phase: LiveScanPhase.starting));
    final started = _clock();
    var access = await _permission.status();
    if (access == CameraAccess.denied) access = await _permission.request();
    if (generation != _generation) return;
    if (access != CameraAccess.granted) {
      _emit(_view.copyWith(phase: LiveScanPhase.denied));
      return;
    }
    final camera = _cameraFactory();
    try {
      _analyzer ??= await _analyzerFactory();
      await camera.open();
    } on ScanCameraException {
      await camera.close();
      if (generation == _generation) {
        _emit(_view.copyWith(phase: LiveScanPhase.unavailable));
      }
      return;
    }
    if (generation != _generation) {
      await camera.close();
      return;
    }
    _camera = camera;
    _tracker.reset();
    _lastSent = null;
    await _screenAwake.keepOn(true);
    if (_view.torchOn) await _setTorchSafely(camera, true);
    _emit(
      _view.copyWith(
        phase: LiveScanPhase.scanning,
        tracking: LiveScanState.initial,
      ),
    );
    debugLogCameraTiming('preview ready', _clock() - started);
    await camera.startFrames(_onFrame);
  }

  /// Đóng camera khi app ra nền; [start] mở lại khi quay về.
  Future<void> stop() async {
    _generation++;
    final camera = _camera;
    _camera = null;
    _busy = false;
    _resultTimer?.cancel();
    if (_view.phase == LiveScanPhase.scanning) {
      _emit(
        _view.copyWith(
          phase: LiveScanPhase.starting,
          capturing: false,
          showResult: false,
        ),
      );
    }
    await _screenAwake.keepOn(false);
    await camera?.close();
  }

  /// Quay về từ Cài đặt: thử lại nếu quyền đã được cho.
  Future<void> retryAfterSettings() async {
    if (_view.phase != LiveScanPhase.denied) return;
    if (await _permission.status() == CameraAccess.granted) await start();
  }

  Future<void> openSettings() => _permission.openSettings();

  Future<void> toggleTorch() async {
    final on = !_view.torchOn;
    final camera = _camera;
    if (camera != null && !await _setTorchSafely(camera, on)) return;
    _emit(_view.copyWith(torchOn: on));
  }

  Future<bool> _setTorchSafely(ScanCamera camera, bool on) async {
    try {
      await camera.setTorch(on);
      return true;
    } on ScanCameraException {
      return false;
    }
  }

  /// Thu thẻ kết quả lại ("Tiếp tục" hoặc hết [resultDuration]).
  void dismissResult() {
    _resultTimer?.cancel();
    if (_view.showResult) _emit(_view.copyWith(showResult: false));
  }

  /// Nút chụp thủ công.
  Future<void> captureNow() async {
    if (_camera == null || _view.capturing || _view.paused) return;
    _tracker.markCaptured();
    await _capture();
  }

  void _onFrame(LumaFrame frame) {
    final analyzer = _analyzer;
    // Hộp thoại trùng SBD đang mở: không gửi khung. Bộ theo dõi giữ nguyên
    // trạng thái, nên phiếu vừa chụp còn nằm dưới camera không bị chụp lại
    // khi đóng hộp thoại (US-53-AC3).
    if (analyzer == null || _busy || _view.capturing || _view.paused) return;
    final now = _clock();
    final last = _lastSent;
    if (last != null && now - last < LiveScanTuning.minFrameInterval) return;
    _busy = true;
    _lastSent = now;
    final generation = _generation;
    analyzer.analyze(frame).then((analysis) {
      _busy = false;
      if (analysis == null || generation != _generation || _disposed) return;
      if (_view.capturing || _view.paused) return;
      final tracking = _tracker.update(analysis, now);
      _emit(_view.copyWith(tracking: tracking));
      if (tracking.capture) unawaited(_capture());
    });
  }

  Future<void> _capture() async {
    final camera = _camera;
    if (camera == null) return;
    final generation = _generation;
    _resultTimer?.cancel();
    _emit(
      _view.copyWith(
        capturing: true,
        captureCount: _view.captureCount + 1,
        showResult: false,
      ),
    );
    CaptureOutcome outcome;
    try {
      final jpeg = await camera.takePicture();
      outcome = switch (await _onCapture(jpeg)) {
        final ScanSuccess s => await _onRead(s),
        final ScanFailure f => CaptureRejected(f),
      };
    } on Object {
      outcome = const CaptureFailed();
    }
    if (generation != _generation) return;
    // Tìm bài trùng SBD trước khi thôi "đang chụp", để không khung nào kịp
    // chụp phiếu khác trước khi hộp thoại hiện (US-53-AC3).
    StudentCodeConflict? conflict;
    if (outcome is CaptureGraded) {
      try {
        conflict = await _findConflict(outcome.submission);
      } on Object {
        // Cả hai bài vẫn lưu; giáo viên thấy chúng trong danh sách kết quả.
        conflict = null;
      }
      if (generation != _generation) return;
    }
    final graded = outcome is CaptureGraded;
    _emit(
      _view.copyWith(
        capturing: false,
        lastCapture: outcome,
        showResult: graded,
        conflict: () => conflict,
      ),
    );
    if (graded && _autoAdvance()) {
      _resultTimer = Timer(resultDuration, dismissResult);
    }
  }

  /// Câu trả lời của giáo viên cho [LiveScanView.conflict] (DS-06, US-53):
  /// xoá bài bị bỏ theo cùng quy tắc với chấm ảnh thư viện (US-30), rồi
  /// camera chấm tiếp. "Giữ bài cũ" thu luôn thẻ kết quả của bài vừa bỏ.
  Future<void> resolveConflict(DuplicateStudentChoice choice) async {
    final conflict = _view.conflict;
    if (conflict == null) return;
    final drop = submissionsToDrop([conflict], choice);
    try {
      if (drop.isNotEmpty) await _deleteSubmissions(drop);
    } on Object {
      // Không xoá được: mọi bài vẫn còn, như "Lưu cả hai".
    }
    final dropNew = drop.contains(conflict.added.last.id);
    if (dropNew) _resultTimer?.cancel();
    _emit(
      _view.copyWith(conflict: () => null, showResult: dropNew ? false : null),
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    _resultTimer?.cancel();
    final camera = _camera;
    _camera = null;
    unawaited(_screenAwake.keepOn(false));
    unawaited(camera?.close());
    unawaited(_analyzer?.close());
    _analyzer = null;
    super.dispose();
  }
}

/// Đồng hồ đơn điệu của phiên camera; null là đồng hồ thật (test ghi đè).
final liveScanClockProvider = Provider<Duration Function()?>((ref) => null);
