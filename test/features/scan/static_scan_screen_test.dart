import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/theme.dart';
import 'package:bode1001/core/vision/aruco_isolate_service.dart';
import 'package:bode1001/core/vision/sheet_scan_service.dart';
import 'package:bode1001/features/scan/bubble_overlay_painter.dart';
import 'package:bode1001/features/scan/static_scan_screen.dart';
import 'package:bode1001/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omr/omr.dart';

import '../../support/test_database.dart';

final Uint8List _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=',
);

Widget _app({required SheetScannerFn scanner}) {
  return ProviderScope(
    overrides: [
      imageBytesPickerProvider.overrideWithValue(() async => _png),
      sheetScannerProvider.overrideWithValue(scanner),
    ],
    child: MaterialApp(
      theme: buildBodeTheme(),
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const StaticScanScreen(),
    ),
  );
}

ScanSuccess _success({
  DigitFieldStatus idStatus = DigitFieldStatus.complete,
  VariantCodeSource source = VariantCodeSource.qr,
}) {
  final layout = layoutFor(questionCount: 4);
  const threshold = FillThreshold(
    threshold: 0.45,
    lowMean: 0.08,
    highMean: 0.82,
    hasMarks: true,
    blankLevel: 0.06,
    blankSpread: 0.01,
  );
  QuestionReading q(int n, MarkStatus s, int? c, List<double> fills) =>
      QuestionReading(question: n, status: s, choice: c, fills: fills);
  return ScanSuccess(
    payload: source == VariantCodeSource.qr
        ? SheetQrPayload(
            shortId: 'ABC123',
            variantCode: '101',
            questionCount: 4,
          )
        : null,
    variantCode: '101',
    variantCodeSource: source,
    layout: layout,
    questions: [
      q(1, MarkStatus.marked, 1, [0.06, 0.81, 0.07, 0.05]),
      q(2, MarkStatus.blank, null, [0.06, 0.07, 0.05, 0.06]),
      q(3, MarkStatus.multiple, null, [0.8, 0.06, 0.83, 0.05]),
      q(4, MarkStatus.needsReview, null, [0.8, 0.06, 0.45, 0.05]),
    ],
    studentId: DigitFieldReading(
      status: idStatus,
      value: idStatus == DigitFieldStatus.complete ? '012345' : null,
      columns: const [],
    ),
    variantCodeGrid: const DigitFieldReading(
      status: DigitFieldStatus.empty,
      value: null,
      columns: [],
    ),
    bubbles: [
      for (final b in layout.answerBubbles)
        BubbleReading(
          bubble: b,
          fill: 0.8,
          fillClass: b.question == 1 && b.choice == 1
              ? FillClass.filled
              : FillClass.empty,
        ),
    ],
    threshold: threshold,
    pxPerMm: 8,
    warpedWidth: 1680,
    warpedHeight: 2376,
    warpedImage: _png,
    elapsedMs: 640,
  );
}

/// Phiếu 3 phần đọc qua đúng hàm phân loại của bộ chấm.
ScanSuccess _threePartSuccess() {
  final base = _success();
  final layout = layoutForParts(
    const SheetPartCounts(multipleChoice: 1, trueFalse: 1, shortAnswer: 2),
  );
  final t = base.threshold;
  List<List<(int, double)>> columns(List<String> marks) => [
    for (final m in marks)
      [
        for (final (i, s) in ShortAnswerBubble.symbols.split('').indexed)
          (i, m.contains(s) ? 0.8 : 0.06),
      ],
  ];
  return ScanSuccess(
    payload: null,
    variantCode: '101',
    variantCodeSource: VariantCodeSource.qr,
    layout: layout,
    questions: [base.questions.first],
    trueFalse: [
      TrueFalseReading(
        question: 1,
        statements: [
          readStatement(0, [0.8, 0.06], t),
          readStatement(1, [0.06, 0.8], t),
          readStatement(2, [0.8, 0.8], t),
          readStatement(3, [0.8, t.threshold], t),
        ],
      ),
    ],
    shortAnswers: [
      readShortAnswer(1, columns(['-', '1', ',', '5']), t),
      readShortAnswer(2, columns(['1', '23', '', '']), t),
    ],
    studentId: base.studentId,
    variantCodeGrid: base.variantCodeGrid,
    bubbles: const [],
    threshold: t,
    pxPerMm: 8,
    warpedWidth: 1680,
    warpedHeight: 2376,
    warpedImage: null,
    elapsedMs: 1,
  );
}

