/// Chạy bộ ảnh hồi quy OMR trên đĩa: ghép ảnh với kết quả mong đợi, chấm,
/// ghi báo cáo JSON và HTML. Dùng cho `tool/regress.dart` (US-06).
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:dartcv4/dartcv.dart' as cv;

import '../scan/scan_image.dart';
import '../scan/scan_result.dart';
import 'evaluate.dart';
import 'fixture.dart';
import 'html_report.dart';
import 'report.dart';
import 'synth_baseline.dart';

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
    this.synthDirs = const [],
    this.baselinePath,
    this.writeBaselinePath,
    this.tolerance = SynthBaseline.defaultTolerance,
    this.jobs,
  });

  final String fixturesDir;

  /// Báo cáo JSON; báo cáo HTML ghi cạnh nó (`.html`).
  final String reportPath;

  /// Báo cáo lần trước; mặc định là [reportPath] nếu đã tồn tại.
  final String? previousPath;

  /// Thoát [RegressExit.regression] khi tỉ lệ giảm so với lần trước.
  final bool failOnDecrease;

  /// `gate1`, `gate2` hoặc `gate2-v2` (phiếu 3 phần): thoát khác 0 khi gate
  /// chưa đạt.
  final String? requireGate;

  /// Ngưỡng hồi quy: dưới mức này thì thoát [RegressExit.regression].
  final double minBubbleRate;

  /// Tạo JSON cho ảnh chưa có, suy từ tên tệp theo [photoNamePattern].
  final bool writeStubs;

  /// Thư mục bộ tổng hợp (`tool/omr_synth.dart`, US-31), chấm chung với
  /// [fixturesDir]; mọi ảnh trong đó phải ghi `"source": "synthetic"`.
  final List<String> synthDirs;

  /// So số liệu bộ tổng hợp với baseline này; giảm quá [tolerance] thì thoát
  /// [RegressExit.regression] (CI, US-31).
  final String? baselinePath;

  /// Ghi số liệu bộ tổng hợp lần này thành baseline.
  final String? writeBaselinePath;

  /// Mức giảm cho phép khi so với baseline.
  final SynthTolerance tolerance;

  /// Số isolate chấm song song (bản async); mặc định số nhân CPU.
  final int? jobs;
}

/// Thư mục bộ tổng hợp mặc định của `--all`.
const defaultSynthDir = 'test_assets/omr_synth';

