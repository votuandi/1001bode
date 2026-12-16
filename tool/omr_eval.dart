// Lối tắt của US-06 ở gốc repo: `dart run tool/omr_eval.dart`.
// Cùng tham số với `packages/omr/tool/regress.dart`.

import 'dart:io';

import 'package:omr/regression.dart';

void main(List<String> args) {
  if (args.contains('--help') || args.contains('-h')) {
    stdout.write(usage);
    return;
  }
  final options = parseRegressArgs(args);
  if (options == null) {
    exitCode = RegressExit.badFixtures;
    return;
  }
  exitCode = runRegression(options).exitCode;
}
