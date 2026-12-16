/// Chạy bộ ảnh hồi quy OMR trên đĩa: ghép ảnh với kết quả mong đợi, chấm,
/// ghi báo cáo JSON và HTML. Dùng cho `tool/regress.dart` (US-06).
library;

import 'dart:convert';
import 'dart:io';

import 'package:dartcv4/dartcv.dart' as cv;

import '../scan/scan_image.dart';
import '../scan/scan_result.dart';
import 'evaluate.dart';
import 'fixture.dart';
import 'html_report.dart';
import 'report.dart';

/// Mã thoát của CLI.
abstract final class RegressExit {
  static const ok = 0;

  /// Có lỗi im lặng, tỉ lệ ô đọc đúng dưới ngưỡng hồi quy, giảm so với lần
  /// trước (khi truyền `--previous`), hoặc gate được yêu cầu không đạt.
  static const regression = 1;

  /// Bộ ảnh sai định dạng: ảnh thiếu JSON, JSON thiếu ảnh, JSON hỏng.
  static const badFixtures = 2;

  /// `--require-gate` nhưng gate chưa kết luận được (thiếu ảnh thật).
  static const gatePending = 3;
}

const _imageExtensions = {'.jpg', '.jpeg', '.png'};

/// Tên ảnh theo kịch bản chụp: `S01-P1-HQ-THANG-PHANG.jpg` (phiếu, điện
/// thoại, ánh sáng, góc chụp, mặt giấy).
final photoNamePattern = RegExp(
  r'^(S\d{2})-(P\d)-([A-Z]+)-([A-Z0-9]+)-([A-Z]+)$',
);

class RegressOptions {
  const RegressOptions({
    required this.fixturesDir,
    required this.reportPath,
    this.previousPath,
    this.failOnDecrease = false,
    this.requireGate,
    this.minBubbleRate = 0.98,
    this.writeStubs = false,
  });

  final String fixturesDir;

  /// Báo cáo JSON; báo cáo HTML ghi cạnh nó (`.html`).
  final String reportPath;

  /// Báo cáo lần trước; mặc định là [reportPath] nếu đã tồn tại.
  final String? previousPath;

  /// Thoát [RegressExit.regression] khi tỉ lệ giảm so với lần trước.
  final bool failOnDecrease;

  /// `gate1` hoặc `gate2`: thoát khác 0 khi gate chưa đạt.
  final String? requireGate;

  /// Ngưỡng hồi quy: dưới mức này thì thoát [RegressExit.regression].
  final double minBubbleRate;

  /// Tạo JSON cho ảnh chưa có, suy từ tên tệp theo [photoNamePattern].
  final bool writeStubs;
}

const usage = '''
Chấm toàn bộ bộ ảnh hồi quy OMR và in báo cáo.

  dart run packages/omr/tool/regress.dart [tuỳ chọn]

  --fixtures <dir>        thư mục ảnh (mặc định test/fixtures/omr)
  --report <tệp.json>     báo cáo JSON; HTML ghi cạnh (mặc định
                          build/omr_eval/report.json)
  --previous <tệp.json>   so với báo cáo này (mặc định: báo cáo cũ ở --report)
  --fail-on-decrease      thoát 1 khi tỉ lệ ô đọc đúng giảm so với lần trước
  --require-gate <gate1|gate2>
                          thoát 1 khi gate không đạt, 3 khi chưa đủ ảnh thật
  --min-rate <0..1>       ngưỡng hồi quy (mặc định 0.98)
  --write-stubs           tạo JSON cho ảnh đặt tên theo kịch bản chụp
''';

/// Phân tích tham số dòng lệnh; trả `null` và in [usage] khi sai.
RegressOptions? parseRegressArgs(
  List<String> args, {
  String defaultFixtures = 'test/fixtures/omr',
  String defaultReport = 'build/omr_eval/report.json',
}) {
  var fixtures = defaultFixtures;
  var report = defaultReport;
  String? previous;
  String? gate;
  var minRate = 0.98;
  var failOnDecrease = false;
  var stubs = false;
  for (var i = 0; i < args.length; i++) {
    String value() {
      if (i + 1 >= args.length) {
        throw FormatException('thiếu giá trị ${args[i]}');
      }
      return args[++i];
    }

    try {
      switch (args[i]) {
        case '--fixtures':
          fixtures = value();
        case '--report':
          report = value();
        case '--previous':
          previous = value();
        case '--fail-on-decrease':
          failOnDecrease = true;
        case '--require-gate':
          gate = value();
          if (!GateSpec.all.any((g) => g.id == gate)) {
            throw FormatException('gate không hợp lệ: $gate');
          }
        case '--min-rate':
          minRate = double.parse(value());
        case '--write-stubs':
          stubs = true;
        default:
          throw FormatException('tham số lạ: ${args[i]}');
      }
    } on FormatException catch (e) {
      stderr
        ..writeln(e.message)
        ..write(usage);
      return null;
    }
  }
  return RegressOptions(
    fixturesDir: fixtures,
    reportPath: report,
    previousPath: previous,
    failOnDecrease: failOnDecrease,
    requireGate: gate,
    minBubbleRate: minRate,
    writeStubs: stubs,
  );
}

