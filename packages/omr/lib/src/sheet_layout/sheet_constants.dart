/// Hằng số bố cục phiếu trả lời phiên bản 1 (đơn vị mm, khổ A4 dọc).
///
/// Đây là tệp hằng số duy nhất của SheetLayout v1. Bộ dựng layout
/// (`layout_v1.dart`), bộ vẽ PDF và bộ chấm không được viết số đo ở nơi khác.
/// Đổi bất kỳ giá trị nào ở đây là đổi bố cục: phải tạo phiên bản mới thay vì
/// sửa v1, để phiếu đã in vẫn chấm được.
abstract final class SheetV1 {
  static const int version = 1;

  // Trang và lề in.
  static const double pageWidth = 210;
  static const double pageHeight = 297;
  static const double printMargin = 10;

  // Giới hạn số câu.
  static const int minQuestions = 1;
  static const int maxQuestions = 60;

  // Ô tròn: đường kính ~5 mm, khoảng cách tâm ~7 mm (cả ngang lẫn dọc).
  static const double bubbleDiameter = 5;
  static const double bubblePitch = 7;

  // Nhãn chữ (chữ số hàng, số câu, chữ A–D): cao bằng ô tròn.
  static const double labelHeight = 5;

  // Marker ArUco: ID 0 trên trái, 1 trên phải, 2 dưới phải, 3 dưới trái;
  // đặt sát lề in.
  static const double markerSize = 10;
  static const List<int> markerIds = [0, 1, 2, 3];

  // Vùng nội dung: giữa hai cột marker, chừa khe với marker.
  static const double contentLeft = 24;
  static const double contentRight = 186;

  // QR góc trên phải, cạnh 22 mm.
  static const double qrSize = 22;
  static const double qrTop = 10;

  // Ô ghi mã đề bằng chữ lớn, bên trái QR.
  static const double variantLabelLeft = 134;
  static const double variantLabelTop = 12;
  static const double variantLabelWidth = 26;
  static const double variantLabelHeight = 18;

  // Ô ghi họ tên, lớp và dòng hướng dẫn (cột phải, dưới QR).
  static const double infoLeft = 104;
  static const double nameFieldTop = 38;
  static const double fieldHeight = 8;
  static const double fieldGap = 3;
  static const double instructionsTop = 62;
  static const double instructionsHeight = 30;

  // Lưới chữ số (SBD và mã đề dự phòng): mỗi cột một chữ số 0–9.
  static const int digitRows = 10;
  static const int studentIdColumns = 6;
  static const int variantCodeColumns = 3;
  static const double digitTitleTop = 12;
  static const double digitWriteInTop = 18;
  static const double writeInBoxHeight = 7;
  static const double writeInBoxWidth = 6;
  static const double digitFirstRowCenterY = 29.5;

  /// Khe giữa nhãn chữ số hàng và mép trái cột ô tròn đầu tiên.
  static const double digitRowLabelGap = 2;
  static const double digitRowLabelWidth = 5;
  static const double studentIdFirstColumnCenterX = 33.5;
  static const double variantCodeFirstColumnCenterX = 81.5;

  // Lưới trả lời: khối 10 câu, 4 lựa chọn A–D, 3 khối mỗi hàng.
  static const int choicesPerQuestion = 4;
  static const int questionsPerBlock = 10;
  static const int blocksPerRow = 3;
  static const double answerTop = 102;
  static const double blockRowPitch = 80;
  static const double blockFirstLeft = 33.5;
  static const double blockColumnPitch = 54;
  static const double questionLabelWidth = 6;

  /// Khoảng từ mép trái khối tới mép trái vùng ô tròn (sau cột số câu).
  static const double questionLabelColumn = 7;

  /// Khoảng từ đỉnh khối (hàng chữ A–D) tới đỉnh hàng ô tròn đầu tiên.
  static const double blockHeaderHeight = 6;
}
