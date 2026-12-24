import 'layout_shared.dart';
import 'sheet_constants.dart';
import 'sheet_layout.dart';

// Bộ dựng SheetLayout v1. Mọi số đo lấy từ SheetV1; tệp này chỉ ghép chúng.
// Test kiểm rằng tệp này không chứa hằng số nào ngoài 0, 1, 2.

const _radius = SheetV1.bubbleDiameter / 2;
const _pitch = SheetV1.bubblePitch;

const _digits = DigitGridMetrics(
  rows: SheetV1.digitRows,
  radius: _radius,
  columnPitch: _pitch,
  rowPitch: _pitch,
  titleTop: SheetV1.digitTitleTop,
  labelHeight: SheetV1.labelHeight,
  writeInTop: SheetV1.digitWriteInTop,
  writeInWidth: SheetV1.writeInBoxWidth,
  writeInHeight: SheetV1.writeInBoxHeight,
  firstRowCenterY: SheetV1.digitFirstRowCenterY,
  rowLabelGap: SheetV1.digitRowLabelGap,
  rowLabelWidth: SheetV1.digitRowLabelWidth,
);

const _answers = AnswerBlockMetrics(
  questionsPerBlock: SheetV1.questionsPerBlock,
  choices: SheetV1.choicesPerQuestion,
  radius: _radius,
  choicePitch: _pitch,
  rowPitch: _pitch,
  labelHeight: SheetV1.labelHeight,
  questionLabelWidth: SheetV1.questionLabelWidth,
  firstChoiceOffset: SheetV1.questionLabelColumn + _pitch / 2,
  headerHeight: SheetV1.blockHeaderHeight,
);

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

  return SheetLayout(
    version: SheetV1.version,
    questionCount: questionCount,
    pageWidth: SheetV1.pageWidth,
    pageHeight: SheetV1.pageHeight,
    printableArea: printable,
    markers: buildMarkers(
      printable: printable,
      size: SheetV1.markerSize,
      // Thứ tự MarkerCorner.values: trên trái, trên phải, dưới phải, dưới trái.
      ids: SheetV1.markerIds,
    ),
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
    studentIdGrid: buildDigitGrid(
      name: 'studentId',
      columns: SheetV1.studentIdColumns,
      firstColumnCenterX: SheetV1.studentIdFirstColumnCenterX,
      metrics: _digits,
    ),
    variantCodeGrid: buildDigitGrid(
      name: 'variantCode',
      columns: SheetV1.variantCodeColumns,
      firstColumnCenterX: SheetV1.variantCodeFirstColumnCenterX,
      metrics: _digits,
    ),
    answerBlocks: [
      for (var i = 0; i < _answers.blockCount(questionCount); i++)
        buildAnswerBlock(
          index: i,
          questionCount: questionCount,
          left:
              SheetV1.blockFirstLeft +
              (i % SheetV1.blocksPerRow) * SheetV1.blockColumnPitch,
          top:
              SheetV1.answerTop +
              (i ~/ SheetV1.blocksPerRow) * SheetV1.blockRowPitch,
          metrics: _answers,
        ),
    ],
  );
}