/// Kết quả một lần chạy.
class RegressRun {
  const RegressRun(this.exitCode, this.report, this.problems);

  final int exitCode;

  /// `null` khi bộ ảnh sai định dạng.
  final RegressionReport? report;
  final List<String> problems;
}

/// Chạy bộ ảnh theo [options]; in tóm tắt qua [log].
RegressRun runRegression(
  RegressOptions options, {
  void Function(String line) log = print,
}) {
  final dir = Directory(options.fixturesDir);
  if (!dir.existsSync()) {
    log('Không thấy thư mục ${options.fixturesDir}');
    return const RegressRun(RegressExit.badFixtures, null, []);
  }
  if (options.writeStubs) _writeStubs(dir, log);

  final (pairs, problems) = _pairFiles(dir);
  final fixtures = <(PhotoFixture, File)>[];
  for (final (image, json) in pairs) {
    try {
      fixtures.add((_loadFixture(dir, image, json), image));
    } on FixtureFormatException catch (e) {
      problems.add('${e.file}: ${e.message}');
    } on FormatException catch (e) {
      problems.add('${_base(json.path)}: JSON hỏng (${e.message})');
    }
  }
  if (problems.isNotEmpty) {
    for (final p in problems) {
      log('Lỗi bộ ảnh: $p');
    }
    return RegressRun(RegressExit.badFixtures, null, problems);
  }

  final evaluations = <PhotoEvaluation>[];
  final overlays = <String, List<int>>{};
  for (final (fixture, image) in fixtures) {
    final result = scanImage(image.readAsBytesSync());
    final evaluation = evaluatePhoto(fixture, result);
    evaluations.add(evaluation);
    if (!evaluation.fullyCorrect && result is ScanSuccess) {
      final overlay = drawOverlay(result, evaluation);
      if (overlay != null) overlays[fixture.name] = overlay;
    }
  }

  final reportFile = File(options.reportPath);
  final previousFile = File(options.previousPath ?? options.reportPath);
  Map<String, Object?>? previous;
  if (previousFile.existsSync()) {
    try {
      previous = (jsonDecode(previousFile.readAsStringSync()) as Map)
          .cast<String, Object?>();
    } on FormatException {
      log('Bỏ qua báo cáo cũ hỏng: ${previousFile.path}');
    }
  }
  final report = RegressionReport(photos: evaluations, previousJson: previous);
  reportFile.parent.createSync(recursive: true);
  reportFile.writeAsStringSync(report.encodeJson());
  final htmlFile = File(_withExtension(reportFile.path, '.html'));
  htmlFile.writeAsStringSync(renderHtmlReport(report, overlays));

  log(report.toText().trimRight());
  log('Báo cáo: ${reportFile.path}, ${htmlFile.path}');

  final s = report.summary;
  final rate = s.bubbleRate;
  var exit = RegressExit.ok;
  if (s.silentErrors > 0 || (rate != null && rate < options.minBubbleRate)) {
    exit = RegressExit.regression;
  }
  if (options.failOnDecrease && (report.comparison?.regressed ?? false)) {
    exit = RegressExit.regression;
  }
  if (options.requireGate case final id?) {
    final verdict = report.gate(id);
    if (verdict.status == GateStatus.failed) exit = RegressExit.regression;
    if (verdict.status == GateStatus.pending && exit == RegressExit.ok) {
      exit = RegressExit.gatePending;
    }
  }
  if (s.photos == 0) log('Chưa có ảnh nào trong ${options.fixturesDir}.');
  return RegressRun(exit, report, const []);
}

