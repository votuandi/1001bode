import 'layout_v1.dart';
import 'layout_v2.dart';
import 'sheet_constants.dart';
import 'sheet_constants_v2.dart';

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

/// Ba phần của phiếu v2, theo thứ tự in.
enum SheetPart {
  /// Phần I: một đáp án A–D.
  multipleChoice(SheetV2.maxMultipleChoice, 'I'),

  /// Phần II: mỗi câu bốn ý a–d, mỗi ý Đúng hoặc Sai.
  trueFalse(SheetV2.maxTrueFalse, 'II'),

  /// Phần III: tô đáp số ngắn.
  shortAnswer(SheetV2.maxShortAnswer, 'III');

  const SheetPart(this.maxQuestions, this.numeral);

  /// Số câu tối đa trên một phiếu.
  final int maxQuestions;

  /// Số La Mã của phần.
  final String numeral;
}

/// Số câu từng phần của phiếu v2; phần 0 câu không có trên phiếu.
class SheetPartCounts {
  const SheetPartCounts({
    this.multipleChoice = 0,
    this.trueFalse = 0,
    this.shortAnswer = 0,
  });

  final int multipleChoice;
  final int trueFalse;
  final int shortAnswer;

  int get total => multipleChoice + trueFalse + shortAnswer;

  int of(SheetPart part) => switch (part) {
    SheetPart.multipleChoice => multipleChoice,
    SheetPart.trueFalse => trueFalse,
    SheetPart.shortAnswer => shortAnswer,
  };

  /// Ném [SheetLayoutException] khi một phần âm hoặc vượt giới hạn, hoặc cả
  /// phiếu không có câu nào.
  void check() {
    for (final part in SheetPart.values) {
      final count = of(part);
      if (count < 0) {
        throw SheetLayoutException(
          SheetLayoutErrorKind.tooFewQuestions,
          count,
          part: part,
        );
      }
      if (count > part.maxQuestions) {
        throw SheetLayoutException(
          SheetLayoutErrorKind.tooManyQuestions,
          count,
          part: part,
        );
      }
    }
    if (total < SheetV2.minQuestions) {
      throw SheetLayoutException(SheetLayoutErrorKind.tooFewQuestions, total);
    }
  }

  Map<String, Object> toJson() => {
    for (final part in SheetPart.values) part.name: of(part),
  };

  @override
  bool operator ==(Object other) =>
      other is SheetPartCounts &&
      other.multipleChoice == multipleChoice &&
      other.trueFalse == trueFalse &&
      other.shortAnswer == shortAnswer;

  @override
  int get hashCode => Object.hash(multipleChoice, trueFalse, shortAnswer);

  @override
  String toString() => '$multipleChoice/$trueFalse/$shortAnswer';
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

/// Ô tròn Đúng hoặc Sai của ý [statement] (0 = a … 3 = d) trong câu
/// [question] (1-based) phần II.
final class TrueFalseBubble extends Bubble {
  const TrueFalseBubble({
    required this.question,
    required this.statement,
    required this.isTrue,
    required super.center,
    required super.radius,
  });

  final int question;
  final int statement;

  /// `true` là ô Đúng, `false` là ô Sai.
  final bool isTrue;

  static const statementLetters = ['a', 'b', 'c', 'd'];

  @override
  String get name =>
      'trueFalse.q$question.${statementLetters[statement]}.$isTrue';

  @override
  Map<String, Object> toJson() => {
    'question': question,
    'statement': statement,
    'isTrue': isTrue,
    'center': center.toJson(),
    'radius': radius,
  };
}

/// Ô tròn ký tự [symbol] ở cột [column] (0 = trái nhất) của câu [question]
/// (1-based) phần III.
final class ShortAnswerBubble extends Bubble {
  const ShortAnswerBubble({
    required this.question,
    required this.column,
    required this.symbol,
    required super.center,
    required super.radius,
  });

  final int question;
  final int column;

  /// Chỉ số trong [symbols]: 0–9 là chữ số, 10 là dấu trừ, 11 là dấu phẩy.
  final int symbol;

  static const symbols = '0123456789-,';

  @override
  String get name => 'shortAnswer.q$question.c$column.s$symbol';

