import 'dart:typed_data';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/core/pdf/answer_sheet_pdf.dart';
import 'package:bode1001/core/vision/aruco_isolate_service.dart';
import 'package:bode1001/core/vision/sheet_scan_service.dart';
import 'package:bode1001/features/scan/static_scan_screen.dart';
import 'package:bode1001/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omr/omr.dart';
import 'package:opencv_dart/opencv.dart' as cv;
import 'package:printing/printing.dart';

/// Độ phân giải raster: 200 dpi (~7,9 px/mm), gần ảnh chụp A4 bằng điện thoại.
const _dpi = 200.0;

/// Đáp án tô trên phiếu 20 câu; câu 7 và 15 bỏ trống.
const _answers = {
  1: 0, 2: 1, 3: 2, 4: 3, 5: 0, 6: 1, 8: 3, 9: 0, 10: 1, //
  11: 2, 12: 3, 13: 0, 14: 1, 16: 3, 17: 0, 18: 1, 19: 2, 20: 3,
};

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<Uint8List>? photoFuture;
  Future<Uint8List> photo() => photoFuture ??= _filledSheetPhoto();

  testWidgets('US-05: PDF phiếu US-04 → tô → xoay 180° → chấm trong isolate '
      'đọc đúng mã đề, SBD và 20 câu', (tester) async {
    final result = await scanImageInIsolate(await photo());
    expect(result, isA<ScanSuccess>(), reason: '$result');
    final r = result as ScanSuccess;
    expect(r.payload?.encode(), _payload.encode());
    expect(r.variantCodeSource, VariantCodeSource.qr);
    expect(r.studentId.value, '012345');
    expect(r.questions, hasLength(20));
    for (final q in r.questions) {
      final expected = _answers[q.question];
      expect(
        q.status,
        expected == null ? MarkStatus.blank : MarkStatus.marked,
        reason: 'câu ${q.question}',
      );
      expect(q.choice, expected, reason: 'câu ${q.question}');
    }
    // Thời gian trên máy ảo chỉ để tham khảo; AC5 đo trên máy Android thật.
    debugPrint('US-05 scanImage trên máy ảo: ${r.elapsedMs} ms');
  });

  testWidgets('US-05: menu dev → Chấm ảnh tĩnh → chọn ảnh → hiện kết quả', (
    tester,
  ) async {
    final bytes = await photo();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          imageBytesPickerProvider.overrideWithValue(() async => bytes),
        ],
        child: const BodeApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Menu dev'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chấm ảnh tĩnh'));
    await tester.pumpAndSettle();
    expect(find.byType(StaticScanScreen), findsOneWidget);
    await tester.tap(find.byKey(const Key('staticScanPick')));
    await tester.pump();
    for (
      var i = 0;
      i < 100 && find.byKey(const Key('staticScanResult')).evaluate().isEmpty;
      i++
    ) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const Key('staticScanResult')), findsOneWidget);
    await tester.scrollUntilVisible(find.text('SBD: 012345'), 300);
    expect(find.text('Mã đề: 101 (từ QR)'), findsOneWidget);
    expect(find.text('SBD: 012345'), findsOneWidget);
  });
}

final _payload = SheetQrPayload(
  shortId: 'ABC123',
  variantCode: '101',
  questionCount: 20,
);

/// Dựng PDF phiếu thật, raster bằng pdfium của máy, tô các ô theo [_answers]
/// và SBD 012345, xoay 180° rồi nén JPEG như ảnh chụp.
Future<Uint8List> _filledSheetPhoto() async {
  final layout = layoutFor(questionCount: 20);
  final l10n = lookupAppLocalizations(const Locale('vi'));
  final pdf = await buildAnswerSheetPdf(
    layout: layout,
    payload: _payload,
    texts: AnswerSheetTexts(
      title: l10n.sheetPdfTitle,
      name: l10n.sheetPdfName,
      className: l10n.sheetPdfClass,
      studentId: l10n.sheetPdfStudentId,
      variantCode: l10n.sheetPdfVariantCode,
      instructions: l10n.sheetPdfInstructions,
    ),
    fonts: await AnswerSheetFonts.load(),
  );
  final page = (await Printing.raster(pdf, dpi: _dpi).toList()).single;
  final gray = _onWhitePaper(page);
  final sx = page.width / layout.pageWidth;
  final sy = page.height / layout.pageHeight;
  void fill(Bubble b) {
    cv.circle(
      gray,
      cv.Point((b.center.x * sx).round(), (b.center.y * sy).round()),
      (b.radius * 0.9 * sx).round(),
      cv.Scalar.all(40),
      thickness: -1,
    );
  }

  for (final MapEntry(key: q, value: c) in _answers.entries) {
    fill(layout.bubblesForQuestion(q)[c]);
  }
  for (final (column, digit) in '012345'.split('').map(int.parse).indexed) {
    fill(
      layout.studentIdGrid.bubbles.firstWhere(
        (b) => b.column == column && b.digit == digit,
      ),
    );
  }
  final rotated = cv.rotate(gray, cv.ROTATE_180);
  final (ok, jpeg) = cv.imencode('.jpg', rotated);
  gray.dispose();
  rotated.dispose();
  expect(ok, isTrue);
  return jpeg;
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