ScanFailure _failure(ScanErrorCode code, [List<int> missing = const []]) =>
    ScanFailure(
      error: code,
      detail: 'test',
      elapsedMs: 10,
      missingMarkerIds: missing,
    );

/// Màn hình cao để ảnh phiếu và phần kết quả cùng được dựng.
void _tallView(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 3200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _pick(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('staticScanPick')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('menu dev mở màn hình "Chấm ảnh tĩnh"', (tester) async {
    await tester.pumpWidget(
      ProviderScope(overrides: testDatabaseOverrides(), child: const BodeApp()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Menu dev'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Chấm ảnh tĩnh'));
    await tester.pumpAndSettle();
    expect(find.byType(StaticScanScreen), findsOneWidget);
    expect(find.text('Chọn ảnh phiếu'), findsOneWidget);
  });

  testWidgets('đang chấm hiện tiến trình, xong hiện ảnh đã nắn, mã đề, SBD, '
      'từng câu, độ tô và thời gian xử lý', (tester) async {
    _tallView(tester);
    final completer = Completer<ScanResult>();
    await tester.pumpWidget(_app(scanner: (_) => completer.future));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Chọn ảnh chụp phiếu trả lời đã tô để xem kết quả đọc từng câu.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('staticScanPick')));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Đang chấm ảnh…'), findsOneWidget);

    completer.complete(_success());
    await tester.pumpAndSettle();

    expect(find.byType(Image), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) => w is CustomPaint && w.painter is BubbleOverlayPainter,
      ),
      findsOneWidget,
    );
    expect(find.text('Mã đề: 101 (từ QR)'), findsOneWidget);
    expect(find.text('SBD: 012345'), findsOneWidget);
    expect(
      find.text('Thời gian xử lý: 640 ms · Ngưỡng tô: 0.45'),
      findsOneWidget,
    );
    expect(find.text('Có mục cần xem lại'), findsOneWidget);

    Finder tile(int n, String label) => find.descendant(
      of: find.byKey(Key('staticScanQuestion$n')),
      matching: find.text(label),
    );
    await tester.scrollUntilVisible(
      find.byKey(const Key('staticScanQuestion4')),
      200,
    );
    expect(tile(1, 'B'), findsOneWidget);
    expect(tile(1, 'A 0.06 · B 0.81 · C 0.07 · D 0.05'), findsOneWidget);
    expect(tile(2, 'Trống'), findsOneWidget);
    expect(tile(3, 'Tô nhiều'), findsOneWidget);
    expect(tile(4, 'Cần xem lại'), findsOneWidget);
  });

  testWidgets('mã đề từ lưới dự phòng và SBD cần xem lại hiện rõ', (
    tester,
  ) async {
    _tallView(tester);
    await tester.pumpWidget(
      _app(
        scanner: (_) async => _success(
          idStatus: DigitFieldStatus.needsReview,
          source: VariantCodeSource.grid,
        ),
      ),
    );
    await _pick(tester);
    expect(
      find.text('Mã đề: 101 (từ lưới tô tay, QR không đọc được)'),
      findsOneWidget,
    );
    expect(find.text('SBD: cần xem lại'), findsOneWidget);
  });

  testWidgets('thiếu marker: báo góc thiếu và mã MARKER_NOT_FOUND, không có '
      'kết quả câu', (tester) async {
    await tester.pumpWidget(
      _app(scanner: (_) async => _failure(ScanErrorCode.markerNotFound, [2])),
    );
    await _pick(tester);
    expect(
      find.text(
        'Không thấy đủ 4 ô vuông đen ở góc phiếu (thiếu góc dưới phải). '
        'Chụp lại để cả 4 góc nằm trong ảnh.',
      ),
      findsOneWidget,
    );
    expect(find.text('Mã lỗi: MARKER_NOT_FOUND'), findsOneWidget);
    expect(find.byKey(const Key('staticScanResult')), findsNothing);
  });

  testWidgets('US-61: phiếu 3 phần thiếu marker báo đúng góc', (tester) async {
    final markers = layoutForParts(
      const SheetPartCounts(multipleChoice: 12, trueFalse: 4, shortAnswer: 6),
    ).markers;
    final id = markers
        .firstWhere((m) => m.corner == MarkerCorner.bottomLeft)
        .id;
    await tester.pumpWidget(
      _app(scanner: (_) async => _failure(ScanErrorCode.markerNotFound, [id])),
    );
    await _pick(tester);
    expect(find.textContaining('(thiếu góc dưới trái)'), findsOneWidget);
  });

  testWidgets('US-61: phiếu 3 phần hiện từng ý phần II và đáp số phần III', (
    tester,
  ) async {
    _tallView(tester);
    await tester.pumpWidget(_app(scanner: (_) async => _threePartSuccess()));
    await _pick(tester);
    Finder tile(String key, String label) =>
        find.descendant(of: find.byKey(Key(key)), matching: find.text(label));
    expect(tile('staticScanStatement1a', 'Đúng'), findsOneWidget);
    expect(tile('staticScanStatement1a', 'Phần II, câu 1 · a'), findsOneWidget);
    expect(tile('staticScanStatement1b', 'Sai'), findsOneWidget);
    expect(tile('staticScanStatement1c', 'Tô nhiều'), findsOneWidget);
    expect(tile('staticScanStatement1d', 'Cần xem lại'), findsOneWidget);
    expect(tile('staticScanShortAnswer1', '-1,5'), findsOneWidget);
    expect(tile('staticScanShortAnswer1', 'Phần III, câu 1'), findsOneWidget);
    expect(tile('staticScanShortAnswer2', 'Cần xem lại'), findsOneWidget);
    expect(tile('staticScanShortAnswer2', '1 * _ _'), findsOneWidget);
  });

  for (final (code, message) in [
    (
      ScanErrorCode.qrInvalid,
      'Không đọc được mã QR của phiếu, hoặc QR không thuộc ứng dụng. '
          'Phiếu không được chấm.',
    ),
    (ScanErrorCode.layoutUnknown, 'Phiếu dùng mẫu không được hỗ trợ.'),
    (
      ScanErrorCode.imageTooBlurry,
      'Ảnh bị mờ. Giữ chắc máy, lấy nét rồi chụp lại.',
    ),
    (ScanErrorCode.imageUnreadable, 'Không mở được tệp ảnh.'),
  ]) {
    testWidgets('lỗi ${code.code} hiện thông báo và mã lỗi', (tester) async {
      await tester.pumpWidget(_app(scanner: (_) async => _failure(code)));
      await _pick(tester);
      expect(find.text(message), findsOneWidget);
      expect(find.text('Mã lỗi: ${code.code}'), findsOneWidget);
    });
  }

  testWidgets('bộ chấm ném lỗi: hiện thông báo, không treo', (tester) async {
    await tester.pumpWidget(_app(scanner: (_) async => throw StateError('x')));
    await _pick(tester);
    expect(
      find.text('Không chấm được ảnh này. Hãy thử ảnh khác.'),
      findsOneWidget,
    );
    expect(
      tester
          .widget<ButtonStyleButton>(find.byKey(const Key('staticScanPick')))
          .onPressed,
      isNotNull,
    );
  });
}
