import '../sheet_layout/sheet_layout.dart';
import 'sheet_pdf_style.dart';

/// Chữ in trên phiếu, lấy từ l10n.
class AnswerSheetTexts {
  const AnswerSheetTexts({
    required this.title,
    required this.name,
    required this.className,
    required this.studentId,
    required this.variantCode,
    required this.instructions,
    this.reminder,
    this.parts,
  });

  final String title;
  final String name;
  final String className;
  final String studentId;
  final String variantCode;

  /// Hướng dẫn tô, mỗi dòng một ý.
  final String instructions;
  final String? reminder;

  /// Chữ riêng của phiếu 3 phần; bắt buộc với layout v2.
  final SheetPartTexts? parts;
}

/// Chữ in riêng trên phiếu 3 phần (v2).
class SheetPartTexts {
  const SheetPartTexts({
    required this.multipleChoice,
    required this.trueFalse,
    required this.shortAnswer,
    required this.question,
    required this.trueLabel,
    required this.falseLabel,
  });

  /// Tiêu đề kèm cách tô của từng phần, một dòng.
  final String multipleChoice;
  final String trueFalse;
  final String shortAnswer;

  /// Chữ đứng trước số câu ở phần II và III ("Câu").
  final String question;
  final String trueLabel;
  final String falseLabel;

  String title(SheetPart part) => switch (part) {
    SheetPart.multipleChoice => multipleChoice,
    SheetPart.trueFalse => trueFalse,
    SheetPart.shortAnswer => shortAnswer,
  };
}

/// Ô tô sẵn của phiếu mẫu (US-33): như học sinh đã tô bằng bút chì.
class SheetFill {
  const SheetFill({required this.choices, this.studentId});

  /// Lựa chọn (0 = A … 3 = D) của câu A–D số 1, 2…; null là bỏ trống.
  final List<int?> choices;

  /// Số báo danh, đúng số cột của lưới SBD; null là không tô.
  final String? studentId;
}

enum SheetTextAlign { left, center }

enum SheetTextWeight { regular, bold }

enum SheetTextVAlign { top, center, bottom }

/// Một thao tác vẽ trên phiếu, toạ độ mm từ góc trên trái.
sealed class SheetOp {
  const SheetOp();
}

/// Tô đen các ô vuông (marker ArUco) trong một lần tô.
final class FillRectsOp extends SheetOp {
  const FillRectsOp(this.name, this.rects);
  final String name;
  final List<MmRect> rects;
}

final class StrokeRectOp extends SheetOp {
  const StrokeRectOp(this.name, this.rect);
  final String name;
  final MmRect rect;
}

final class StrokeCircleOp extends SheetOp {
  const StrokeCircleOp(this.name, this.center, this.radius);
  final String name;
  final MmPoint center;
  final double radius;
}

/// Ô tròn đã tô kín (phiếu mẫu).
final class FillCircleOp extends SheetOp {
  const FillCircleOp(this.name, this.center, this.radius);
  final String name;
  final MmPoint center;
  final double radius;
}

/// Đường kẻ ngang để viết tay (dọc theo cạnh dưới của [rect]).
final class UnderlineOp extends SheetOp {
  const UnderlineOp(this.name, this.rect);
  final String name;
  final MmRect rect;
}

final class TextOp extends SheetOp {
  const TextOp(
    this.name,
    this.rect,
    this.text, {
    required this.size,
    this.weight = SheetTextWeight.regular,
    this.align = SheetTextAlign.center,
    this.vAlign = SheetTextVAlign.center,
    this.gray = 0,
  });

  final String name;
  final MmRect rect;
  final String text;

  /// Cỡ chữ (pt).
  final double size;
  final SheetTextWeight weight;
  final SheetTextAlign align;
  final SheetTextVAlign vAlign;

  /// Mức xám, 0 là đen.
  final double gray;
}

/// QR chiếm trọn [rect] (không thêm lề trong).
final class QrOp extends SheetOp {
  const QrOp(this.rect, this.data);
  final MmRect rect;
  final String data;
}

