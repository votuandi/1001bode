import 'sheet_layout.dart';

// Phần dựng layout dùng chung cho mọi phiên bản. Không chứa số đo: mọi kích
// thước do `layout_v1.dart`, `layout_v2.dart` truyền vào từ tệp hằng số của
// phiên bản đó.

/// 4 marker sát góc của [printable]; [ids] theo thứ tự [MarkerCorner.values].
List<MarkerSpec> buildMarkers({
  required MmRect printable,
  required double size,
  required List<int> ids,
}) {
  final right = printable.right - size;
  final bottom = printable.bottom - size;
  return [
    for (final (i, corner) in MarkerCorner.values.indexed)
      MarkerSpec(
        id: ids[i],
        corner: corner,
        rect: MmRect(
          left: switch (corner) {
            MarkerCorner.topLeft || MarkerCorner.bottomLeft => printable.left,
            MarkerCorner.topRight || MarkerCorner.bottomRight => right,
          },
          top: switch (corner) {
            MarkerCorner.topLeft || MarkerCorner.topRight => printable.top,
            MarkerCorner.bottomRight || MarkerCorner.bottomLeft => bottom,
          },
          width: size,
          height: size,
        ),
      ),
  ];
}

/// Số đo của lưới chữ số, chung cho lưới SBD và lưới mã đề của một phiên bản.
class DigitGridMetrics {
  const DigitGridMetrics({
    required this.rows,
    required this.radius,
    required this.columnPitch,
    required this.rowPitch,
    required this.titleTop,
    required this.labelHeight,
    required this.writeInTop,
    required this.writeInWidth,
    required this.writeInHeight,
    required this.firstRowCenterY,
    required this.rowLabelGap,
    required this.rowLabelWidth,
  });

  final int rows;
  final double radius;
  final double columnPitch;
  final double rowPitch;
  final double titleTop;
  final double labelHeight;
  final double writeInTop;
  final double writeInWidth;
  final double writeInHeight;
  final double firstRowCenterY;
  final double rowLabelGap;
  final double rowLabelWidth;
}

DigitGrid buildDigitGrid({
  required String name,
  required int columns,
  required double firstColumnCenterX,
  required DigitGridMetrics metrics,
}) {
  double columnX(int c) => firstColumnCenterX + c * metrics.columnPitch;
  double rowY(int d) => metrics.firstRowCenterY + d * metrics.rowPitch;

  final writeInBoxes = [
    for (var c = 0; c < columns; c++)
      MmRect(
        left: columnX(c) - metrics.writeInWidth / 2,
        top: metrics.writeInTop,
        width: metrics.writeInWidth,
        height: metrics.writeInHeight,
      ),
  ];
  final labelRight = firstColumnCenterX - metrics.radius - metrics.rowLabelGap;

  return DigitGrid(
    name: name,
    columns: columns,
    title: MmRect.fromLTRB(
      writeInBoxes.first.left,
      metrics.titleTop,
      writeInBoxes.last.right,
      metrics.titleTop + metrics.labelHeight,
    ),
    writeInBoxes: writeInBoxes,
    rowLabels: [
      for (var d = 0; d < metrics.rows; d++)
        MmRect(
          left: labelRight - metrics.rowLabelWidth,
          top: rowY(d) - metrics.labelHeight / 2,
          width: metrics.rowLabelWidth,
          height: metrics.labelHeight,
        ),
    ],
    bubbles: [
      for (var c = 0; c < columns; c++)
        for (var d = 0; d < metrics.rows; d++)
          DigitBubble(
            gridName: name,
            column: c,
            digit: d,
            center: MmPoint(columnX(c), rowY(d)),
            radius: metrics.radius,
          ),
    ],
  );
}

/// Số đo của một khối câu A–D.
class AnswerBlockMetrics {
  const AnswerBlockMetrics({
    required this.questionsPerBlock,
    required this.choices,
    required this.radius,
    required this.choicePitch,
    required this.rowPitch,
    required this.labelHeight,
    required this.questionLabelWidth,
    required this.firstChoiceOffset,
    required this.headerHeight,
  });

  final int questionsPerBlock;
  final int choices;
  final double radius;
  final double choicePitch;
  final double rowPitch;
  final double labelHeight;
  final double questionLabelWidth;

  /// Khoảng từ mép trái khối tới tâm cột A.
  final double firstChoiceOffset;

  /// Khoảng từ đỉnh khối tới đỉnh hàng ô tròn đầu tiên.
  final double headerHeight;

  int blockCount(int questionCount) =>
      (questionCount + questionsPerBlock - 1) ~/ questionsPerBlock;
}

/// Khối thứ [index] (0-based) của phần có [questionCount] câu.
AnswerBlock buildAnswerBlock({
  required int index,
  required int questionCount,
  required double left,
  required double top,
  required AnswerBlockMetrics metrics,
}) {
  final firstQuestion = index * metrics.questionsPerBlock + 1;
  final lastQuestion = firstQuestion + metrics.questionsPerBlock - 1;
  final count =
      (lastQuestion > questionCount ? questionCount : lastQuestion) -
      firstQuestion +
      1;
  final radius = metrics.radius;

  double choiceX(int j) =>
      left + metrics.firstChoiceOffset + j * metrics.choicePitch;
  double rowY(int i) =>
      top + metrics.headerHeight + radius + i * metrics.rowPitch;

  return AnswerBlock(
    index: index,
    firstQuestion: firstQuestion,
    questionCount: count,
    choiceLabels: [
      for (var j = 0; j < metrics.choices; j++)
        MmRect(
          left: choiceX(j) - radius,
          top: top,
          width: radius * 2,
          height: metrics.labelHeight,
        ),
    ],
    questionLabels: [
      for (var i = 0; i < count; i++)
        MmRect(
          left: left,
          top: rowY(i) - metrics.labelHeight / 2,
          width: metrics.questionLabelWidth,
          height: metrics.labelHeight,
        ),
    ],
    bubbles: [
      for (var i = 0; i < count; i++)
        for (var j = 0; j < metrics.choices; j++)
          AnswerBubble(
            question: firstQuestion + i,
            choice: j,
            center: MmPoint(choiceX(j), rowY(i)),
            radius: radius,
          ),
    ],
  );
}
