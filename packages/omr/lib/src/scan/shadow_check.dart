/// Phân biệt vết tô tràn viền với bóng đổ khi vành sát ngoài ô cũng tối
/// (US-61). Thuần Dart, không phụ thuộc OpenCV.
library;

/// Khoảng cách đo quanh ô, theo bán kính ô.
///
/// Trên cả hai loại phiếu, tâm hai ô cạnh nhau cách nhau 2,4–3,1 bán kính nên
/// các điểm này nằm giữa những ô chứ không nằm trong ô khác.
abstract final class ShadowTuning {
  /// Khe giữa ô và ô kế bên (trên, dưới, trái, phải), và toạ độ mỗi trục của
  /// bốn điểm chéo.
  static const double gap = 1.4;

  /// Khoảng lệch sang hai bên để so bề rộng vùng tối tại ô với tại khe.
  static const List<double> waist = [1.25, 1.4];

  /// Bán kính vùng đo tại khe và điểm chéo.
  static const double gapPatch = 0.12;

  /// Tâm vùng nằm quá vết tràn theo từng hướng, trong lòng ô kế bên.
  static const double beyond = 2.5;
  static const double beyondPatch = 0.5;
}

/// `true` khi vùng tối ở ô có độ tối [fill] có thể là bóng đổ chứ không phải
/// vết tô: khi đó ô "cần xem lại".
///
/// [darknessAt] trả về độ tối trong vùng tròn bán kính `patch`, tâm lệch khỏi
/// tâm ô (`dx`, `dy`), mọi số theo bán kính ô. Một điểm là giấy sáng khi ô tối
/// hơn điểm đó ít nhất [minContrast]. Chỉ gọi khi vành sát ngoài ô cũng tối.
///
/// Vết tô, kể cả tràn viền, nằm gọn quanh ô; bóng kéo dài ra ngoài theo ít
/// nhất một hướng:
/// - có điểm chéo không phải giấy sáng: mép bóng, góc bóng, dải xiên,
///   cả vùng tối;
/// - một khe tối và phía bên kia khe cũng tối: dải bóng chạy qua hai ô. Nếu
///   đó là hai vết tô dính nhau thì vùng tối thắt lại ở khe, cả hai phía; dải
///   bóng thẳng không thắt lại.
bool mayBeShadow(
  double fill,
  double minContrast,
  double Function(double dx, double dy, double patch) darknessAt,
) {
  bool isPaper(double dx, double dy, [double patch = ShadowTuning.gapPatch]) =>
      fill - darknessAt(dx, dy, patch) >= minContrast;

  const g = ShadowTuning.gap;
  for (final (sx, sy) in const [(-1, -1), (1, -1), (1, 1), (-1, 1)]) {
    if (!isPaper(sx * g, sy * g)) return true;
  }
  for (final (sx, sy) in const [(0, -1), (1, 0), (0, 1), (-1, 0)]) {
    if (isPaper(sx * g, sy * g)) continue;
    const far = ShadowTuning.beyond;
    if (isPaper(sx * far, sy * far, ShadowTuning.beyondPatch)) continue;
    // (sy, sx) là hướng vuông góc: sang hai bên của đường nối hai ô.
    final narrows = ShadowTuning.waist.any(
      (w) => [w, -w].every(
        (side) =>
            !isPaper(sy * side, sx * side) &&
            isPaper(sx * g + sy * side, sy * g + sx * side),
      ),
    );
    if (!narrows) return true;
  }
  return false;
}