/// Danh sách thao tác vẽ phiếu cho [layout] và [payload].
///
/// Mọi toạ độ lấy từ [layout]; tệp này không chứa số đo (test kiểm chỉ có
/// 0, 1, 2). Ném [ArgumentError] khi QR không khớp layout.
///
/// [fill] tô sẵn các ô của phiếu mẫu (US-33): câu trả lời, SBD và mã đề của
/// [payload]; ô đã tô không in chữ A–D bên trong.
List<SheetOp> answerSheetOps({
  required SheetLayout layout,
  required SheetQrPayload payload,
  required AnswerSheetTexts texts,
  SheetFill? fill,
}) {
  if (payload.version != layout.version) {
    throw ArgumentError.value(payload.version, 'payload.version');
  }
  if (payload.questionCount != layout.questionCount) {
    throw ArgumentError.value(payload.questionCount, 'payload.questionCount');
  }
  if (payload.partCounts != layout.partCounts) {
    throw ArgumentError.value(payload.partCounts, 'payload.partCounts');
  }
  final partTexts = texts.parts;
  if (layout.partCounts != null && partTexts == null) {
    throw ArgumentError('Missing three-part sheet texts');
  }

  if (payload.isShared && texts.reminder == null) {
    throw ArgumentError('Missing shared sheet reminder');
  }
  if (fill != null) {
    if (fill.choices.length > layout.multipleChoiceCount) {
      throw ArgumentError.value(fill.choices.length, 'fill.choices');
    }
    final id = fill.studentId;
    if (id != null &&
        (id.length != layout.studentIdGrid.columns ||
            !RegExp(r'^\d+$').hasMatch(id))) {
      throw ArgumentError.value(id, 'fill.studentId');
    }
  }
  final filledDigits = <String, String>{
    layout.studentIdGrid.name: ?fill?.studentId,
    if (fill != null) layout.variantCodeGrid.name: payload.variantCode,
  };
  bool isFilled(Bubble bubble) => switch (bubble) {
    AnswerBubble(:final question, :final choice) =>
      fill != null &&
          question <= fill.choices.length &&
          fill.choices[question - 1] == choice,
    DigitBubble(:final gridName, :final column, :final digit) =>
      filledDigits[gridName]?[column] == '$digit',
    TrueFalseBubble() || ShortAnswerBubble() => false,
  };

  final ops = <SheetOp>[];

  for (final marker in layout.markers) {
    ops.add(FillRectsOp('marker.${marker.id}', _markerCells(marker)));
  }

  ops.add(QrOp(layout.qr, payload.encode()));

  final label = layout.variantCodeLabel;
  ops
    ..add(StrokeRectOp('variantCodeLabel', label))
    ..add(
      TextOp(
        'variantCodeLabel.caption',
        label,
        payload.isShared ? texts.reminder! : texts.variantCode,
        size: SheetPdfStyle.variantCaptionSize,
        vAlign: SheetTextVAlign.top,
        gray: SheetPdfStyle.secondaryGray,
      ),
    );
  if (!payload.isShared) {
    ops.add(
      TextOp(
        'variantCodeLabel.code',
        label,
        payload.variantCode,
        size: SheetPdfStyle.variantCodeSize,
        vAlign: SheetTextVAlign.bottom,
        weight: SheetTextWeight.bold,
      ),
    );
  }

  for (final (name, rect, text) in [
    ('nameField', layout.nameField, texts.name),
    ('classField', layout.classField, texts.className),
  ]) {
    ops
      ..add(UnderlineOp(name, rect))
      ..add(
        TextOp(
          '$name.label',
          rect,
          text,
          size: SheetPdfStyle.fieldSize,
          align: SheetTextAlign.left,
        ),
      );
  }

  final instructions = layout.instructions;
  ops
    ..add(
      TextOp(
        'instructions.title',
        instructions,
        texts.title,
        size: SheetPdfStyle.titleSize,
        weight: SheetTextWeight.bold,
        align: SheetTextAlign.left,
        vAlign: SheetTextVAlign.top,
      ),
    )
    ..add(
      TextOp(
        'instructions.body',
        instructions,
        texts.instructions,
        size: SheetPdfStyle.instructionSize,
        align: SheetTextAlign.left,
        vAlign: SheetTextVAlign.bottom,
      ),
    );

  for (final (grid, title) in [
    (layout.studentIdGrid, texts.studentId),
    (layout.variantCodeGrid, texts.variantCode),
  ]) {
    ops.add(
      TextOp(
        '${grid.name}.title',
        grid.title,
        title,
        size: SheetPdfStyle.labelSize,
        weight: SheetTextWeight.bold,
      ),
    );
    for (final (i, box) in grid.writeInBoxes.indexed) {
      ops.add(StrokeRectOp('${grid.name}.writeIn$i', box));
    }
    for (final (digit, rect) in grid.rowLabels.indexed) {
      ops.add(
        TextOp(
          '${grid.name}.rowLabel$digit',
          rect,
          '$digit',
          size: SheetPdfStyle.labelSize,
          gray: SheetPdfStyle.secondaryGray,
        ),
      );
    }
    for (final bubble in grid.bubbles) {
      ops.add(StrokeCircleOp(bubble.name, bubble.center, bubble.radius));
      if (isFilled(bubble)) {
        ops.add(
          FillCircleOp('${bubble.name}.fill', bubble.center, bubble.radius),
        );
      }
    }
  }

  for (final block in layout.answerBlocks) {
    for (final (choice, rect) in block.choiceLabels.indexed) {
      final letter = AnswerBubble.choiceLetters[choice];
      ops.add(
        TextOp(
          'block${block.index}.choice$letter',
          rect,
          letter,
          size: SheetPdfStyle.labelSize,
          weight: SheetTextWeight.bold,
        ),
      );
    }
    for (final (i, rect) in block.questionLabels.indexed) {
      final question = block.firstQuestion + i;
      ops.add(
        TextOp(
          'answer.q$question.label',
          rect,
          '$question',
          size: SheetPdfStyle.labelSize,
          weight: SheetTextWeight.bold,
        ),
      );
    }
    for (final bubble in block.bubbles) {
      ops.add(StrokeCircleOp(bubble.name, bubble.center, bubble.radius));
      if (isFilled(bubble)) {
        ops.add(
          FillCircleOp('${bubble.name}.fill', bubble.center, bubble.radius),
        );
        continue;
      }
      ops.add(
        TextOp(
          '${bubble.name}.letter',
          bubble.bounds,
          bubble.choiceLetter,
          size: SheetPdfStyle.bubbleLetterSize,
          gray: SheetPdfStyle.bubbleLetterGray,
        ),
      );
    }
  }

  if (partTexts != null) _addPartOps(ops, layout, partTexts);

  return ops;
}

