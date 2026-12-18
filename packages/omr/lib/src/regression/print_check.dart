import '../sheet_layout/sheet_layout.dart';

/// Một khoảng đo bằng thước trên phiếu in (US-22). Giá trị danh định lấy từ
/// [SheetLayout]; không có số đo nào viết riêng ở đây.
class PrintMeasure {
  const PrintMeasure(
    this.id,
    this.description,
    this.nominalMm, {
    this.pageSpanMm = 0,
  });

  /// Mã ngắn dùng trong bảng `docs/print-test.md` (M1, M2…).
  final String id;
  final String description;
  final double nominalMm;

  /// Với khoảng tính từ mép giấy: chiều của trang theo hướng đo. Chế độ
  /// "Vừa trang" co rồi đặt giữa trang, nên lề tăng thêm nửa phần bị co.
  final double pageSpanMm;

  /// Độ dài mong đợi khi in co/phóng theo [scale] (0,95 là co 5%), trang
  /// được đặt giữa tờ giấy.
  double atScale(double scale) =>
      nominalMm * scale + pageSpanMm * (1 - scale) / 2;
}

/// Các khoảng nên đo trên phiếu in của [layout]: dùng mép ngoài marker vì
/// thước đặt vào mép dễ hơn đặt vào tâm.
List<PrintMeasure> printMeasures(SheetLayout layout) {
  MmRect marker(MarkerCorner c) =>
      layout.markers.firstWhere((m) => m.corner == c).rect;
  final tl = marker(MarkerCorner.topLeft);
  final tr = marker(MarkerCorner.topRight);
  final bl = marker(MarkerCorner.bottomLeft);
  final first = layout.bubblesForQuestion(1);
  return [
    PrintMeasure(
      'M1',
      'Ngang: mép trái marker trên trái → mép phải marker trên phải',
      tr.right - tl.left,
    ),
    PrintMeasure(
      'M2',
      'Dọc: mép trên marker trên trái → mép dưới marker dưới trái',
      bl.bottom - tl.top,
    ),
    PrintMeasure(
      'M3',
      'Lề trái: mép giấy → mép trái marker trên trái',
      tl.left,
      pageSpanMm: layout.pageWidth,
    ),
    PrintMeasure(
      'M4',
      'Lề trên: mép giấy → mép trên marker trên trái',
      tl.top,
      pageSpanMm: layout.pageHeight,
    ),
    PrintMeasure('M5', 'Cạnh marker trên trái', tl.width),
    PrintMeasure('M6', 'Cạnh QR', layout.qr.width),
    PrintMeasure(
      'M7',
      'Câu 1: tâm ô A → tâm ô D',
      first.last.center.x - first.first.center.x,
    ),
  ];
}

/// Tỷ lệ in suy ra từ khoảng đo [measuredMm] của [measure] (chỉ dùng cho
/// khoảng không tính từ mép giấy).
double printScale(PrintMeasure measure, double measuredMm) {
  if (measure.pageSpanMm != 0) {
    throw ArgumentError.value(measure.id, 'measure', 'đo từ mép giấy');
  }
  return measuredMm / measure.nominalMm;
}
