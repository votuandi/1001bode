import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omr/omr.dart';

import '../../app/theme.dart';

/// Khung hướng dẫn trên xem trước camera (C02): hình chữ nhật cùng tỉ lệ với
/// trang phiếu trong [SheetLayout], chỉ vẽ 4 góc; góc nào đang thấy marker
/// thì chuyển màu "đúng" của theme.
class ScanGuideOverlay extends StatelessWidget {
  const ScanGuideOverlay({super.key, required this.found});

  final Set<MarkerCorner> found;

  /// Tỉ lệ cao/rộng của trang phiếu, từ SheetLayout (quy tắc 1).
  static final double pageAspect = () {
    final layout = layoutFor(questionCount: SheetV1.maxQuestions);
    return layout.pageHeight / layout.pageWidth;
  }();

  @override
  Widget build(BuildContext context) {
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    return IgnorePointer(
      child: Semantics(
        // Trạng thái đã đọc qua dòng trạng thái; khung chỉ để nhìn.
        excludeSemantics: true,
        child: CustomPaint(
          key: const Key('scanGuide'),
          painter: _GuidePainter(
            found: found,
            idle: tokens.text,
            seen: tokens.correct,
            margin: spacing.xl,
            stroke: 5,
            arm: 40,
            radius: spacing.radiusControl,
          ),
        ),
      ),
    );
  }
}

class _GuidePainter extends CustomPainter {
  _GuidePainter({
    required this.found,
    required this.idle,
    required this.seen,
    required this.margin,
    required this.stroke,
    required this.arm,
    required this.radius,
  });

  final Set<MarkerCorner> found;
  final Color idle;
  final Color seen;
  final double margin;
  final double stroke;
  final double arm;
  final double radius;

  /// Khung phiếu căn giữa, chừa [margin] mỗi bên và chỗ cho dòng trạng thái
  /// ở dưới.
  static Rect guideRect(Size size, double margin) {
    final aspect = ScanGuideOverlay.pageAspect;
    final maxW = size.width - 2 * margin;
    final maxH = size.height - 3 * margin;
    final w = math.max(0.0, math.min(maxW, maxH / aspect));
    final h = w * aspect;
    final top = math.max(0.0, (size.height - margin - h) / 2);
    return Rect.fromLTWH((size.width - w) / 2, top, w, h);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final r = guideRect(size, margin);
    if (r.isEmpty) return;
    for (final corner in MarkerCorner.values) {
      final paint = Paint()
        ..color = found.contains(corner) ? seen : idle
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round;
      final (x, y, dx, dy) = switch (corner) {
        MarkerCorner.topLeft => (r.left, r.top, 1.0, 1.0),
        MarkerCorner.topRight => (r.right, r.top, -1.0, 1.0),
        MarkerCorner.bottomRight => (r.right, r.bottom, -1.0, -1.0),
        MarkerCorner.bottomLeft => (r.left, r.bottom, 1.0, -1.0),
      };
      final path = Path()
        ..moveTo(x, y + dy * arm)
        ..lineTo(x, y + dy * radius)
        ..arcToPoint(
          Offset(x + dx * radius, y),
          radius: Radius.circular(radius),
          clockwise: dx * dy > 0,
        )
        ..lineTo(x + dx * arm, y);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(_GuidePainter old) =>
      !setEquals(old.found, found) || old.idle != idle || old.seen != seen;
}
