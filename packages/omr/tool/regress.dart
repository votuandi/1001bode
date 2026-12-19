// Chấm toàn bộ bộ ảnh hồi quy OMR và in báo cáo (US-06).
//
//   dart run packages/omr/tool/regress.dart --fixtures test/fixtures/omr
//
// Xem `test/fixtures/omr/README.md` cho định dạng và mã thoát.

import 'dart:io';

import 'package:omr/regression.dart';

Future<void> main(List<String> args) async {
  if (args.contains('--help') || args.contains('-h')) {
    stdout.write(usage);
    return;
  }
  final options = parseRegressArgs(args);
  if (options == null) {
    exitCode = RegressExit.badFixtures;
    return;
  }
  exitCode = (await runRegressionAsync(options)).exitCode;
}
