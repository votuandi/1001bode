import 'sheet_constants.dart';
import 'sheet_layout.dart';

// Bộ dựng SheetLayout v1. Mọi số đo lấy từ SheetV1; tệp này chỉ ghép chúng.
// Test kiểm rằng tệp này không chứa hằng số nào ngoài 0, 1, 2.

const _radius = SheetV1.bubbleDiameter / 2;
const _pitch = SheetV1.bubblePitch;

SheetLayout buildLayoutV1(int questionCount) {
  if (questionCount < SheetV1.minQuestions) {
    throw SheetLayoutException(
      SheetLayoutErrorKind.tooFewQuestions,
      questionCount,
    );
  }
  if (questionCount > SheetV1.maxQuestions) {
    throw SheetLayoutException(
      SheetLayoutErrorKind.tooManyQuestions,
      questionCount,
    );
  }

  final printable = MmRect.fromLTRB(
    SheetV1.printMargin,
    SheetV1.printMargin,
    SheetV1.pageWidth - SheetV1.printMargin,
    SheetV1.pageHeight - SheetV1.printMargin,
  );

  final qrLeft = SheetV1.contentRight - SheetV1.qrSize;
  final nameField = MmRect.fromLTRB(
    SheetV1.infoLeft,
    SheetV1.nameFieldTop,
    SheetV1.contentRight,
    SheetV1.nameFieldTop + SheetV1.fieldHeight,
  );
  final classTop = nameField.bottom + SheetV1.fieldGap;

  final blockCount =
      (questionCount + SheetV1.questionsPerBlock - 1) ~/
      SheetV1.questionsPerBlock;

  return SheetLayout(
    version: SheetV1.version,
    questionCount: questionCount,
    pageWidth: SheetV1.pageWidth,
    pageHeight: SheetV1.pageHeight,
    printableArea: printable,
    markers: _markers(printable),
    qr: MmRect(
      left: qrLeft,
      top: SheetV1.qrTop,
      width: SheetV1.qrSize,
      height: SheetV1.qrSize,
    ),
    variantCodeLabel: const MmRect(
      left: SheetV1.variantLabelLeft,
      top: SheetV1.variantLabelTop,
      width: SheetV1.variantLabelWidth,
      height: SheetV1.variantLabelHeight,
    ),
    nameField: nameField,
    classField: MmRect.fromLTRB(
      SheetV1.infoLeft,
      classTop,
      SheetV1.contentRight,
      classTop + SheetV1.fieldHeight,
    ),
    instructions: MmRect.fromLTRB(
      SheetV1.infoLeft,
      SheetV1.instructionsTop,
      SheetV1.contentRight,
      SheetV1.instructionsTop + SheetV1.instructionsHeight,
    ),
    studentIdGrid: _digitGrid(
      name: 'studentId',
      columns: SheetV1.studentIdColumns,
      firstColumnCenterX: SheetV1.studentIdFirstColumnCenterX,
    ),
    variantCodeGrid: _digitGrid(
      name: 'variantCode',
      columns: SheetV1.variantCodeColumns,
      firstColumnCenterX: SheetV1.variantCodeFirstColumnCenterX,
    ),
    answerBlocks: [
      for (var i = 0; i < blockCount; i++) _answerBlock(i, questionCount),
    ],
  );
}

List<MarkerSpec> _markers(MmRect printable) {
  const size = SheetV1.markerSize;
  final right = printable.right - size;
  final bottom = printable.bottom - size;
  // SheetV1.markerIds theo thứ tự MarkerCorner.values: trên trái, trên phải,
  // dưới phải, dưới trái.
  return [
    for (final (i, corner) in MarkerCorner.values.indexed)
      MarkerSpec(
        id: SheetV1.markerIds[i],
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

DigitGrid _digitGrid({
  required String name,
  required int columns,
  required double firstColumnCenterX,
}) {
  double columnX(int c) => firstColumnCenterX + c * _pitch;
  double rowY(int d) => SheetV1.digitFirstRowCenterY + d * _pitch;

  final writeInBoxes = [
    for (var c = 0; c < columns; c++)
      MmRect(
        left: columnX(c) - SheetV1.writeInBoxWidth / 2,
        top: SheetV1.digitWriteInTop,
        width: SheetV1.writeInBoxWidth,
        height: SheetV1.writeInBoxHeight,
      ),
  ];
  final labelRight = firstColumnCenterX - _radius - SheetV1.digitRowLabelGap;

  return DigitGrid(
    name: name,
    columns: columns,
    title: MmRect.fromLTRB(
      writeInBoxes.first.left,
      SheetV1.digitTitleTop,
      writeInBoxes.last.right,
      SheetV1.digitTitleTop + SheetV1.labelHeight,
    ),
    writeInBoxes: writeInBoxes,
    rowLabels: [
      for (var d = 0; d < SheetV1.digitRows; d++)
        MmRect(
          left: labelRight - SheetV1.digitRowLabelWidth,
          top: rowY(d) - SheetV1.labelHeight / 2,
          width: SheetV1.digitRowLabelWidth,
          height: SheetV1.labelHeight,
        ),
    ],
    bubbles: [
      for (var c = 0; c < columns; c++)
        for (var d = 0; d < SheetV1.digitRows; d++)
          DigitBubble(
            gridName: name,
            column: c,
            digit: d,
            center: MmPoint(columnX(c), rowY(d)),
            radius: _radius,
          ),
    ],
  );
}

AnswerBlock _answerBlock(int index, int questionCount) {
  final left =
      SheetV1.blockFirstLeft +
      (index % SheetV1.blocksPerRow) * SheetV1.blockColumnPitch;
  final top =
      SheetV1.answerTop +
      (index ~/ SheetV1.blocksPerRow) * SheetV1.blockRowPitch;
  final firstQuestion = index * SheetV1.questionsPerBlock + 1;
  final lastQuestion = firstQuestion + SheetV1.questionsPerBlock - 1;
  final count =
      (lastQuestion > questionCount ? questionCount : lastQuestion) -
      firstQuestion +
      1;

  double choiceX(int j) =>
      left + SheetV1.questionLabelColumn + _pitch / 2 + j * _pitch;
  double rowY(int i) => top + SheetV1.blockHeaderHeight + _radius + i * _pitch;

  return AnswerBlock(
    index: index,
    firstQuestion: firstQuestion,
    questionCount: count,
    choiceLabels: [
      for (var j = 0; j < SheetV1.choicesPerQuestion; j++)
        MmRect(
          left: choiceX(j) - _radius,
          top: top,
          width: SheetV1.bubbleDiameter,
          height: SheetV1.labelHeight,
        ),
    ],
    questionLabels: [
      for (var i = 0; i < count; i++)
        MmRect(
          left: left,
          top: rowY(i) - SheetV1.labelHeight / 2,
          width: SheetV1.questionLabelWidth,
          height: SheetV1.labelHeight,
        ),
    ],
    bubbles: [
      for (var i = 0; i < count; i++)
        for (var j = 0; j < SheetV1.choicesPerQuestion; j++)
          AnswerBubble(
            question: firstQuestion + i,
            choice: j,
            center: MmPoint(choiceX(j), rowY(i)),
            radius: _radius,
          ),
    ],
  );
}
