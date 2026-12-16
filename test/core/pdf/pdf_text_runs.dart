import 'dart:convert';
import 'dart:typed_data';

import 'package:pdf/pdf.dart';

/// Một lần vẽ chữ (BT … ET) đọc từ PDF không nén.
class PdfTextRun {
  const PdfTextRun(this.xMm, this.baselineMm, this.size);

  /// Toạ độ điểm bắt đầu, mm từ mép trái trang.
  final double xMm;

  /// Đường chân chữ, mm từ mép trên trang.
  final double baselineMm;

  /// Cỡ chữ (pt).
  final double size;

  @override
  String toString() => 'PdfTextRun($xMm, $baselineMm, ${size}pt)';
}

/// Đọc vị trí các lần vẽ chữ trong luồng nội dung của trang PDF [bytes]
/// (dựng với `compress: false`). Chỉ hỗ trợ ma trận `cm` tịnh tiến/co giãn
/// và `Td`, đủ cho cách package `pdf` ghi phiếu.
List<PdfTextRun> readTextRuns(Uint8List bytes, double pageHeightMm) {
  final text = latin1.decode(bytes);
  final streams = RegExp(r'stream\r?\n([\s\S]*?)endstream')
      .allMatches(text)
      .map((m) => m.group(1)!)
      .toList();
  final content = streams.reduce(
    (a, b) => ' Tf'.allMatches(a).length >= ' Tf'.allMatches(b).length ? a : b,
  );

  final tokens = RegExp(
    r'\[|\]|<[0-9a-fA-F]*>|\([^)]*\)|/[^\s\[\]<>/()]+|[^\s\[\]<>/()]+',
  ).allMatches(content).map((m) => m.group(0)!);

  // Ma trận [a, d, e, f] (không xoay).
  var ctm = [1.0, 1.0, 0.0, 0.0];
  final stack = <List<double>>[];
  final operands = <String>[];
  var size = 0.0;
  var tx = 0.0;
  var ty = 0.0;
  final runs = <PdfTextRun>[];

  for (final t in tokens) {
    switch (t) {
      case 'q':
        stack.add(List.of(ctm));
      case 'Q':
        ctm = stack.removeLast();
      case 'cm':
        final n = operands.reversed
            .take(6)
            .toList()
            .reversed
            .map(double.parse)
            .toList();
        ctm = [
          ctm[0] * n[0],
          ctm[1] * n[3],
          ctm[0] * n[4] + ctm[2],
          ctm[1] * n[5] + ctm[3],
        ];
      case 'BT':
        tx = 0;
        ty = 0;
      case 'Tf':
        size = double.parse(operands.last);
      case 'Td':
        tx += double.parse(operands[operands.length - 2]);
        ty += double.parse(operands.last);
      case 'Tj' || 'TJ':
        final x = ctm[0] * tx + ctm[2];
        final y = ctm[1] * ty + ctm[3];
        runs.add(
          PdfTextRun(
            x / PdfPageFormat.mm,
            pageHeightMm - y / PdfPageFormat.mm,
            size,
          ),
        );
    }
    if (RegExp(r'^[A-Za-z*"]+$').hasMatch(t)) {
      operands.clear();
    } else {
      operands.add(t);
    }
  }
  return runs;
}
