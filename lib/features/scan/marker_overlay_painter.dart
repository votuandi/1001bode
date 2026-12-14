import 'package:material_ui/material_ui.dart';
import 'package:omr/omr.dart';

/// Draws green bounding quads and marker IDs over the displayed image.
class MarkerOverlayPainter extends CustomPainter {
  const MarkerOverlayPainter({
    required this.markers,
    required this.imageWidth,
    required this.imageHeight,
    required this.borderColor,
    required this.labelBackgroundColor,
    required this.labelTextStyle,
  });

  final List<DetectedMarker> markers;
  final int imageWidth;
  final int imageHeight;
  final Color borderColor;
  final Color labelBackgroundColor;
  final TextStyle labelTextStyle;

  @override
  void paint(Canvas canvas, Size size) {
    if (imageWidth <= 0 || imageHeight <= 0 || markers.isEmpty) {
      return;
    }

    final scaleX = size.width / imageWidth;
    final scaleY = size.height / imageHeight;

    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final badgePaint = Paint()
      ..color = labelBackgroundColor
      ..style = PaintingStyle.fill;

    for (final marker in markers) {
      if (marker.corners.length < 4) continue;

      final path = Path()
        ..moveTo(marker.corners[0].x * scaleX, marker.corners[0].y * scaleY);
      for (var i = 1; i < marker.corners.length; i++) {
        path.lineTo(marker.corners[i].x * scaleX, marker.corners[i].y * scaleY);
      }
      path.close();
      canvas.drawPath(path, borderPaint);

      final textPainter = TextPainter(
        text: TextSpan(text: 'ID ${marker.id}', style: labelTextStyle),
        textDirection: TextDirection.ltr,
      )..layout();

      final anchorX = (marker.corners[0].x * scaleX).clamp(
        0.0,
        (size.width - textPainter.width - 8).clamp(0.0, size.width),
      );
      final anchorY = (marker.corners[0].y * scaleY - textPainter.height - 6)
          .clamp(
            0.0,
            (size.height - textPainter.height - 4).clamp(0.0, size.height),
          );

      final badgeRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(
          anchorX,
          anchorY,
          textPainter.width + 8,
          textPainter.height + 4,
        ),
        const Radius.circular(4),
      );
      canvas.drawRRect(badgeRect, badgePaint);
      textPainter.paint(canvas, Offset(anchorX + 4, anchorY + 2));
    }
  }

  @override
  bool shouldRepaint(covariant MarkerOverlayPainter oldDelegate) {
    return oldDelegate.markers != markers ||
        oldDelegate.imageWidth != imageWidth ||
        oldDelegate.imageHeight != imageHeight ||
        oldDelegate.borderColor != borderColor;
  }
}