  @override
  Map<String, Object> toJson() => {
    'question': question,
    'column': column,
    'symbol': symbol,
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

/// Dòng tiêu đề của một phần trên phiếu v2.
class PartTitle {
  const PartTitle({required this.part, required this.rect});

  final SheetPart part;
  final MmRect rect;

  Map<String, Object> toJson() => {'part': part.name, 'rect': rect.toJson()};
}

/// Một câu phần II: 4 hàng a–d, hai cột Đúng và Sai.
class TrueFalseBlock {
  const TrueFalseBlock({
    required this.question,
    required this.questionLabel,
    required this.choiceLabels,
    required this.statementLabels,
    required this.bubbles,
  });

  /// Số câu trong phần II, từ 1.
  final int question;
  final MmRect questionLabel;

  /// Nhãn phía trên cột Đúng, cột Sai.
  final List<MmRect> choiceLabels;

  /// Nhãn a–d bên trái mỗi hàng.
  final List<MmRect> statementLabels;

  /// Ô tròn, sắp theo ý rồi Đúng trước Sai.
  final List<TrueFalseBubble> bubbles;

  Map<String, Object> toJson() => {
    'question': question,
    'questionLabel': questionLabel.toJson(),
    'choiceLabels': [for (final r in choiceLabels) r.toJson()],
    'statementLabels': [for (final r in statementLabels) r.toJson()],
    'bubbles': [for (final b in bubbles) b.toJson()],
  };
}

/// Nhãn ký tự của một hàng phần III.
class SymbolLabel {
  const SymbolLabel({required this.symbol, required this.rect});

  /// Chỉ số trong [ShortAnswerBubble.symbols].
  final int symbol;
  final MmRect rect;

  Map<String, Object> toJson() => {'symbol': symbol, 'rect': rect.toJson()};
}

/// Một câu phần III: 4 cột ký tự, có ô ghi tay phía trên mỗi cột.
class ShortAnswerBlock {
  const ShortAnswerBlock({
    required this.question,
    required this.questionLabel,
    required this.writeInBoxes,
    required this.rowLabels,
    required this.bubbles,
  });

  /// Số câu trong phần III, từ 1.
  final int question;
  final MmRect questionLabel;

  /// Ô ghi tay mỗi cột, từ trái sang phải.
  final List<MmRect> writeInBoxes;

  /// Nhãn ký tự bên trái mỗi hàng, từ trên xuống.
  final List<SymbolLabel> rowLabels;

  /// Ô tròn, sắp theo cột rồi theo hàng từ trên xuống.
  final List<ShortAnswerBubble> bubbles;

  Map<String, Object> toJson() => {
    'question': question,
    'questionLabel': questionLabel.toJson(),
    'writeInBoxes': [for (final r in writeInBoxes) r.toJson()],
    'rowLabels': [for (final l in rowLabels) l.toJson()],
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
  const SheetLayoutException(this.kind, this.value, {this.part});

  final SheetLayoutErrorKind kind;

  /// Giá trị đầu vào bị từ chối (số câu hoặc phiên bản).
  final int value;

  /// Phần có số câu sai trên phiếu v2; null khi lỗi thuộc về cả phiếu.
  final SheetPart? part;

  @override
  String toString() {
    final where = part == null ? 'mỗi phiếu' : 'ở phần ${part!.numeral}';
    return switch (kind) {
      SheetLayoutErrorKind.tooFewQuestions =>
        'SheetLayoutException: cần ít nhất '
            '${part == null ? SheetV1.minQuestions : 0} câu $where, '
            'nhận $value',
      SheetLayoutErrorKind.tooManyQuestions =>
        'SheetLayoutException: tối đa '
            '${part?.maxQuestions ?? SheetV1.maxQuestions} câu $where, '
            'nhận $value',
      SheetLayoutErrorKind.unsupportedVersion =>
        'SheetLayoutException: không hỗ trợ phiên bản layout $value',
    };
  }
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
    this.partCounts,
    this.partTitles = const [],
    this.trueFalseBlocks = const [],
    this.shortAnswerBlocks = const [],
  });

  static const supportedVersions = {SheetV1.version, SheetV2.version};

  final int version;

  /// Tổng số câu trên phiếu.
  final int questionCount;

  /// Số câu từng phần; null ở phiếu v1 (chỉ có câu A–D).
  final SheetPartCounts? partCounts;
  final double pageWidth;
  final double pageHeight;

  /// Vùng trong lề in; mọi thành phần nằm trong vùng này.
  final MmRect printableArea;

  /// Marker ArUco theo thứ tự [MarkerCorner.values]; mỗi phiên bản phiếu có
  /// bộ ID riêng.
  final List<MarkerSpec> markers;
  final MmRect qr;

  /// Ô in mã đề bằng chữ lớn cạnh QR.
  final MmRect variantCodeLabel;
  final MmRect nameField;
  final MmRect classField;
  final MmRect instructions;
  final DigitGrid studentIdGrid;
  final DigitGrid variantCodeGrid;

  /// Câu A–D: cả phiếu v1, phần I của phiếu v2.
  final List<AnswerBlock> answerBlocks;

  /// Tiêu đề các phần có câu (v2).
  final List<PartTitle> partTitles;

  /// Phần II (v2).
  final List<TrueFalseBlock> trueFalseBlocks;

  /// Phần III (v2).
  final List<ShortAnswerBlock> shortAnswerBlocks;

  /// Số câu từng phần ở mọi phiên bản: phiếu v1 chỉ có phần I.
  SheetPartCounts get counts =>
      partCounts ?? SheetPartCounts(multipleChoice: questionCount);

  /// Số câu A–D trên phiếu.
  int get multipleChoiceCount => counts.multipleChoice;

  List<AnswerBubble> get answerBubbles => [
    for (final block in answerBlocks) ...block.bubbles,
  ];

  /// Ô tròn của câu A–D số [question] (1-based), theo thứ tự A–D.
  List<AnswerBubble> bubblesForQuestion(int question) {
    if (question < 1 || question > multipleChoiceCount) {
      throw RangeError.range(question, 1, multipleChoiceCount, 'question');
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
    for (final block in trueFalseBlocks) ...block.bubbles,
    for (final block in shortAnswerBlocks) ...block.bubbles,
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
    for (final title in partTitles)
      LayoutComponent('${title.part.name}.title', title.rect),
    for (final block in trueFalseBlocks) ...[
      LayoutComponent(
        'trueFalse.q${block.question}.label',
        block.questionLabel,
      ),
      for (final (i, r) in block.choiceLabels.indexed)
        LayoutComponent('trueFalse.q${block.question}.choice${i == 0}', r),
      for (final (i, r) in block.statementLabels.indexed)
        LayoutComponent(
          'trueFalse.q${block.question}.'
          '${TrueFalseBubble.statementLetters[i]}.label',
          r,
        ),
      for (final b in block.bubbles) LayoutComponent(b.name, b.bounds),
    ],
    for (final block in shortAnswerBlocks) ...[
      LayoutComponent(
        'shortAnswer.q${block.question}.label',
        block.questionLabel,
      ),
      for (final (c, r) in block.writeInBoxes.indexed)
        LayoutComponent('shortAnswer.q${block.question}.writeIn$c', r),
      for (final l in block.rowLabels)
        LayoutComponent(
          'shortAnswer.q${block.question}.rowLabel${l.symbol}',
          l.rect,
        ),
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
    if (partCounts case final counts?) ...{
      'partCounts': counts.toJson(),
      'partTitles': [for (final t in partTitles) t.toJson()],
      'trueFalseBlocks': [for (final b in trueFalseBlocks) b.toJson()],
      'shortAnswerBlocks': [for (final b in shortAnswerBlocks) b.toJson()],
    },
  };
}

/// Trả về layout phiếu "4 đáp án" cho [questionCount] câu (1–60) theo
/// [version]. Phiếu 3 phần (v2) cần số câu từng phần: dùng [layoutForParts].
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

/// Trả về layout phiếu 3 phần (v2) cho số câu từng phần [counts].
///
/// Ném [SheetLayoutException] khi một phần vượt giới hạn 40/8/6 hoặc phiếu
/// không có câu nào. Mỗi ô có vị trí cố định, không phụ thuộc số câu: bộ chấm
/// đọc được lưới mã đề và từng ô cả khi chưa biết số câu.
SheetLayout layoutForParts(SheetPartCounts counts) => buildLayoutV2(counts);

/// Bố cục đủ câu nhất của mỗi phiên bản phiếu, theo thứ tự phiên bản. Vị trí
/// marker và ô không phụ thuộc số câu, nên bộ chấm dùng nó khi chưa biết số
/// câu.
final List<SheetLayout> fullLayouts = List.unmodifiable([
  layoutFor(questionCount: SheetV1.maxQuestions),
  layoutForParts(
    const SheetPartCounts(
      multipleChoice: SheetV2.maxMultipleChoice,
      trueFalse: SheetV2.maxTrueFalse,
      shortAnswer: SheetV2.maxShortAnswer,
    ),
  ),
]);

/// Góc phiếu của marker [id] ở mọi phiên bản; null khi không phải marker của
/// phiếu.
MarkerCorner? markerCornerOf(int id) {
  for (final layout in fullLayouts) {
    for (final m in layout.markers) {
      if (m.id == id) return m.corner;
    }
  }
  return null;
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
