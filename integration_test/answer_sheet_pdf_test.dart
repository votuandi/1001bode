import 'dart:typed_data';

import 'package:bode1001/core/pdf/answer_sheet_pdf.dart';
import 'package:bode1001/features/pdf/sample_sheet_screen.dart';
import 'package:bode1001/l10n/app_localizations.dart';
import 'package:opencv_dart/opencv.dart' as cv;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omr/omr.dart';
import 'package:printing/printing.dart';

import 'common/app.dart';

/// Độ phân giải raster: 300 dpi, 1 mm ≈ 11,8 px.
const _dpi = 300.0;

/// Sai số cho phép của toạ độ trên ảnh raster (AC4 cho phép 1 mm khi in).
const _toleranceMm = 0.3;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('US-04: PDF raster bằng pdfium: marker đúng chỗ, QR đọc lại '
      'đúng chuỗi, chữ A–D không bị tính là đã tô', (tester) async {
    await _checkRaster(
      layoutFor(questionCount: 40),
      SheetQrPayload(shortId: 'ABC123', variantCode: '101', questionCount: 40),
    );
  });

  testWidgets('US-55: phiếu 3 phần 12/4/6 và 40/8/6 raster bằng pdfium: '
      'marker, QR v2 và ô trống đúng chỗ', (tester) async {
    for (final counts in const [
      SheetPartCounts(multipleChoice: 12, trueFalse: 4, shortAnswer: 6),
      SheetPartCounts(multipleChoice: 40, trueFalse: 8, shortAnswer: 6),
    ]) {
      await _checkRaster(
        layoutForParts(counts),
        SheetQrPayload.threeParts(
          shortId: 'ABC123',
          variantCode: '101',
          partCounts: counts,
        ),
      );
    }
  });

  testWidgets('US-04: menu dev → In phiếu mẫu → Tạo PDF hiện xem trước', (
    tester,
  ) async {
    await pumpBodeApp(tester);
    await tester.tap(find.byTooltip('Menu dev'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('In phiếu mẫu'));
    await tester.pumpAndSettle();
    expect(find.byType(SampleSheetScreen), findsOneWidget);

    await tester.tap(find.byKey(const Key('sampleSheetGenerate')));
    await tester.pumpAndSettle(const Duration(milliseconds: 100));
    for (var i = 0; i < 50 && find.byType(PdfPreview).evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(PdfPreview), findsOneWidget);
    final share = tester.widget<ButtonStyleButton>(
      find.byKey(const Key('sampleSheetShare')),
    );
    expect(share.onPressed, isNotNull);
  });
}

