import 'layout_shared.dart';
import 'sheet_constants_v2.dart';
import 'sheet_layout.dart';

// Bộ dựng SheetLayout v2 (phiếu 3 phần). Mọi số đo lấy từ SheetV2; tệp này
// chỉ ghép chúng. Test kiểm rằng tệp này không chứa hằng số nào ngoài 0, 1, 2.

const _radius = SheetV2.bubbleDiameter / 2;

const _digits = DigitGridMetrics(
  rows: SheetV2.digitRows,
  radius: _radius,
  columnPitch: SheetV2.digitColumnPitch,
  rowPitch: SheetV2.rowPitch,
  titleTop: SheetV2.digitTitleTop,
  labelHeight: SheetV2.labelHeight,
  writeInTop: SheetV2.digitWriteInTop,
  writeInWidth: SheetV2.digitWriteInWidth,
  writeInHeight: SheetV2.digitWriteInHeight,
  firstRowCenterY: SheetV2.digitFirstRowCenterY,
  rowLabelGap: SheetV2.digitRowLabelGap,
  rowLabelWidth: SheetV2.digitRowLabelWidth,
);

const _answers = AnswerBlockMetrics(
  questionsPerBlock: SheetV2.questionsPerBlock,
  choices: SheetV2.choicesPerQuestion,
  radius: _radius,
  choicePitch: SheetV2.choicePitch,
  rowPitch: SheetV2.rowPitch,
  labelHeight: SheetV2.labelHeight,
  questionLabelWidth: SheetV2.questionLabelWidth,
  firstChoiceOffset: SheetV2.questionLabelColumn + SheetV2.choicePitch / 2,
  headerHeight: SheetV2.blockHeaderHeight,
);

SheetLayout buildLayoutV2(SheetPartCounts counts) {
  counts.check();

  final printable = MmRect.fromLTRB(
    SheetV2.printMargin,
    SheetV2.printMargin,
    SheetV2.pageWidth - SheetV2.printMargin,
    SheetV2.pageHeight - SheetV2.printMargin,
  );
  final classTop =
      SheetV2.nameFieldTop + SheetV2.fieldHeight + SheetV2.fieldGap;
  MmRect info(double top, double height) => MmRect.fromLTRB(
    SheetV2.infoLeft,
    top,
    SheetV2.contentRight,
    top + height,
  );

  return SheetLayout(
    version: SheetV2.version,
    questionCount: counts.total,
    partCounts: counts,
    pageWidth: SheetV2.pageWidth,
    pageHeight: SheetV2.pageHeight,
    printableArea: printable,
    markers: buildMarkers(
      printable: printable,
      size: SheetV2.markerSize,
      ids: SheetV2.markerIds,
    ),
    qr: const MmRect(
      left: SheetV2.contentRight - SheetV2.qrSize,
      top: SheetV2.qrTop,
      width: SheetV2.qrSize,
      height: SheetV2.qrSize,
    ),
    variantCodeLabel: const MmRect(
      left: SheetV2.variantLabelLeft,
      top: SheetV2.variantLabelTop,
      width: SheetV2.variantLabelWidth,
      height: SheetV2.variantLabelHeight,
    ),
    nameField: info(SheetV2.nameFieldTop, SheetV2.fieldHeight),
    classField: info(classTop, SheetV2.fieldHeight),
    instructions: info(SheetV2.instructionsTop, SheetV2.instructionsHeight),
    studentIdGrid: buildDigitGrid(
      name: 'studentId',
      columns: SheetV2.studentIdColumns,
      firstColumnCenterX: SheetV2.studentIdFirstColumnCenterX,
      metrics: _digits,
    ),
    variantCodeGrid: buildDigitGrid(
      name: 'variantCode',
      columns: SheetV2.variantCodeColumns,
      firstColumnCenterX: SheetV2.variantCodeFirstColumnCenterX,
      metrics: _digits,
    ),
    partTitles: [
      for (final part in SheetPart.values)
        if (counts.of(part) > 0) _partTitle(part),
    ],
    answerBlocks: [
      for (var i = 0; i < _answers.blockCount(counts.multipleChoice); i++)
        buildAnswerBlock(
          index: i,
          questionCount: counts.multipleChoice,
          left: SheetV2.contentLeft + i * SheetV2.blockColumnPitch,
          top: SheetV2.multipleChoiceTop,
          metrics: _answers,
        ),
    ],
    trueFalseBlocks: [
      for (var i = 0; i < counts.trueFalse; i++) _trueFalseBlock(i),
    ],
    shortAnswerBlocks: [
      for (var i = 0; i < counts.shortAnswer; i++) _shortAnswerBlock(i),
    ],
  );
}

