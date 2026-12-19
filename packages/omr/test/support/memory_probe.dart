// Đo bộ nhớ khi chấm một phiếu, trong tiến trình riêng để số đo không lẫn
// với test khác. Dùng: dart run test/support/memory_probe.dart <ảnh>
// In ra một dòng JSON: {"baselineMb":…, "peakMb":…, "deltaMb":…, "ok":…}.

import 'dart:convert';
import 'dart:io';

import 'package:dartcv4/dartcv.dart' as cv;
import 'package:omr/omr.dart';

void main(List<String> args) {
  final bytes = File(args.single).readAsBytesSync();
  // Nạp thư viện OpenCV trước khi lấy mốc: chi phí nạp một lần của tiến
  // trình, không phải của mỗi phiếu.
  final warm = cv.Mat.fromScalar(
    64,
    64,
    cv.MatType.CV_8UC1,
    cv.Scalar.all(255),
  );
  final (_, png) = cv.imencode('.png', warm);
  warm.dispose();
  scanImage(png);
  const target = ExamSetTarget(
    shortId: 'ABC234',
    variantQuestionCounts: {102: 20},
  );
  const mb = 1024 * 1024;
  // Đỉnh RSS của tiến trình gồm cả lúc `dart run` biên dịch và chạy build
  // hook trước khi tới đây. Trên Linux đặt lại đỉnh (VmHWM) ngay tại mốc để
  // chỉ đo lần chấm; nơi khác dùng maxRss (số đo lớn hơn thật, an toàn).
  final resetPeak = _resetPeakRss();
  final baseline = ProcessInfo.currentRss;
  final result = const ScanPipeline(target).process(bytes);
  final peak = resetPeak ? _peakRssLinux() : ProcessInfo.maxRss;
  stdout.writeln(
    jsonEncode({
      'baselineMb': baseline / mb,
      'peakMb': peak / mb,
      'deltaMb': (peak - baseline) / mb,
      'ok': result is ScanSuccess,
      'peakReset': resetPeak,
    }),
  );
}

bool _resetPeakRss() {
  if (!Platform.isLinux) return false;
  try {
    // Không mở kiểu ghi đè: /proc từ chối O_TRUNC.
    File('/proc/self/clear_refs').openSync(mode: FileMode.writeOnly)
      ..writeStringSync('5')
      ..closeSync();
    return true;
  } on FileSystemException {
    return false;
  }
}

int _peakRssLinux() {
  final status = File('/proc/self/status').readAsLinesSync();
  final line = status.firstWhere((l) => l.startsWith('VmHWM:'));
  final kb = int.parse(line.split(RegExp(r'\s+'))[1]);
  return kb * 1024;
}
