// Vết tô tràn viền hay bóng đổ (US-61), trên vùng tối vẽ bằng công thức.
// Thuần Dart; ca trên ảnh ở `overflow_marks_test.dart`.

import 'dart:math' as math;

import 'package:omr/src/scan/shadow_check.dart';
import 'package:test/test.dart';

const _paper = 0.03;
const _dark = 0.3;

/// Kết quả khi ô nằm trong vùng [isDark] (toạ độ theo bán kính ô).
bool _shadow(bool Function(double x, double y) isDark) =>
    mayBeShadow(_dark, 0.13, (dx, dy, _) => isDark(dx, dy) ? _dark : _paper);

bool Function(double, double) _disc(double r, [double cx = 0, double cy = 0]) =>
    (x, y) => math.sqrt(math.pow(x - cx, 2) + math.pow(y - cy, 2)) <= r;

void main() {
  test('vết tô tròn, tới 1,8 lần bán kính, không phải bóng', () {
    for (final r in [0.9, 1.25, 1.35, 1.5, 1.8]) {
      expect(_shadow(_disc(r)), isFalse, reason: 'r=$r');
      expect(_shadow(_disc(r * 0.95, 0.1, -0.05)), isFalse, reason: 'lệch $r');
    }
  });

  test('hai vết tô dính nhau thắt lại ở giữa, không phải bóng', () {
    // Khoảng cách hai hàng của phiếu v1 và v2 theo bán kính ô.
    for (final pitch in [2.8, 5.8 / 2.25]) {
      for (final r in [1.35, 1.5, 1.6]) {
        final ink = [_disc(r), _disc(r, 0, pitch), _disc(r, 0, -pitch)];
        expect(
          _shadow((x, y) => ink.any((d) => d(x, y))),
          isFalse,
          reason: 'pitch=$pitch r=$r',
        );
      }
    }
  });

  test('vết tô lớn phủ cả các điểm chéo: không rõ, cần xem lại', () {
    expect(_shadow(_disc(2.2)), isTrue);
  });

  test('dải bóng mọi góc, từ 0,85 lần bán kính mỗi bên', () {
    for (var deg = 0; deg < 180; deg += 5) {
      final a = deg * math.pi / 180;
      for (var w = 0.85; w <= 4; w += 0.1) {
        expect(
          _shadow((x, y) => (x * math.cos(a) + y * math.sin(a)).abs() <= w),
          isTrue,
          reason: 'góc $deg, nửa bề rộng ${w.toStringAsFixed(2)}',
        );
      }
    }
  });

  test('nửa mặt phẳng và góc bóng phủ hết ô', () {
    for (var deg = 0; deg < 360; deg += 5) {
      final a = deg * math.pi / 180;
      double u(double x, double y) => x * math.cos(a) + y * math.sin(a);
      double v(double x, double y) => y * math.cos(a) - x * math.sin(a);
      expect(_shadow((x, y) => u(x, y) >= -1), isTrue, reason: 'mép $deg');
      expect(
        _shadow((x, y) => u(x, y) >= -1 && v(x, y) >= -1),
        isTrue,
        reason: 'góc bóng $deg',
      );
    }
  });
}
