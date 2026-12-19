/// CLI của bộ sinh ca test (US-31): `dart run tool/omr_synth.dart`.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import '../regression/synth_baseline.dart';
import 'synth_case.dart';

class SynthOptions {
  const SynthOptions({
    this.count = 2000,
    this.outDir = 'test_assets/omr_synth',
    this.seedStart = 1,
    this.jobs,
  });

  final int count;
  final String outDir;
  final int seedStart;

  /// Số isolate sinh song song; mặc định số nhân CPU.
  final int? jobs;
}

const synthUsage = '''
Sinh bộ ca test tổng hợp cho bộ chấm OMR: mỗi ca một ảnh JPEG và một JSON
kết quả mong đợi ("source": "synthetic"). Không bao giờ dùng để tuyên bố đạt
Gate 1 hay Gate 2.

  dart run tool/omr_synth.dart [tuỳ chọn]

  --count <n>        số ca (mặc định 2000)
  --out <dir>        thư mục ghi (mặc định test_assets/omr_synth); ảnh synth-*
                     cũ trong thư mục bị xoá trước khi sinh
  --seed-start <n>   seed của ca đầu tiên (mặc định 1)
  --jobs <n>         số isolate song song (mặc định số nhân CPU)
''';

/// Phân tích tham số; trả `null` và in [synthUsage] khi sai.
SynthOptions? parseSynthArgs(List<String> args) {
  var count = 2000;
  var out = 'test_assets/omr_synth';
  var seedStart = 1;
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
        case '--count':
          count = int.parse(value());
          if (count < 1) throw FormatException('--count phải ≥ 1: $count');
        case '--out':
          out = value();
        case '--seed-start':
          seedStart = int.parse(value());
          if (seedStart < 0) throw FormatException('--seed-start phải ≥ 0');
        case '--jobs':
          jobs = int.parse(value());
          if (jobs < 1) throw FormatException('--jobs phải ≥ 1: $jobs');
        default:
          throw FormatException('tham số lạ: ${args[i]}');
      }
    } on FormatException catch (e) {
      stderr
        ..writeln(e.message)
        ..write(synthUsage);
      return null;
    }
  }
  return SynthOptions(
    count: count,
    outDir: out,
    seedStart: seedStart,
    jobs: jobs,
  );
}

/// Sinh bộ ca theo [options]; in tiến độ qua [log].
Future<SynthManifest> writeSynthSet(
  SynthOptions options, {
  void Function(String line) log = print,
}) async {
  final dir = Directory(options.outDir)..createSync(recursive: true);
  for (final f in dir.listSync().whereType<File>()) {
    final name = f.uri.pathSegments.last;
    if (name.startsWith('synth-') || name == synthManifestFile) f.deleteSync();
  }
  final jobs = options.jobs ?? Platform.numberOfProcessors;
  final sw = Stopwatch()..start();
  var next = 0;
  var done = 0;
  Future<void> worker() async {
    while (next < options.count) {
      final seed = options.seedStart + next++;
      await _writeInIsolate(seed, dir.path);
      done++;
      if (done % 200 == 0 || done == options.count) {
        log('Đã sinh $done/${options.count} ca');
      }
    }
  }

  await Future.wait([for (var j = 0; j < jobs; j++) worker()]);
  final manifest = SynthManifest(
    generator: synthGeneratorVersion,
    count: options.count,
    seedStart: options.seedStart,
  )..write(dir.path);
  log(
    'Xong: ${options.count} ca trong ${dir.path} '
    '(${(sw.elapsedMilliseconds / 1000).toStringAsFixed(1)} s, $manifest)',
  );
  return manifest;
}

// Hàm cấp cao nhất: closure gửi sang isolate chỉ mang seed và đường dẫn.
Future<void> _writeInIsolate(int seed, String dir) =>
    Isolate.run(() => writeSynthCase(seed, dir));

/// Sinh và ghi một ca: `<dir>/synth-<seed>.jpg` và `.json`.
void writeSynthCase(int seed, String dir) {
  final c = generateSynthCase(seed);
  File('$dir/${c.name}.jpg').writeAsBytesSync(c.render());
  File('$dir/${c.name}.json').writeAsStringSync(
    '${const JsonEncoder.withIndent('  ').convert(c.toFixtureJson())}\n',
  );
}
