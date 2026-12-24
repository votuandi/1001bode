/// Kiểu nét và chữ của phiếu trả lời khi in.
///
/// Tệp này không chứa toạ độ: vị trí và kích thước mọi thành phần lấy từ
/// `SheetLayout`. Ở đây chỉ có độ dày nét, mức xám và cỡ chữ, không ảnh hưởng
/// bộ chấm.
abstract final class SheetPdfStyle {
  /// Độ dày viền ô tròn, ô ghi tay, khung (mm).
  static const double strokeWidth = 0.25;

  /// Độ dày đường kẻ dòng họ tên, lớp (mm).
  static const double underlineWidth = 0.2;

  /// Mức xám (0 đen, 1 trắng) của chữ A–D trong ô tròn: đủ nhạt để bộ chấm
  /// không tính là đã tô.
  static const double bubbleLetterGray = 0.72;

  /// Mức xám của chữ phụ (nhãn chữ số hàng, tiêu đề ô mã đề).
  static const double secondaryGray = 0.35;

  // Cỡ chữ (pt).
  static const double bubbleLetterSize = 7;
  static const double labelSize = 8.5;

  /// Chữ "Đúng", "Sai" trên hai cột phần II.
  static const double trueFalseLabelSize = 7;

  /// Nhãn dấu trừ, dấu phẩy của phần III: to hơn chữ số để khỏi bị bỏ sót.
  static const double signLabelSize = 11;
  static const double fieldSize = 10;
  static const double titleSize = 11;
  static const double instructionSize = 8.5;
  static const double variantCaptionSize = 8;
  static const double variantCodeSize = 26;
}
