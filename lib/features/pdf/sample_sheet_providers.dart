import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:printing/printing.dart';

import '../../core/pdf/answer_sheet_pdf.dart';

/// Mở bảng chia sẻ hệ thống cho một tệp PDF.
typedef PdfSharerFn = Future<void> Function(Uint8List bytes, String fileName);

/// Vẽ xem trước trang PDF.
typedef PdfPreviewBuilderFn = Widget Function(Uint8List bytes);

/// Font nhúng vào phiếu, nạp một lần từ assets.
final answerSheetFontsProvider = FutureProvider<AnswerSheetFonts>(
  (ref) => AnswerSheetFonts.load(),
);

/// Chia sẻ qua `printing` (Android: Intent ACTION_SEND; iOS: share sheet).
final pdfSharerProvider = Provider<PdfSharerFn>(
  (ref) => (bytes, fileName) async {
    await Printing.sharePdf(bytes: bytes, filename: fileName);
  },
);

/// Xem trước bằng `PdfPreview` (raster bằng pdfium native); test thay thế.
final pdfPreviewBuilderProvider = Provider<PdfPreviewBuilderFn>(
  (ref) =>
      (bytes) => PdfPreview(
        build: (_) => bytes,
        useActions: false,
        canChangePageFormat: false,
        canChangeOrientation: false,
        canDebug: false,
        allowPrinting: false,
        allowSharing: false,
      ),
);
