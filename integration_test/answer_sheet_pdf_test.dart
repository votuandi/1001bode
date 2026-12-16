import 'package:bode1001/core/pdf/answer_sheet_pdf.dart';
import 'package:bode1001/core/sheet_layout/sheet_layout.dart';
import 'package:bode1001/features/pdf/sample_sheet_screen.dart';
import 'package:bode1001/l10n/app_localizations.dart';
import 'package:opencv_dart/opencv.dart' as cv;
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omr/omr.dart' show detectArucoMarkers;
import 'package:printing/printing.dart';

import 'common/app.dart';

/// Độ phân giải raster: 300 dpi, 1 mm ≈ 11,8 px.
const _dpi = 300.0;
const _pxPerMm = _dpi / 25.4;

/// Sai số cho phép của toạ độ trên ảnh raster (AC4 cho phép 1 mm khi in).
const _toleranceMm = 0.3;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('US-04: PDF raster bằng pdfium: marker đúng chỗ, QR đọc lại '
      'đúng chuỗi, chữ A–D không bị tính là đã tô', (tester) async {
    final layout = layoutFor(questionCount: 40);
    final payload = SheetQrPayload(
      shortId: 'ABC123',
      variantCode: '101',
      questionCount: 40,
    );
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
      ),
      fonts: fonts,
    );

    final pages = await Printing.raster(pdf, dpi: _dpi).toList();
    expect(pages, hasLength(1));
    final page = pages.single;
    expect(page.width / _pxPerMm, closeTo(layout.pageWidth, _toleranceMm));
    expect(page.height / _pxPerMm, closeTo(layout.pageHeight, _toleranceMm));
    final png = await page.toPng();

    // Marker: OpenCV nhận đủ 4 ID, góc khớp SheetLayout.
    final detection = detectArucoMarkers(png);
    final byId = {for (final m in detection.markers) m.id: m};
    expect(byId.keys.toSet(), {0, 1, 2, 3});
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
          corners[i].x / _pxPerMm,
          closeTo(expected[i].$1, _toleranceMm),
          reason: 'marker ${spec.id} góc $i x',
        );
        expect(
          corners[i].y / _pxPerMm,
          closeTo(expected[i].$2, _toleranceMm),
          reason: 'marker ${spec.id} góc $i y',
        );
      }
    }

    final gray = cv.imdecode(png, cv.IMREAD_GRAYSCALE);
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
            _pxPerMm,
        greaterThanOrEqualTo(20),
      );
      points.dispose();
      straight.dispose();
      detector.dispose();

      // Ô trả lời chưa tô: phần trong ô (có chữ A–D xám) vẫn sáng.
      for (final bubble in layout.answerBubbles) {
        final r = bubble.radius * 0.6 * _pxPerMm;
        final roi = gray.region(
          cv.Rect(
            (bubble.center.x * _pxPerMm - r).round(),
            (bubble.center.y * _pxPerMm - r).round(),
            (2 * r).round(),
            (2 * r).round(),
          ),
        );
        final mean = cv.mean(roi).val1;
        roi.dispose();
        expect(mean, greaterThan(200), reason: bubble.name);
      }
    } finally {
      gray.dispose();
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
