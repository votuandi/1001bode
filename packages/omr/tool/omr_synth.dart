// Bộ sinh ca test khép vòng của bộ chấm OMR (US-31).
//
//   dart run tool/omr_synth.dart --count 2000
//
// Ghi ảnh và JSON mong đợi vào test_assets/omr_synth/ (mặc định); chấm bằng
// `dart run tool/omr_eval.dart --all`. Ảnh tổng hợp không bao giờ được tính
// cho Gate 1 hay Gate 2.

import 'dart:io';

import 'package:omr/synth.dart';

Future<void> main(List<String> args) async {
  if (args.contains('--help') || args.contains('-h')) {
    stdout.write(synthUsage);
    return;
  }
  final options = parseSynthArgs(args);
  if (options == null) {
    exitCode = 2;
    return;
  }
  await writeSynthSet(options);
}