/// Ảnh đã nắn với ô sai khoanh đỏ, ô sát ngưỡng khoanh cam (JPEG).
List<int>? drawOverlay(ScanSuccess result, PhotoEvaluation evaluation) {
  final bytes = result.warpedImage;
  if (bytes == null) return null;
  final gray = cv.imdecode(bytes, cv.IMREAD_GRAYSCALE);
  final color = cv.cvtColor(gray, cv.COLOR_GRAY2BGR);
  final ppm = result.pxPerMm;
  final red = cv.Scalar(0, 0, 255);
  final orange = cv.Scalar(0, 140, 255);
  try {
    for (final b in evaluation.bubbles) {
      final c = switch (b.outcome) {
        BubbleOutcome.wrong => red,
        BubbleOutcome.uncertain => orange,
        _ => null,
      };
      if (c == null) continue;
      final center = cv.Point(
        (b.bubble.center.x * ppm).round(),
        (b.bubble.center.y * ppm).round(),
      );
      cv.circle(
        color,
        center,
        (b.bubble.radius * 1.6 * ppm).round(),
        c,
        thickness: 3,
      );
      center.dispose();
    }
    final (ok, out) = cv.imencode('.jpg', color);
    return ok ? out : null;
  } finally {
    gray.dispose();
    color.dispose();
  }
}

PhotoFixture _loadFixture(Directory dir, File image, File json) {
  final name = _base(image.path);
  final decoded = jsonDecode(json.readAsStringSync());
  if (decoded is! Map<String, Object?>) {
    throw FixtureFormatException(_base(json.path), 'không phải object JSON');
  }
  return PhotoFixture.fromJson(
    decoded,
    name: name,
    file: _base(json.path),
    loadSheet: (id) {
      final f = File('${dir.path}/sheets/$id.json');
      if (!f.existsSync()) {
        throw FixtureFormatException(
          _base(json.path),
          'không thấy sheets/$id.json',
        );
      }
      final s = jsonDecode(f.readAsStringSync());
      if (s is! Map<String, Object?>) {
        throw FixtureFormatException(
          'sheets/$id.json',
          'không phải object JSON',
        );
      }
      return s;
    },
  );
}

(List<(File, File)>, List<String>) _pairFiles(Directory dir) {
  final files = dir.listSync().whereType<File>().toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  final images = <String, File>{};
  final jsons = <String, File>{};
  final duplicates = <String, List<String>>{};
  for (final f in files) {
    final name = _base(f.path);
    final dot = name.lastIndexOf('.');
    if (dot <= 0) continue;
    final stem = name.substring(0, dot);
    final ext = name.substring(dot).toLowerCase();
    if (_imageExtensions.contains(ext)) {
      final other = images[stem];
      if (other != null) {
        // Hai ảnh cùng tên gốc (a.jpg, a.png) dùng chung một JSON: báo lỗi
        // thay vì lặng lẽ bỏ một ảnh.
        (duplicates[stem] ??= [_base(other.path)]).add(name);
      } else {
        images[stem] = f;
      }
    } else if (ext == '.json') {
      jsons[stem] = f;
    }
  }
  final problems = <String>[
    for (final MapEntry(key: stem, value: names) in duplicates.entries)
      '${names.join(', ')}: nhiều ảnh cùng tên gốc $stem, '
          'đổi tên để mỗi ảnh có một $stem.json riêng',
    for (final stem in images.keys)
      if (!jsons.containsKey(stem))
        '${_base(images[stem]!.path)}: thiếu $stem.json',
    for (final stem in jsons.keys)
      if (!images.containsKey(stem)) '$stem.json: thiếu ảnh $stem.jpg',
  ];
  final pairs = [
    for (final stem in images.keys)
      if (jsons.containsKey(stem)) (images[stem]!, jsons[stem]!),
  ];
  return (pairs, problems);
}

void _writeStubs(Directory dir, void Function(String) log) {
  for (final f in dir.listSync().whereType<File>()) {
    final name = _base(f.path);
    final dot = name.lastIndexOf('.');
    if (dot <= 0 ||
        !_imageExtensions.contains(name.substring(dot).toLowerCase())) {
      continue;
    }
    final stem = name.substring(0, dot);
    final json = File('${dir.path}/$stem.json');
    if (json.existsSync()) continue;
    final m = photoNamePattern.firstMatch(stem);
    if (m == null) {
      log('Bỏ qua $name: tên không theo kịch bản chụp');
      continue;
    }
    final sheet = m.group(1)!;
    if (!File('${dir.path}/sheets/$sheet.json').existsSync()) {
      log('Bỏ qua $name: không có sheets/$sheet.json');
      continue;
    }
    json.writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert({
        'schema': fixtureSchemaVersion,
        'source': FixtureSource.real.name,
        'sheet': sheet,
        'conditions': {'phone': m.group(2), 'light': m.group(3), 'angle': m.group(4), 'paper': m.group(5)},
      })}\n',
    );
    log('Đã tạo $stem.json');
  }
}

String _base(String path) => path.split(Platform.pathSeparator).last;

String _withExtension(String path, String ext) {
  final dot = path.lastIndexOf('.');
  final slash = path.lastIndexOf(Platform.pathSeparator);
  return (dot > slash ? path.substring(0, dot) : path) + ext;
}
