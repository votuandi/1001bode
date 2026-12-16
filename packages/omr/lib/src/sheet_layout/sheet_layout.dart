import 'layout_v1.dart';
import 'sheet_constants.dart';

/// Điểm trên trang, đơn vị mm, gốc ở góc trên trái, trục y hướng xuống.
class MmPoint {
  const MmPoint(this.x, this.y);

  final double x;
  final double y;

  Map<String, Object> toJson() => {'x': x, 'y': y};

  @override
  bool operator ==(Object other) =>
      other is MmPoint && other.x == x && other.y == y;

  @override
  int get hashCode => Object.hash(x, y);

  @override
  String toString() => '($x, $y)';
}

/// Hình chữ nhật trên trang, đơn vị mm.
class MmRect {
  const MmRect({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
  });

  factory MmRect.fromLTRB(
    double left,
    double top,
    double right,
    double bottom,
  ) => MmRect(left: left, top: top, width: right - left, height: bottom - top);

  factory MmRect.centered(MmPoint center, double width, double height) =>
      MmRect(
        left: center.x - width / 2,
        top: center.y - height / 2,
        width: width,
        height: height,
      );

  final double left;
  final double top;
  final double width;
  final double height;

  double get right => left + width;
  double get bottom => top + height;
  MmPoint get center => MmPoint(left + width / 2, top + height / 2);

  /// Hai hình giao nhau khi phần chung có diện tích dương; chạm cạnh thì không.
  bool intersects(MmRect other) =>
      left < other.right &&
      other.left < right &&
      top < other.bottom &&
      other.top < bottom;

  /// [other] nằm trọn trong hình này (cho phép trùng cạnh).
  bool containsRect(MmRect other) =>
      other.left >= left &&
      other.top >= top &&
      other.right <= right &&
      other.bottom <= bottom;

  Map<String, Object> toJson() => {
    'left': left,
    'top': top,
    'width': width,
    'height': height,
  };

  @override
  bool operator ==(Object other) =>
      other is MmRect &&
      other.left == left &&
      other.top == top &&
      other.width == width &&
      other.height == height;

  @override
  int get hashCode => Object.hash(left, top, width, height);

  @override
  String toString() => 'MmRect($left, $top, ${width}x$height)';
}

/// Góc của marker ArUco trên phiếu.
enum MarkerCorner { topLeft, topRight, bottomRight, bottomLeft }

class MarkerSpec {
  const MarkerSpec({
    required this.id,
    required this.corner,
    required this.rect,
  });

  final int id;
  final MarkerCorner corner;
  final MmRect rect;

  Map<String, Object> toJson() => {
    'id': id,
    'corner': corner.name,
    'rect': rect.toJson(),
  };
}

/// Một ô tròn để tô.
sealed class Bubble {
  const Bubble({required this.center, required this.radius});

  final MmPoint center;
  final double radius;

  MmRect get bounds => MmRect.centered(center, radius * 2, radius * 2);

  /// Tên duy nhất trên phiếu, dùng trong test và thông báo lỗi.
  String get name;

  Map<String, Object> toJson();
}

/// Ô tròn của câu [question] (1-based), lựa chọn [choice] (0 = A … 3 = D).
final class AnswerBubble extends Bubble {
  const AnswerBubble({
    required this.question,
    required this.choice,
    required super.center,
    required super.radius,
  });

  final int question;
  final int choice;

  static const choiceLetters = ['A', 'B', 'C', 'D'];

  String get choiceLetter => choiceLetters[choice];

  @override
  String get name => 'answer.q$question.$choiceLetter';

  @override
  Map<String, Object> toJson() => {
    'question': question,
    'choice': choice,
    'center': center.toJson(),
    'radius': radius,
  };
}

/// Ô tròn chữ số [digit] (0–9) ở cột [column] (0 = chữ số đầu) của một lưới
/// SBD hoặc mã đề.
final class DigitBubble extends Bubble {
  const DigitBubble({
    required this.gridName,
    required this.column,
    required this.digit,
    required super.center,
    required super.radius,
  });

  final String gridName;
  final int column;
  final int digit;

  @override
  String get name => '$gridName.c$column.d$digit';

  @override
  Map<String, Object> toJson() => {
    'column': column,
    'digit': digit,
    'center': center.toJson(),
    'radius': radius,
  };
}

