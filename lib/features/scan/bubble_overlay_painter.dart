import 'package:material_ui/material_ui.dart';
import 'package:omr/omr.dart';

/// Vẽ vòng quanh các ô trên ảnh đã nắn: ô được nhận là đã tô có vòng
/// [filledColor], ô sát ngưỡng có vòng [uncertainColor].
class BubbleOverlayPainter extends CustomPainter {
  const BubbleOverlayPainter({
    required this.bubbles,
    required this.pxPerMm,
    required this.imageWidth,
    required this.imageHeight,
    required this.filledColor,
    required this.uncertainColor,
  });

  final List<BubbleReading> bubbles;
  final double pxPerMm;
  final int imageWidth;
  final int imageHeight;
  final Color filledColor;
  final Color uncertainColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (imageWidth <= 0 || imageHeight <= 0) return;
    final sx = size.width / imageWidth * pxPerMm;
    final sy = size.height / imageHeight * pxPerMm;
    final filled = Paint()
      ..color = filledColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final uncertain = Paint()
      ..color = uncertainColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final reading in bubbles) {
      final paint = switch (reading.fillClass) {
        FillClass.filled => filled,
        FillClass.uncertain => uncertain,
        FillClass.empty => null,
      };
      if (paint == null) continue;
      final b = reading.bubble;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(b.center.x * sx, b.center.y * sy),
          width: b.radius * 2.6 * sx,
          height: b.radius * 2.6 * sy,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(BubbleOverlayPainter oldDelegate) =>
      oldDelegate.bubbles != bubbles ||
      oldDelegate.pxPerMm != pxPerMm ||
      oldDelegate.filledColor != filledColor ||
      oldDelegate.uncertainColor != uncertainColor;
}
