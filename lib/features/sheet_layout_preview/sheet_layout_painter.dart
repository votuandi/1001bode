import 'package:material_ui/material_ui.dart';

import '../../core/sheet_layout/sheet_layout.dart';

/// Vẽ SheetLayout lên Canvas, co theo khung, để soát bố cục bằng mắt.
///
/// Mọi toạ độ lấy từ [layout]; painter chỉ đổi mm sang pixel.
class SheetLayoutPainter extends CustomPainter {
  const SheetLayoutPainter({
    required this.layout,
    required this.paperColor,
    required this.inkColor,
    required this.mutedColor,
    required this.accentColor,
    required this.labelFillColor,
  });

  final SheetLayout layout;
  final Color paperColor;
  final Color inkColor;
  final Color mutedColor;
  final Color accentColor;
  final Color labelFillColor;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / layout.pageWidth;
    Rect toPx(MmRect r) => Rect.fromLTWH(
      r.left * scale,
      r.top * scale,
      r.width * scale,
      r.height * scale,
    );

    canvas.drawRect(Offset.zero & size, Paint()..color = paperColor);

    final hairline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    canvas.drawRect(
      toPx(layout.printableArea),
      Paint.from(hairline)..color = labelFillColor,
    );

    for (final marker in layout.markers) {
      canvas.drawRect(toPx(marker.rect), Paint()..color = inkColor);
    }

    final accent = Paint.from(hairline)..color = accentColor;
    canvas.drawRect(toPx(layout.qr), accent);
    canvas.drawRect(toPx(layout.variantCodeLabel), accent);

    final muted = Paint.from(hairline)..color = mutedColor;
    for (final r in [
      layout.nameField,
      layout.classField,
      layout.instructions,
    ]) {
      canvas.drawRect(toPx(r), muted);
    }

    final labelFill = Paint()..color = labelFillColor;
    for (final grid in [layout.studentIdGrid, layout.variantCodeGrid]) {
      canvas.drawRect(toPx(grid.title), labelFill);
      for (final r in grid.rowLabels) {
        canvas.drawRect(toPx(r), labelFill);
      }
      for (final r in grid.writeInBoxes) {
        canvas.drawRect(toPx(r), muted);
      }
    }
    for (final r in [
      for (final block in layout.answerBlocks) ...[
        ...block.choiceLabels,
        ...block.questionLabels,
      ],
      for (final title in layout.partTitles) title.rect,
      for (final block in layout.trueFalseBlocks) ...[
        block.questionLabel,
        ...block.choiceLabels,
        ...block.statementLabels,
      ],
      for (final block in layout.shortAnswerBlocks) ...[
        block.questionLabel,
        for (final label in block.rowLabels) label.rect,
      ],
    ]) {
      canvas.drawRect(toPx(r), labelFill);
    }
    for (final block in layout.shortAnswerBlocks) {
      for (final r in block.writeInBoxes) {
        canvas.drawRect(toPx(r), muted);
      }
    }

    final bubblePaint = Paint.from(hairline)..color = inkColor;
    for (final bubble in layout.allBubbles) {
      canvas.drawCircle(
        Offset(bubble.center.x * scale, bubble.center.y * scale),
        bubble.radius * scale,
        bubblePaint,
      );
    }
  }

  @override
  bool shouldRepaint(SheetLayoutPainter oldDelegate) =>
      oldDelegate.layout != layout ||
      oldDelegate.paperColor != paperColor ||
      oldDelegate.inkColor != inkColor ||
      oldDelegate.mutedColor != mutedColor ||
      oldDelegate.accentColor != accentColor ||
      oldDelegate.labelFillColor != labelFillColor;
}
