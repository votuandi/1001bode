import 'dart:convert';
import 'dart:io';

import 'package:bode1001/core/pdf/answer_sheet_ops.dart';
import 'package:bode1001/core/sheet_layout/sheet_layout.dart';
import 'package:flutter_test/flutter_test.dart';

import '../core/pdf/answer_sheet_test_support.dart';

// Golden của phiếu mẫu: danh sách thao tác vẽ (mm) mà bộ dựng PDF nhận.
// Máy dev không có pdfium nên chưa raster được PDF ở đây; ảnh raster được
// kiểm trên máy ảo (integration_test/answer_sheet_pdf_test.dart).
// Cập nhật: fvm flutter test --update-goldens test/golden

Map<String, Object> _rect(MmRect r) => r.toJson();

Object _op(SheetOp op) => switch (op) {
  FillRectsOp(:final name, :final rects) => {
    'fill': name,
    'rects': [for (final r in rects) _rect(r)],
  },
  StrokeRectOp(:final name, :final rect) => {
    'strokeRect': name,
    'rect': _rect(rect),
  },
  StrokeCircleOp(:final name, :final center, :final radius) => {
    'circle': name,
    'center': center.toJson(),
    'radius': radius,
  },
  FillCircleOp(:final name, :final center, :final radius) => {
    'filledCircle': name,
    'center': center.toJson(),
    'radius': radius,
  },
  UnderlineOp(:final name, :final rect) => {
    'underline': name,
    'rect': _rect(rect),
  },
  TextOp() => {
    'text': op.name,
    'rect': _rect(op.rect),
    'value': op.text,
    'size': op.size,
    'weight': op.weight.name,
    'align': op.align.name,
    'vAlign': op.vAlign.name,
    'gray': op.gray,
  },
  QrOp(:final rect, :final data) => {'qr': data, 'rect': _rect(rect)},
};

void _expectGolden(
  String fileName,
  SheetLayout layout,
  SheetQrPayload payload,
) {
  final ops = answerSheetOps(
    layout: layout,
    payload: payload,
    texts: viTexts(),
  );
  final actual =
      '${const JsonEncoder.withIndent('  ').convert([for (final op in ops) _op(op)])}\n';
  final file = File('test/golden/$fileName');
  if (autoUpdateGoldenFiles) {
    file.writeAsStringSync(actual);
  }
  expect(actual, file.readAsStringSync());
}

void main() {
  test('phiếu mẫu 40 câu / mã đề 101 / ABC123 khớp golden', () {
    _expectGolden(
      'answer_sheet_v1_q40.json',
      layoutFor(questionCount: 40),
      SheetQrPayload(shortId: 'ABC123', variantCode: '101', questionCount: 40),
    );
  });

  for (final counts in const [
    SheetPartCounts(multipleChoice: 12, trueFalse: 4, shortAnswer: 6),
    SheetPartCounts(multipleChoice: 40, trueFalse: 8, shortAnswer: 6),
  ]) {
    test('US-55-AC5: phiếu 3 phần $counts khớp golden', () {
      _expectGolden(
        'answer_sheet_v2_${'$counts'.replaceAll('/', '_')}.json',
        layoutForParts(counts),
        SheetQrPayload.threeParts(
          shortId: 'ABC123',
          variantCode: '101',
          partCounts: counts,
        ),
      );
    });
  }
}
