import 'package:omr/omr.dart';
import 'package:omr/regression.dart';
import 'package:test/test.dart';

void main() {
  final layout = layoutFor(questionCount: 40);
  final byId = {for (final m in printMeasures(layout)) m.id: m};

  test('khoảng đo lấy từ SheetLayout v1', () {
    expect(byId['M1']!.nominalMm, SheetV1.pageWidth - 2 * SheetV1.printMargin);
    expect(byId['M2']!.nominalMm, SheetV1.pageHeight - 2 * SheetV1.printMargin);
    expect(byId['M3']!.nominalMm, SheetV1.printMargin);
    expect(byId['M5']!.nominalMm, SheetV1.markerSize);
    expect(byId['M6']!.nominalMm, SheetV1.qrSize);
    expect(
      byId['M7']!.nominalMm,
      (SheetV1.choicesPerQuestion - 1) * SheetV1.bubblePitch,
    );
  });

  test('co 5% đặt giữa trang: khoảng co, lề tăng', () {
    expect(
      byId['M1']!.atScale(0.95),
      closeTo(byId['M1']!.nominalMm * .95, 1e-9),
    );
    // Lề trái = lề gốc × 0,95 + nửa phần chiều ngang bị co.
    expect(
      byId['M3']!.atScale(0.95),
      closeTo(SheetV1.printMargin * .95 + SheetV1.pageWidth * .025, 1e-9),
    );
    expect(byId['M3']!.atScale(0.95), greaterThan(SheetV1.printMargin));
    expect(
      byId['M4']!.atScale(0.95),
      closeTo(SheetV1.printMargin * .95 + SheetV1.pageHeight * .025, 1e-9),
    );
  });

  test('tỷ lệ in suy từ khoảng đo; không dùng lề để suy', () {
    final m1 = byId['M1']!;
    expect(printScale(m1, m1.atScale(0.96)), closeTo(0.96, 1e-9));
    expect(() => printScale(byId['M3']!, 12), throwsArgumentError);
  });
}