/// Lưới chữ số: mỗi cột một chữ số, 10 hàng 0–9, có ô ghi tay phía trên.
class DigitGrid {
  const DigitGrid({
    required this.name,
    required this.columns,
    required this.title,
    required this.writeInBoxes,
    required this.rowLabels,
    required this.bubbles,
  });

  final String name;
  final int columns;

  /// Vùng tiêu đề ("Số báo danh", "Mã đề").
  final MmRect title;

  /// Ô ghi tay mỗi cột, từ trái sang phải.
  final List<MmRect> writeInBoxes;

  /// Nhãn chữ số 0–9 bên trái lưới, theo thứ tự chữ số.
  final List<MmRect> rowLabels;

  /// Ô tròn, sắp theo cột rồi theo chữ số.
  final List<DigitBubble> bubbles;

  MmRect get bounds => _union([
    title,
    ...writeInBoxes,
    ...rowLabels,
    ...bubbles.map((b) => b.bounds),
  ]);

  Map<String, Object> toJson() => {
    'columns': columns,
    'title': title.toJson(),
    'writeInBoxes': [for (final r in writeInBoxes) r.toJson()],
    'rowLabels': [for (final r in rowLabels) r.toJson()],
    'bubbles': [for (final b in bubbles) b.toJson()],
  };
}

/// Khối tối đa 10 câu liên tiếp.
class AnswerBlock {
  const AnswerBlock({
    required this.index,
    required this.firstQuestion,
    required this.questionCount,
    required this.choiceLabels,
    required this.questionLabels,
    required this.bubbles,
  });

  final int index;
  final int firstQuestion;
  final int questionCount;

  /// Nhãn A–D phía trên mỗi cột lựa chọn.
  final List<MmRect> choiceLabels;

  /// Nhãn số câu bên trái mỗi hàng.
  final List<MmRect> questionLabels;

  /// Ô tròn, sắp theo câu rồi theo lựa chọn.
  final List<AnswerBubble> bubbles;

  MmRect get bounds => _union([
    ...choiceLabels,
    ...questionLabels,
    ...bubbles.map((b) => b.bounds),
  ]);

  Map<String, Object> toJson() => {
    'index': index,
    'firstQuestion': firstQuestion,
    'questionCount': questionCount,
    'choiceLabels': [for (final r in choiceLabels) r.toJson()],
    'questionLabels': [for (final r in questionLabels) r.toJson()],
    'bubbles': [for (final b in bubbles) b.toJson()],
  };
}

/// Một thành phần lá trên phiếu, dùng để kiểm giao nhau và lề in.
class LayoutComponent {
  const LayoutComponent(this.name, this.rect);

  final String name;
  final MmRect rect;
}

enum SheetLayoutErrorKind {
  tooFewQuestions,
  tooManyQuestions,
  unsupportedVersion,
}

/// Lỗi khi yêu cầu layout ngoài phạm vi hỗ trợ.
class SheetLayoutException implements Exception {
  const SheetLayoutException(this.kind, this.value);

  final SheetLayoutErrorKind kind;

  /// Giá trị đầu vào bị từ chối (số câu hoặc phiên bản).
  final int value;

  @override
  String toString() => switch (kind) {
    SheetLayoutErrorKind.tooFewQuestions =>
      'SheetLayoutException: cần ít nhất ${SheetV1.minQuestions} câu, nhận $value',
    SheetLayoutErrorKind.tooManyQuestions =>
      'SheetLayoutException: tối đa ${SheetV1.maxQuestions} câu mỗi phiếu, nhận $value',
    SheetLayoutErrorKind.unsupportedVersion =>
      'SheetLayoutException: không hỗ trợ phiên bản layout $value',
  };
}

/// Đặc tả toạ độ phiếu trả lời (mm, A4 dọc). Nguồn toạ độ duy nhất cho bộ vẽ
/// PDF và bộ chấm.
class SheetLayout {
  const SheetLayout({
    required this.version,
    required this.questionCount,
    required this.pageWidth,
    required this.pageHeight,
    required this.printableArea,
    required this.markers,
    required this.qr,
    required this.variantCodeLabel,
    required this.nameField,
    required this.classField,
    required this.instructions,
    required this.studentIdGrid,
    required this.variantCodeGrid,
    required this.answerBlocks,
  });

  static const supportedVersions = {1};

  final int version;
  final int questionCount;
  final double pageWidth;
  final double pageHeight;

  /// Vùng trong lề in; mọi thành phần nằm trong vùng này.
  final MmRect printableArea;