/// Tiêu đề ba phần, phần II và phần III của phiếu v2. Ô tròn để trống bên
/// trong: ý nghĩa của ô đọc từ nhãn cột và nhãn hàng.
void _addPartOps(List<SheetOp> ops, SheetLayout layout, SheetPartTexts texts) {
  void label(
    String name,
    MmRect rect,
    String text, {
    double size = SheetPdfStyle.labelSize,
    SheetTextWeight weight = SheetTextWeight.bold,
    SheetTextAlign align = SheetTextAlign.center,
    double gray = 0,
  }) => ops.add(
    TextOp(
      name,
      rect,
      text,
      size: size,
      weight: weight,
      align: align,
      gray: gray,
    ),
  );

  for (final title in layout.partTitles) {
    label(
      '${title.part.name}.title',
      title.rect,
      texts.title(title.part),
      align: SheetTextAlign.left,
    );
  }

  for (final block in layout.trueFalseBlocks) {
    final name = 'trueFalse.q${block.question}';
    label(
      '$name.label',
      block.questionLabel,
      '${texts.question} ${block.question}',
    );
    for (final (i, rect) in block.choiceLabels.indexed) {
      label(
        '$name.choice${i == 0}',
        rect,
        i == 0 ? texts.trueLabel : texts.falseLabel,
        size: SheetPdfStyle.trueFalseLabelSize,
      );
    }
    for (final (i, rect) in block.statementLabels.indexed) {
      final letter = TrueFalseBubble.statementLetters[i];
      label('$name.$letter.label', rect, letter);
    }
    for (final bubble in block.bubbles) {
      ops.add(StrokeCircleOp(bubble.name, bubble.center, bubble.radius));
    }
  }

  for (final block in layout.shortAnswerBlocks) {
    final name = 'shortAnswer.q${block.question}';
    label(
      '$name.label',
      block.questionLabel,
      '${texts.question} ${block.question}',
    );
    for (final (i, box) in block.writeInBoxes.indexed) {
      ops.add(StrokeRectOp('$name.writeIn$i', box));
    }
    for (final row in block.rowLabels) {
      final symbol = ShortAnswerBubble.symbols[row.symbol];
      final isDigit = symbol != '-' && symbol != ',';
      label(
        '$name.rowLabel${row.symbol}',
        row.rect,
        // Dấu trừ thật (U+2212) dài hơn gạch nối, dễ thấy hơn khi in.
        symbol == '-' ? '\u2212' : symbol,
        weight: isDigit ? SheetTextWeight.regular : SheetTextWeight.bold,
        size: isDigit ? SheetPdfStyle.labelSize : SheetPdfStyle.signLabelSize,
        gray: isDigit ? SheetPdfStyle.secondaryGray : 0,
      );
    }
    for (final bubble in block.bubbles) {
      ops.add(StrokeCircleOp(bubble.name, bubble.center, bubble.radius));
    }
  }
}

/// Ô đen của marker, mỗi ô cạnh `rect.width / gridSize`.
List<MmRect> _markerCells(MarkerSpec marker) {
  final grid = ArucoDict4x4.cells(marker.id);
  final n = ArucoDict4x4.gridSize;
  final cellW = marker.rect.width / n;
  final cellH = marker.rect.height / n;
  return [
    for (var r = 0; r < n; r++)
      for (var c = 0; c < n; c++)
        if (grid[r][c])
          MmRect(
            left: marker.rect.left + c * cellW,
            top: marker.rect.top + r * cellH,
            width: cellW,
            height: cellH,
          ),
  ];
}
