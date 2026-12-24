import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../sheet_layout/sheet_layout.dart';
import 'answer_sheet_ops.dart';
import 'sheet_pdf_style.dart';

export 'answer_sheet_ops.dart' show AnswerSheetTexts, SheetFill, SheetPartTexts;

/// Font nhúng vào PDF phiếu. Font mặc định của `pdf` (Helvetica) không có
/// dấu tiếng Việt nên mọi chữ phải dùng font này.
class AnswerSheetFonts {
  const AnswerSheetFonts({required this.regular, required this.bold});

  static const regularAsset = 'assets/fonts/BeVietnamPro-Regular.ttf';
  static const boldAsset = 'assets/fonts/BeVietnamPro-SemiBold.ttf';

  final pw.Font regular;
  final pw.Font bold;

  static Future<AnswerSheetFonts> load([AssetBundle? bundle]) async {
    final source = bundle ?? rootBundle;
    final (regular, bold) = await (
      source.load(regularAsset),
      source.load(boldAsset),
    ).wait;
    return AnswerSheetFonts(
      regular: pw.Font.ttf(regular),
      bold: pw.Font.ttf(bold),
    );
  }
}

/// Mức sửa lỗi của QR trên phiếu (M: khôi phục ~15% mô-đun hỏng).
const answerSheetQrCorrection = pw.BarcodeQRCorrectionLevel.medium;

/// Dựng PDF một trang phiếu trả lời từ [layout].
///
/// Chỉ đổi mm sang pt và lật trục y; vị trí mọi thành phần đến từ
/// [answerSheetOps], tức từ `SheetLayout`.
Future<Uint8List> buildAnswerSheetPdf({
  required SheetLayout layout,
  required SheetQrPayload payload,
  required AnswerSheetTexts texts,
  required AnswerSheetFonts fonts,
  SheetFill? fill,
  @visibleForTesting bool compress = true,
}) {
  final doc = pw.Document(
    theme: pw.ThemeData.withFont(base: fonts.regular, bold: fonts.bold),
    title: payload.encode(),
    compress: compress,
  );
  doc.addPage(
    answerSheetPage(
      layout: layout,
      payload: payload,
      texts: texts,
      fonts: fonts,
      fill: fill,
    ),
  );
  return doc.save();
}

/// Trang phiếu trả lời của [payload], để thêm vào một tài liệu nhiều trang
/// (gói PDF, US-21). Mọi toạ độ đến từ [layout].
pw.Page answerSheetPage({
  required SheetLayout layout,
  required SheetQrPayload payload,
  required AnswerSheetTexts texts,
  required AnswerSheetFonts fonts,
  SheetFill? fill,
}) {
  final ops = answerSheetOps(
    layout: layout,
    payload: payload,
    texts: texts,
    fill: fill,
  );
  final width = _pt(layout.pageWidth);
  final height = _pt(layout.pageHeight);
  return pw.Page(
    pageFormat: PdfPageFormat(width, height),
    margin: pw.EdgeInsets.zero,
    theme: pw.ThemeData.withFont(base: fonts.regular, bold: fonts.bold),
    build: (context) => pw.SizedBox(
      width: width,
      height: height,
      child: pw.Stack(
        children: [
          pw.Positioned(
            left: 0,
            top: 0,
            child: pw.CustomPaint(
              size: PdfPoint(width, height),
              painter: (canvas, size) => _paintShapes(canvas, size, ops),
            ),
          ),
          for (final op in ops)
            if (op case TextOp()) _text(op, fonts),
          for (final op in ops)
            if (op case QrOp(:final rect, :final data))
              _box(
                rect,
                pw.BarcodeWidget(
                  data: data,
                  barcode: pw.Barcode.qrCode(
                    errorCorrectLevel: answerSheetQrCorrection,
                  ),
                  width: _pt(rect.width),
                  height: _pt(rect.height),
                  drawText: false,
                ),
              ),
        ],
      ),
    ),
  );
}

double _pt(double mm) => mm * PdfPageFormat.mm;

pw.Widget _box(MmRect rect, pw.Widget child) => pw.Positioned(
  left: _pt(rect.left),
  top: _pt(rect.top),
  child: pw.SizedBox(
    width: _pt(rect.width),
    height: _pt(rect.height),
    child: child,
  ),
);

pw.Widget _text(TextOp op, AnswerSheetFonts fonts) {
  final x = switch (op.align) {
    SheetTextAlign.left => -1.0,
    SheetTextAlign.center => 0.0,
  };
  // `pw.Alignment` của package pdf có trục y hướng lên: 1 là mép trên.
  final y = switch (op.vAlign) {
    SheetTextVAlign.top => 1.0,
    SheetTextVAlign.center => 0.0,
    SheetTextVAlign.bottom => -1.0,
  };
  return _box(
    op.rect,
    pw.Align(
      alignment: pw.Alignment(x, y),
      child: pw.Text(
        op.text,
        textAlign: op.align == SheetTextAlign.left
            ? pw.TextAlign.left
            : pw.TextAlign.center,
        style: pw.TextStyle(
          font: op.weight == SheetTextWeight.bold ? fonts.bold : fonts.regular,
          fontSize: op.size,
          color: PdfColor(op.gray, op.gray, op.gray),
        ),
      ),
    ),
  );
}

/// Vẽ hình (marker, ô, đường kẻ). Gốc của [canvas] ở góc dưới trái trang.
void _paintShapes(PdfGraphics canvas, PdfPoint page, List<SheetOp> ops) {
  double y(double mm) => page.y - _pt(mm);

  void rectPath(MmRect r) =>
      canvas.drawRect(_pt(r.left), y(r.bottom), _pt(r.width), _pt(r.height));

  canvas
    ..setFillColor(PdfColors.black)
    ..setStrokeColor(PdfColors.black);
  for (final op in ops) {
    switch (op) {
      case FillRectsOp(:final rects):
        rects.forEach(rectPath);
        canvas.fillPath();
      case StrokeRectOp(:final rect):
        canvas.setLineWidth(_pt(SheetPdfStyle.strokeWidth));
        rectPath(rect);
        canvas.strokePath();
      case StrokeCircleOp(:final center, :final radius):
        canvas
          ..setLineWidth(_pt(SheetPdfStyle.strokeWidth))
          ..drawEllipse(_pt(center.x), y(center.y), _pt(radius), _pt(radius))
          ..strokePath(close: true);
      case FillCircleOp(:final center, :final radius):
        canvas
          ..drawEllipse(_pt(center.x), y(center.y), _pt(radius), _pt(radius))
          ..fillPath();
      case UnderlineOp(:final rect):
        canvas
          ..setLineWidth(_pt(SheetPdfStyle.underlineWidth))
          ..drawLine(
            _pt(rect.left),
            y(rect.bottom),
            _pt(rect.right),
            y(rect.bottom),
          )
          ..strokePath();
      case TextOp() || QrOp():
        break;
    }
  }
}