PartTitle _partTitle(SheetPart part) => PartTitle(
  part: part,
  rect: MmRect(
    left: SheetV2.contentLeft,
    top: switch (part) {
      SheetPart.multipleChoice => SheetV2.multipleChoiceTitleTop,
      SheetPart.trueFalse => SheetV2.trueFalseTitleTop,
      SheetPart.shortAnswer => SheetV2.shortAnswerTitleTop,
    },
    width: SheetV2.contentRight - SheetV2.contentLeft,
    height: SheetV2.partTitleHeight,
  ),
);

TrueFalseBlock _trueFalseBlock(int index) {
  final left = SheetV2.contentLeft + index * SheetV2.trueFalseGroupPitch;
  double columnX(int c) =>
      left + SheetV2.groupFirstColumnCenter + c * SheetV2.trueFalseColumnPitch;
  double rowY(int s) => SheetV2.trueFalseFirstRowCenterY + s * SheetV2.rowPitch;

  // Cột 0 là Đúng, cột 1 là Sai.
  const columns = [true, false];
  return TrueFalseBlock(
    question: index + 1,
    questionLabel: _questionLabel(
      columnX(0),
      columnX(columns.length - 1),
      SheetV2.trueFalseTop,
    ),
    choiceLabels: [
      for (var c = 0; c < columns.length; c++)
        MmRect(
          left: columnX(c) - SheetV2.trueFalseChoiceLabelWidth / 2,
          top: SheetV2.trueFalseChoiceLabelTop,
          width: SheetV2.trueFalseChoiceLabelWidth,
          height: SheetV2.labelHeight,
        ),
    ],
    statementLabels: [
      for (var s = 0; s < SheetV2.statementsPerQuestion; s++)
        _rowLabel(left, rowY(s)),
    ],
    bubbles: [
      for (var s = 0; s < SheetV2.statementsPerQuestion; s++)
        for (final (c, isTrue) in columns.indexed)
          TrueFalseBubble(
            question: index + 1,
            statement: s,
            isTrue: isTrue,
            center: MmPoint(columnX(c), rowY(s)),
            radius: _radius,
          ),
    ],
  );
}

ShortAnswerBlock _shortAnswerBlock(int index) {
  final left = SheetV2.contentLeft + index * SheetV2.shortAnswerGroupPitch;
  double columnX(int c) =>
      left +
      SheetV2.groupFirstColumnCenter +
      c * SheetV2.shortAnswerColumnPitch;
  double rowY(int row) =>
      SheetV2.shortAnswerFirstRowCenterY + row * SheetV2.rowPitch;
  bool hasSymbol(int column, int symbol) =>
      switch (ShortAnswerBubble.symbols[symbol]) {
        '-' => SheetV2.minusColumns.contains(column),
        ',' => SheetV2.commaColumns.contains(column),
        _ => true,
      };

  return ShortAnswerBlock(
    question: index + 1,
    questionLabel: _questionLabel(
      columnX(0),
      columnX(SheetV2.shortAnswerColumns - 1),
      SheetV2.shortAnswerTop,
    ),
    writeInBoxes: [
      for (var c = 0; c < SheetV2.shortAnswerColumns; c++)
        MmRect(
          left: columnX(c) - SheetV2.shortAnswerWriteInWidth / 2,
          top: SheetV2.shortAnswerWriteInTop,
          width: SheetV2.shortAnswerWriteInWidth,
          height: SheetV2.shortAnswerWriteInHeight,
        ),
    ],
    rowLabels: [
      for (final (row, symbol) in SheetV2.shortAnswerRowSymbols.indexed)
        SymbolLabel(symbol: symbol, rect: _rowLabel(left, rowY(row))),
    ],
    bubbles: [
      for (var c = 0; c < SheetV2.shortAnswerColumns; c++)
        for (final (row, symbol) in SheetV2.shortAnswerRowSymbols.indexed)
          if (hasSymbol(c, symbol))
            ShortAnswerBubble(
              question: index + 1,
              column: c,
              symbol: symbol,
              center: MmPoint(columnX(c), rowY(row)),
              radius: _radius,
            ),
    ],
  );
}

/// Nhãn "Câu n" nằm giữa phía trên các cột ô tròn của câu.
MmRect _questionLabel(double firstX, double lastX, double top) =>
    MmRect.fromLTRB(
      firstX - _radius,
      top,
      lastX + _radius,
      top + SheetV2.labelHeight,
    );

MmRect _rowLabel(double groupLeft, double centerY) => MmRect(
  left: groupLeft,
  top: centerY - SheetV2.labelHeight / 2,
  width: SheetV2.rowLabelWidth,
  height: SheetV2.labelHeight,
);