/// Dựng PDF của [layout], raster bằng pdfium rồi đo lại trên ảnh.
Future<void> _checkRaster(SheetLayout layout, SheetQrPayload payload) async {
  final l10n = lookupAppLocalizations(const Locale('vi'));
  final fonts = await AnswerSheetFonts.load();
  final pdf = await buildAnswerSheetPdf(
    layout: layout,
    payload: payload,
    texts: AnswerSheetTexts(
      title: l10n.sheetPdfTitle,
      name: l10n.sheetPdfName,
      className: l10n.sheetPdfClass,
      studentId: l10n.sheetPdfStudentId,
      variantCode: l10n.sheetPdfVariantCode,
      instructions: l10n.sheetPdfInstructions,
      parts: SheetPartTexts(
        multipleChoice: l10n.sheetPdfPartOne,
        trueFalse: l10n.sheetPdfPartTwo,
        shortAnswer: l10n.sheetPdfPartThree,
        question: l10n.sheetPdfQuestion,
        trueLabel: l10n.sheetPdfTrue,
        falseLabel: l10n.sheetPdfFalse,
      ),
    ),
    fonts: fonts,
  );

  final pages = await Printing.raster(pdf, dpi: _dpi).toList();
  expect(pages, hasLength(1));
  final page = pages.single;
  // PdfRenderer của Android làm tròn khổ trang xuống số pt nguyên (841,89 →
  // 841), nên ảnh thấp hơn ~0,3 mm. Khổ PDF đã kiểm bằng MediaBox trên máy
  // dev; ở đây đo vị trí theo tỉ lệ thật của ảnh từng trục.
  final pxPerMm = _dpi / 25.4;
  expect(page.width / pxPerMm, closeTo(layout.pageWidth, 0.5));
  expect(page.height / pxPerMm, closeTo(layout.pageHeight, 0.5));
  final sx = page.width / layout.pageWidth;
  final sy = page.height / layout.pageHeight;
  // Ảnh raster có nền trong suốt; đặt lên giấy trắng như khi in.
  final gray = _onWhitePaper(page);
  final (encoded, png) = cv.imencode('.png', gray);
  expect(encoded, isTrue);

  // Marker: OpenCV nhận đủ 4 ID của phiên bản phiếu, góc khớp SheetLayout.
  final detection = detectArucoMarkers(png);
  if (layout.version == SheetV2.version) {
    // US-61: phiếu trống đọc ra mọi phần đều trống.
    final scan = scanImage(png);
    expect(scan, isA<ScanSuccess>(), reason: '$scan');
    final read = scan as ScanSuccess;
    expect(read.layout.counts, layout.counts);
    expect([
      for (final q in read.questions) q.status,
      for (final q in read.trueFalse)
        for (final s in q.statements) s.status,
    ], everyElement(MarkStatus.blank));
    expect(read.shortAnswers, hasLength(layout.counts.shortAnswer));
    expect([
      for (final q in read.shortAnswers) q.status,
    ], everyElement(ShortAnswerStatus.blank));
  }
  final byId = {for (final m in detection.markers) m.id: m};
  expect(byId.keys.toSet(), {for (final m in layout.markers) m.id});
  for (final spec in layout.markers) {
    final corners = byId[spec.id]!.corners;
    final expected = [
      (spec.rect.left, spec.rect.top),
      (spec.rect.right, spec.rect.top),
      (spec.rect.right, spec.rect.bottom),
      (spec.rect.left, spec.rect.bottom),
    ];
    for (var i = 0; i < 4; i++) {
      expect(
        corners[i].x / sx,
        closeTo(expected[i].$1, _toleranceMm),
        reason: 'marker ${spec.id} góc $i x',
      );
      expect(
        corners[i].y / sy,
        closeTo(expected[i].$2, _toleranceMm),
        reason: 'marker ${spec.id} góc $i y',
      );
    }
  }

  try {
    // QR: OpenCV đọc lại đúng chuỗi, checksum hợp lệ.
    final detector = cv.QRCodeDetector.empty();
    final (text, points, straight) = detector.detectAndDecode(gray);
    expect(text, payload.encode());
    expect(SheetQrPayload.decode(text), payload);
    // Cạnh QR đo trên ảnh ≥ 20 mm.
    final xs = [for (final p in points) p.x];
    expect(
      (xs.reduce((a, b) => a > b ? a : b) -
              xs.reduce((a, b) => a < b ? a : b)) /
          sx,
      greaterThanOrEqualTo(20),
    );
    points.dispose();
    straight.dispose();
    detector.dispose();

    // Ô chưa tô: phần trong ô (có chữ A–D xám ở câu A–D) vẫn sáng.
    for (final bubble in layout.allBubbles) {
      final r = bubble.radius * 0.6;
      final roi = gray.region(
        cv.Rect(
          ((bubble.center.x - r) * sx).round(),
          ((bubble.center.y - r) * sy).round(),
          (2 * r * sx).round(),
          (2 * r * sy).round(),
        ),
      );
      final mean = cv.mean(roi).val1;
      roi.dispose();
      expect(mean, greaterThan(200), reason: bubble.name);
    }
  } finally {
    gray.dispose();
  }
}

/// Đổi ảnh RGBA nền trong suốt sang ảnh xám trên nền trắng.
cv.Mat _onWhitePaper(PdfRaster page) {
  final rgba = page.pixels;
  final out = Uint8List(page.width * page.height);
  for (var i = 0, j = 0; i < out.length; i++, j += 4) {
    final luma =
        (rgba[j] * 299 + rgba[j + 1] * 587 + rgba[j + 2] * 114) ~/ 1000;
    final alpha = rgba[j + 3];
    out[i] = (luma * alpha + 255 * (255 - alpha)) ~/ 255;
  }
  return cv.Mat.fromList(page.height, page.width, cv.MatType.CV_8UC1, out);
}
