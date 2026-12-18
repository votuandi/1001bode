// In bảng khoảng cần đo bằng thước khi in thử phiếu (US-22).
//
//   dart run packages/omr/tool/print_reference.dart [--questions 40]
//
// Mọi giá trị lấy từ SheetLayout; xem docs/print-test.md.

import 'dart:io';

import 'package:omr/omr.dart';
import 'package:omr/regression.dart';

void main(List<String> args) {
  final i = args.indexOf('--questions');
  final questions = i >= 0 && i + 1 < args.length
      ? int.tryParse(args[i + 1])
      : 40;
  if (questions == null) {
    stderr.writeln('--questions cần một số nguyên');
    exitCode = 2;
    return;
  }
  final layout = layoutFor(questionCount: questions);
  String mm(double v) => v.toStringAsFixed(1).padLeft(6);
  stdout.writeln(
    'SheetLayout v${layout.version}, $questions câu. Đơn vị mm.\n'
    'Mã | 100%   | 97%    | 95%    | Khoảng',
  );
  for (final m in printMeasures(layout)) {
    stdout.writeln(
      '${m.id} | ${mm(m.nominalMm)} | ${mm(m.atScale(0.97))} | '
      '${mm(m.atScale(0.95))} | ${m.description}',
    );
  }
}
