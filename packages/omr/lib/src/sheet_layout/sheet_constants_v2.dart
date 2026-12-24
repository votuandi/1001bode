/// Hằng số bố cục phiếu trả lời phiên bản 2 (đơn vị mm, khổ A4 dọc): phiếu
/// 3 phần theo đề của Bộ.
///
/// Đây là tệp hằng số duy nhất của SheetLayout v2; bộ dựng layout
/// (`layout_v2.dart`), bộ vẽ PDF và bộ chấm không được viết số đo ở nơi khác.
/// Đổi bất kỳ giá trị nào ở đây là đổi bố cục: phải tạo phiên bản mới thay vì
/// sửa v2, để phiếu đã in vẫn chấm được.
///
/// Khổ giấy, vị trí marker và vị trí QR trùng v1, nhưng ID marker khác hẳn v1
/// (test kiểm): phiên bản phiếu nhận ra được từ marker, nên phiếu v2 hỏng QR
/// không bao giờ bị đọc theo toạ độ v1.
abstract final class SheetV2 {
  static const int version = 2;

  // Trang và lề in.
  static const double pageWidth = 210;
  static const double pageHeight = 297;
  static const double printMargin = 10;

  // Giới hạn số câu từng phần; cả phiếu phải có ít nhất một câu.
  static const int minQuestions = 1;
  static const int maxMultipleChoice = 40;
  static const int maxTrueFalse = 8;
  static const int maxShortAnswer = 6;

  // Ô tròn và khoảng cách tâm giữa hai hàng, chung cho mọi vùng.
  static const double bubbleDiameter = 4.5;
  static const double rowPitch = 5.8;

  /// Nhãn chữ (chữ số hàng, số câu, chữ A–D): cao bằng ô tròn.
  static const double labelHeight = 4.5;

  // Marker ArUco: ID 4 trên trái, 5 trên phải, 6 dưới phải, 7 dưới trái.
  static const double markerSize = 10;
  static const List<int> markerIds = [4, 5, 6, 7];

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
  static const double infoLeft = 101;
  static const double nameFieldTop = 36;
  static const double fieldHeight = 8;
  static const double fieldGap = 2;
  static const double instructionsTop = 57;
  static const double instructionsHeight = 24;

  // Lưới chữ số (SBD và mã đề dự phòng): mỗi cột một chữ số 0–9.
  static const int digitRows = 10;
  static const int studentIdColumns = 6;
  static const int variantCodeColumns = 3;
  static const double digitColumnPitch = 7;
  static const double digitTitleTop = 12;
  static const double digitWriteInTop = 17.5;
  static const double digitWriteInHeight = 6.5;
  static const double digitWriteInWidth = 6;
  static const double digitFirstRowCenterY = 27.25;
  static const double digitRowLabelGap = 2;
  static const double digitRowLabelWidth = 5;
  static const double studentIdFirstColumnCenterX = 33.5;
  static const double variantCodeFirstColumnCenterX = 81.5;

  /// Chiều cao dòng tiêu đề của mỗi phần.
  static const double partTitleHeight = 5;

  // Phần I: khối 10 câu, 4 lựa chọn A–D, 4 khối trên một hàng.
  static const int choicesPerQuestion = 4;
  static const int questionsPerBlock = 10;
  static const double multipleChoiceTitleTop = 85;
  static const double multipleChoiceTop = 90.5;
  static const double blockColumnPitch = 42.5;
  static const double choicePitch = 7;
  static const double questionLabelWidth = 6;

  /// Khoảng từ mép trái khối tới mép trái vùng ô tròn (sau cột số câu).
  static const double questionLabelColumn = 6.5;

  /// Khoảng từ đỉnh khối (hàng chữ A–D) tới đỉnh hàng ô tròn đầu tiên.
  static const double blockHeaderHeight = 5;

  // Phần II: mỗi câu một nhóm 4 hàng a–d, hai cột Đúng và Sai.
  static const int statementsPerQuestion = 4;
  static const double trueFalseTitleTop = 155.5;
  static const double trueFalseTop = 161;
  static const double trueFalseGroupPitch = 20.7;
  static const double trueFalseColumnPitch = 7;
  static const double trueFalseChoiceLabelTop = 165.5;
  static const double trueFalseChoiceLabelWidth = 6.8;
  static const double trueFalseFirstRowCenterY = 172.75;

  // Phần III: mỗi câu một nhóm 4 cột ký tự.
  static const int shortAnswerColumns = 4;
  static const double shortAnswerTitleTop = 195.5;
  static const double shortAnswerTop = 201;
  static const double shortAnswerGroupPitch = 27.35;
  static const double shortAnswerColumnPitch = 5.5;
  static const double shortAnswerWriteInTop = 206;
  static const double shortAnswerWriteInHeight = 5.5;
  static const double shortAnswerWriteInWidth = 5;
  static const double shortAnswerFirstRowCenterY = 214.25;

  /// Ký tự của từng hàng từ trên xuống, là chỉ số trong
  /// `ShortAnswerBubble.symbols`: dấu trừ, dấu phẩy, rồi 0–9.
  static const List<int> shortAnswerRowSymbols = [
    10,
    11,
    0,
    1,
    2,
    3,
    4,
    5,
    6,
    7,
    8,
    9,
  ];

  /// Cột (0 = trái nhất) có ô dấu trừ, dấu phẩy.
  static const List<int> minusColumns = [0];
  static const List<int> commaColumns = [1, 2];

  // Phần II và III: cột nhãn hàng (a–d, ký tự) bên trái mỗi nhóm, và khoảng
  // từ mép trái nhóm tới tâm cột ô tròn đầu tiên. Nhãn sát nhóm của nó hơn
  // nhóm bên cạnh để không đọc nhầm hàng.
  static const double rowLabelWidth = 3.4;
  static const double groupFirstColumnCenter = 6.05;
}