  /// Marker ArUco theo thứ tự ID 0–3.
  final List<MarkerSpec> markers;
  final MmRect qr;

  /// Ô in mã đề bằng chữ lớn cạnh QR.
  final MmRect variantCodeLabel;
  final MmRect nameField;
  final MmRect classField;
  final MmRect instructions;
  final DigitGrid studentIdGrid;
  final DigitGrid variantCodeGrid;
  final List<AnswerBlock> answerBlocks;

  List<AnswerBubble> get answerBubbles => [
    for (final block in answerBlocks) ...block.bubbles,
  ];

  /// Ô tròn của câu [question] (1-based), theo thứ tự A–D.
  List<AnswerBubble> bubblesForQuestion(int question) {
    if (question < 1 || question > questionCount) {
      throw RangeError.range(question, 1, questionCount, 'question');
    }
    final block = answerBlocks.firstWhere(
      (b) =>
          question >= b.firstQuestion &&
          question < b.firstQuestion + b.questionCount,
    );
    return block.bubbles.where((b) => b.question == question).toList();
  }

  List<Bubble> get allBubbles => [
    ...answerBubbles,
    ...studentIdGrid.bubbles,
    ...variantCodeGrid.bubbles,
  ];

  /// Mọi thành phần lá có tên, để kiểm giao nhau và lề in.
  List<LayoutComponent> get components => [
    for (final m in markers) LayoutComponent('marker.${m.id}', m.rect),
    LayoutComponent('qr', qr),
    LayoutComponent('variantCodeLabel', variantCodeLabel),
    LayoutComponent('nameField', nameField),
    LayoutComponent('classField', classField),
    LayoutComponent('instructions', instructions),
    for (final grid in [studentIdGrid, variantCodeGrid]) ...[
      LayoutComponent('${grid.name}.title', grid.title),
      for (final (i, r) in grid.writeInBoxes.indexed)
        LayoutComponent('${grid.name}.writeIn$i', r),
      for (final (d, r) in grid.rowLabels.indexed)
        LayoutComponent('${grid.name}.rowLabel$d', r),
      for (final b in grid.bubbles) LayoutComponent(b.name, b.bounds),
    ],
    for (final block in answerBlocks) ...[
      for (final (j, r) in block.choiceLabels.indexed)
        LayoutComponent(
          'block${block.index}.choice${AnswerBubble.choiceLetters[j]}',
          r,
        ),
      for (final (i, r) in block.questionLabels.indexed)
        LayoutComponent('answer.q${block.firstQuestion + i}.label', r),
      for (final b in block.bubbles) LayoutComponent(b.name, b.bounds),
    ],
  ];

  /// Biểu diễn tất định, dùng để so sánh và lưu ảnh chụp kiểm thử.
  Map<String, Object> toJson() => {
    'version': version,
    'questionCount': questionCount,
    'pageWidth': pageWidth,
    'pageHeight': pageHeight,
    'printableArea': printableArea.toJson(),
    'markers': [for (final m in markers) m.toJson()],
    'qr': qr.toJson(),
    'variantCodeLabel': variantCodeLabel.toJson(),
    'nameField': nameField.toJson(),
    'classField': classField.toJson(),
    'instructions': instructions.toJson(),
    'studentIdGrid': studentIdGrid.toJson(),
    'variantCodeGrid': variantCodeGrid.toJson(),
    'answerBlocks': [for (final b in answerBlocks) b.toJson()],
  };
}

/// Trả về layout phiếu cho [questionCount] câu (1–60) theo [version].
///
/// Ném [SheetLayoutException] khi số câu ngoài 1–60 hoặc phiên bản không hỗ
/// trợ. Cùng input luôn ra cùng output.
SheetLayout layoutFor({required int questionCount, int version = 1}) {
  return switch (version) {
    1 => buildLayoutV1(questionCount),
    _ => throw SheetLayoutException(
      SheetLayoutErrorKind.unsupportedVersion,
      version,
    ),
  };
}

MmRect _union(List<MmRect> rects) {
  var left = rects.first.left;
  var top = rects.first.top;
  var right = rects.first.right;
  var bottom = rects.first.bottom;
  for (final r in rects.skip(1)) {
    if (r.left < left) left = r.left;
    if (r.top < top) top = r.top;
    if (r.right > right) right = r.right;
    if (r.bottom > bottom) bottom = r.bottom;
  }
  return MmRect.fromLTRB(left, top, right, bottom);
}