const usage =
    '''
Chấm toàn bộ bộ ảnh hồi quy OMR và in báo cáo.

  dart run packages/omr/tool/regress.dart [tuỳ chọn]

  --fixtures <dir>        thư mục ảnh (mặc định test/fixtures/omr)
  --report <tệp.json>     báo cáo JSON; HTML ghi cạnh (mặc định
                          build/omr_eval/report.json)
  --previous <tệp.json>   so với báo cáo này (mặc định: báo cáo cũ ở --report)
  --fail-on-decrease      thoát 1 khi tỉ lệ ô đọc đúng giảm so với lần trước
  --require-gate <gate1|gate2|gate2-v2>
                          gate2-v2 là phiếu 3 phần, ngưỡng của gate2;
                          thoát 1 khi gate không đạt, 3 khi chưa đủ ảnh thật
  --min-rate <0..1>       ngưỡng hồi quy (mặc định 0.98)
  --write-stubs           tạo JSON cho ảnh đặt tên theo kịch bản chụp
  --synth <dir>           chấm thêm bộ tổng hợp ở thư mục này (lặp được)
  --all                   bộ ảnh thật cộng bộ tổng hợp ở $defaultSynthDir
  --baseline <tệp.json>   so bộ tổng hợp với baseline; giảm thì thoát 1
  --write-baseline <tệp.json>
                          ghi số liệu bộ tổng hợp lần này thành baseline
  --tolerance <0..1>      mức giảm tỉ lệ ô đọc đúng cho phép so với baseline
                          (mặc định 0.0005)
  --jobs <n>              số isolate chấm song song (mặc định số nhân CPU)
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
  final synth = <String>[];
  String? baseline;
  String? writeBaseline;
  var tolerance = SynthBaseline.defaultTolerance;
  int? jobs;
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
        case '--synth':
          synth.add(value());
        case '--all':
          synth.add(defaultSynthDir);
        case '--baseline':
          baseline = value();
        case '--write-baseline':
          writeBaseline = value();
        case '--tolerance':
          tolerance = tolerance.withBubbleRate(double.parse(value()));
        case '--jobs':
          jobs = int.parse(value());
          if (jobs < 1) throw FormatException('--jobs phải ≥ 1: $jobs');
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
    synthDirs: {...synth}.toList(),
    baselinePath: baseline,
    writeBaselinePath: writeBaseline,
    tolerance: tolerance,
    jobs: jobs,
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

/// Chạy bộ ảnh theo [options], chấm tuần tự; in tóm tắt qua [log].
RegressRun runRegression(
  RegressOptions options, {
  void Function(String line) log = print,
}) {
  final prepared = _prepare(options, log);
  if (prepared is RegressRun) return prepared;
  final loaded = prepared as List<_Loaded>;
  final results = [
    for (final l in loaded) scanImage(l.image.readAsBytesSync()),
  ];
  return _finish(options, loaded, results, log);
}

/// Như [runRegression] nhưng chấm song song trên [RegressOptions.jobs]
/// isolate (bộ tổng hợp 2.000 ảnh, US-31).
Future<RegressRun> runRegressionAsync(
  RegressOptions options, {
  void Function(String line) log = print,
}) async {
  final prepared = _prepare(options, log);
  if (prepared is RegressRun) return prepared;
  final loaded = prepared as List<_Loaded>;
  final jobs = options.jobs ?? Platform.numberOfProcessors;
  final results = List<ScanResult?>.filled(loaded.length, null);
  var next = 0;
  var done = 0;
  Future<void> worker() async {
    while (next < loaded.length) {
      final i = next++;
      final path = loaded[i].image.path;
      results[i] = await _scanInIsolate(path);
      done++;
      if (loaded.length >= 200 && done % 200 == 0) {
        log('Đã chấm $done/${loaded.length} ảnh');
      }
    }
  }

  await Future.wait([for (var j = 0; j < jobs; j++) worker()]);
  return _finish(options, loaded, results.cast<ScanResult>(), log);
}

// Hàm cấp cao nhất: closure gửi sang isolate chỉ mang [path].
Future<ScanResult> _scanInIsolate(String path) =>
    Isolate.run(() => scanImage(File(path).readAsBytesSync()));

class _Loaded {
  const _Loaded(this.fixture, this.image);
  final PhotoFixture fixture;
  final File image;
}

/// Đọc và kiểm định dạng mọi bộ ảnh; trả [RegressRun] khi phải dừng sớm.
Object _prepare(RegressOptions options, void Function(String) log) {
  final dir = Directory(options.fixturesDir);
  if (!dir.existsSync()) {
    log('Không thấy thư mục ${options.fixturesDir}');
    return const RegressRun(RegressExit.badFixtures, null, []);
  }
  if (options.writeStubs) _writeStubs(dir, log);

  final problems = <String>[];
  final fixtures = <_Loaded>[];
  void load(Directory d, {required bool synthetic}) {
    final (pairs, pairProblems) = _pairFiles(d);
    problems.addAll(pairProblems);
    for (final (image, json) in pairs) {
      try {
        final f = _loadFixture(d, image, json);
        if (synthetic && f.source != FixtureSource.synthetic) {
          problems.add(
            '${_base(json.path)}: ảnh trong bộ tổng hợp ${d.path} phải ghi '
            '"source": "synthetic"',
          );
          continue;
        }
        fixtures.add(_Loaded(f, image));
      } on FixtureFormatException catch (e) {
        problems.add('${e.file}: ${e.message}');
      } on FormatException catch (e) {
        problems.add('${_base(json.path)}: JSON hỏng (${e.message})');
      }
    }
  }

  load(dir, synthetic: false);
  for (final path in options.synthDirs) {
    final d = Directory(path);
    if (!d.existsSync()) {
      problems.add(
        '$path: chưa có bộ tổng hợp; chạy '
        '`dart run tool/omr_synth.dart --out $path` trước',
      );
      continue;
    }
    load(d, synthetic: true);
  }
  final seen = <String>{};
  for (final l in fixtures) {
    if (!seen.add(l.fixture.name)) {
      problems.add('${l.fixture.name}: trùng tên ảnh giữa các thư mục');
    }
  }
  if ((options.baselinePath != null || options.writeBaselinePath != null) &&
      options.synthDirs.length != 1) {
    problems.add('--baseline/--write-baseline cần đúng một bộ tổng hợp');
  }
  if (problems.isNotEmpty) {
    for (final p in problems) {
      log('Lỗi bộ ảnh: $p');
    }
    return RegressRun(RegressExit.badFixtures, null, problems);
  }
  return fixtures;
}

RegressRun _finish(
  RegressOptions options,
  List<_Loaded> loaded,
  List<ScanResult> results,
  void Function(String) log,
) {
  final evaluations = <PhotoEvaluation>[];
  final overlays = <String, List<int>>{};
  for (final (i, l) in loaded.indexed) {
    final fixture = l.fixture;
    final result = results[i];
    final evaluation = evaluatePhoto(fixture, result);
    evaluations.add(evaluation);
    // Ảnh tổng hợp chỉ khoanh khi có lỗi im lặng hoặc ô đọc sai, để báo cáo
    // 2.000 ảnh không phình.
    final wantOverlay = fixture.source == FixtureSource.real
        ? !evaluation.fullyCorrect
        : evaluation.silentErrors > 0 ||
              evaluation.countBubbles(BubbleOutcome.wrong) > 0;
    if (wantOverlay && result is ScanSuccess) {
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
  var exit = RegressExit.ok;
  // Ngưỡng hồi quy áp riêng cho ảnh thật và ảnh tổng hợp của từng loại phiếu.
  final belowMin = report.sheets
      .map((x) => x.summary.bubbleRate)
      .any((rate) => rate != null && rate < options.minBubbleRate);
  if (s.silentErrors > 0 || belowMin) {
    exit = RegressExit.regression;
  }
  if (options.failOnDecrease && (report.comparison?.regressed ?? false)) {
    exit = RegressExit.regression;
  }

  final synthDir = options.synthDirs.length == 1
      ? options.synthDirs.single
      : null;
  final baselinePath = options.baselinePath;
  if (synthDir != null && baselinePath != null) {
    final path = baselinePath;
    final manifest = SynthManifest.read(synthDir);
    final file = File(path);
    if (!file.existsSync()) {
      log('Không thấy baseline $path');
      return RegressRun(RegressExit.badFixtures, report, ['thiếu $path']);
    }
    final baseline = SynthBaseline.fromJson(
      (jsonDecode(file.readAsStringSync()) as Map).cast<String, Object?>(),
    );
    if (manifest == null || !baseline.matches(manifest)) {
      final msg =
          'bộ tổng hợp ở $synthDir (${manifest ?? 'thiếu manifest'}) khác '
          'bộ của baseline (${baseline.synth}); sinh lại đúng tham số';
      log('Lỗi bộ ảnh: $msg');
      return RegressRun(RegressExit.badFixtures, report, [msg]);
    }
    final now = report.sheet(manifest.sheetVersion, FixtureSource.synthetic);
    final drops = baseline.compare(
      now.summary,
      options.tolerance,
      parts: now.parts,
    );
    log('So với baseline bộ tổng hợp ($path):');
    for (final line in baseline.describe(now.summary, parts: now.parts)) {
      log('  $line');
    }
    if (drops.isNotEmpty) {
      for (final d in drops) {
        log('  ✗ $d');
      }
      exit = RegressExit.regression;
    }
  }
  final writeBaselinePath = options.writeBaselinePath;
  if (synthDir != null && writeBaselinePath != null) {
    final path = writeBaselinePath;
    final manifest = SynthManifest.read(synthDir);
    if (manifest == null) {
      log('Lỗi bộ ảnh: $synthDir thiếu manifest, không ghi baseline');
      return RegressRun(RegressExit.badFixtures, report, ['thiếu manifest']);
    }
    final out = File(path)..parent.createSync(recursive: true);
    final now = report.sheet(manifest.sheetVersion, FixtureSource.synthetic);
    out.writeAsStringSync(
      SynthBaseline(
        synth: manifest,
        summary: now.summary,
        parts: now.parts,
      ).encode(),
    );
    log('Đã ghi baseline: $path');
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
