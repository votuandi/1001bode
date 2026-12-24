// Xem trước camera (US-23): phân tích khung và dòng trạng thái. Ảnh tổng hợp
// chỉ kiểm luồng xử lý; ngưỡng thật hiệu chỉnh trên máy thật.

import 'dart:typed_data';

import 'package:dartcv4/dartcv.dart' as cv;
import 'package:omr/omr.dart';
import 'package:test/test.dart';

import 'support/synthetic_sheet.dart';

final _layout = layoutFor(questionCount: 20);
final _qr = SheetQrPayload(
  shortId: 'ABC123',
  variantCode: '101',
  questionCount: 20,
).encode();

/// Khung xám của một ảnh chụp phiếu tổng hợp ở [width]×[height].
LumaFrame _frame({
  int width = 720,
  int height = 1280,
  double fillFraction = 0.85,
  double blurSigma = 0,
  double brightness = 1,
  int padding = 0,
  SheetLayout? layout,
  List<int>? markerIds,
  void Function(cv.Mat page)? edit,
}) {
  final page = renderSheet(
    layout: layout ?? _layout,
    qrText: _qr,
    markerIds: markerIds,
  );
  edit?.call(page);
  final jpeg = photograph(
    page,
    width: width,
    height: height,
    fillFraction: fillFraction,
    blurSigma: blurSigma,
  );
  page.dispose();
  var gray = cv.imdecode(jpeg, cv.IMREAD_GRAYSCALE);
  if (brightness != 1) {
    final dim = gray.convertTo(cv.MatType.CV_8UC1, alpha: brightness);
    gray.dispose();
    gray = dim;
  }
  final data = Uint8List.fromList(gray.data);
  gray.dispose();
  if (padding == 0) {
    return LumaFrame(bytes: data, width: width, height: height);
  }
  final stride = width + padding;
  final padded = Uint8List(stride * height)..fillRange(0, stride * height, 7);
  for (var y = 0; y < height; y++) {
    padded.setRange(y * stride, y * stride + width, data, y * width);
  }
  return LumaFrame(
    bytes: padded,
    width: width,
    height: height,
    rowStride: stride,
  );
}

FrameAnalysis _analysis({
  Set<MarkerCorner> corners = const {
    MarkerCorner.topLeft,
    MarkerCorner.topRight,
    MarkerCorner.bottomRight,
    MarkerCorner.bottomLeft,
  },
  double spread = 0.6,
  double dx = 0,
  double meanLuma = 150,
  double sharpness = 1,
}) {
  // Khung dọc 9:16, toạ độ theo cạnh dài: x trong 0–0,5625, y trong 0–1.
  const cx = 0.28;
  const cy = 0.5;
  final half = spread / 2;
  final pos = {
    MarkerCorner.topLeft: (cx - half * 0.7, cy - half),
    MarkerCorner.topRight: (cx + half * 0.7, cy - half),
    MarkerCorner.bottomRight: (cx + half * 0.7, cy + half),
    MarkerCorner.bottomLeft: (cx - half * 0.7, cy + half),
  };
  return FrameAnalysis(
    markers: {
      for (final c in corners)
        c: LiveMarker(x: pos[c]!.$1 + dx, y: pos[c]!.$2, side: 0.03),
    },
    meanLuma: meanLuma,
    sharpness: sharpness,
    aspect: 9 / 16,
    elapsedMs: 10,
  );
}

Duration _ms(int ms) => Duration(milliseconds: ms);

void main() {
  group('analyzeLumaFrame', () {
    test('finds the four corners of a sheet that fills the frame', () {
      final a = analyzeLumaFrame(_frame());
      expect(a.markers.keys, unorderedEquals(MarkerCorner.values));
      expect(
        a.sheetAreaFraction,
        greaterThan(LiveScanTuning.minSheetAreaFraction),
      );
      expect(a.meanLuma, greaterThan(LiveScanTuning.minMeanLuma));
      expect(a.sharpness, greaterThan(LiveScanTuning.minSharpness));
      expect(a.aspect, closeTo(720 / 1280, 1e-9));
    });

    test('finds the four corners of a three-part sheet and captures it', () {
      final a = analyzeLumaFrame(_frame(layout: fullLayouts.last));
      expect(fullLayouts.last.version, SheetV2.version);
      expect(a.markers.keys, unorderedEquals(MarkerCorner.values));
      final tracker = LiveScanTracker();
      final captures = [
        for (var ms = 0; ms <= 1000; ms += 125)
          tracker.update(a, _ms(ms)).capture,
      ];
      expect(captures.where((c) => c), hasLength(1));
    });

    test('never joins corners of two kinds of sheet into one', () {
      // Trên trái và trên phải của v1, dưới phải và dưới trái của v2.
      final a = analyzeLumaFrame(_frame(markerIds: [0, 1, 6, 7]));
      expect(a.markers, hasLength(2));
      expect(
        a.markers.keys,
        anyOf(
          unorderedEquals([MarkerCorner.topLeft, MarkerCorner.topRight]),
          unorderedEquals([MarkerCorner.bottomLeft, MarkerCorner.bottomRight]),
        ),
      );
    });

    test('reads frames whose rows carry padding bytes', () {
      final plain = analyzeLumaFrame(_frame());
      final padded = analyzeLumaFrame(_frame(padding: 64));
      expect(padded.markers.keys, unorderedEquals(plain.markers.keys));
      for (final c in plain.markers.keys) {
        expect(padded.markers[c]!.x, closeTo(plain.markers[c]!.x, 1e-6));
        expect(padded.markers[c]!.y, closeTo(plain.markers[c]!.y, 1e-6));
      }
    });

    test('scales large frames down and keeps coordinates relative', () {
      final small = analyzeLumaFrame(_frame());
      final big = analyzeLumaFrame(_frame(width: 1080, height: 1920));
      expect(big.markers.keys, unorderedEquals(MarkerCorner.values));
      expect(big.sheetAreaFraction, closeTo(small.sheetAreaFraction, 0.02));
    });

    test('names the corner whose marker is covered', () {
      final covered = _layout.markers
          .firstWhere((m) => m.corner == MarkerCorner.bottomRight)
          .rect;
      final a = analyzeLumaFrame(_frame(edit: (p) => coverRect(p, covered)));
      expect(
        a.markers.keys,
        unorderedEquals([
          MarkerCorner.topLeft,
          MarkerCorner.topRight,
          MarkerCorner.bottomLeft,
        ]),
      );
    });

    test('a sheet far away covers little of the frame', () {
      final a = analyzeLumaFrame(_frame(fillFraction: 0.45));
      expect(a.markers, hasLength(4));
      expect(
        a.sheetAreaFraction,
        lessThan(LiveScanTuning.minSheetAreaFraction),
      );
    });

    test('measures a dark frame as dark', () {
      final a = analyzeLumaFrame(_frame(brightness: 0.25));
      expect(a.meanLuma, lessThan(LiveScanTuning.minMeanLuma));
    });

    test('measures a blurred frame as blurry', () {
      final a = analyzeLumaFrame(_frame(blurSigma: 6));
      expect(a.sharpness, lessThan(LiveScanTuning.minSharpness));
    });

    test('an empty table has no markers', () {
      final blank = LumaFrame(
        bytes: Uint8List(320 * 240)..fillRange(0, 320 * 240, 128),
        width: 320,
        height: 240,
      );
      expect(analyzeLumaFrame(blank).markers, isEmpty);
    });

    test('rejects a frame whose size does not match its bytes', () {
      expect(
        () => analyzeLumaFrame(
          LumaFrame(bytes: Uint8List(100), width: 20, height: 20),
        ),
        throwsArgumentError,
      );
      expect(
        () => analyzeLumaFrame(
          LumaFrame(
            bytes: Uint8List(400),
            width: 20,
            height: 20,
            rowStride: 10,
          ),
        ),
        throwsArgumentError,
      );
    });
  });

  group('LiveScanTracker', () {
    test('asks for the sheet when nothing is in view', () {
      final s = LiveScanTracker().update(_analysis(corners: {}), _ms(0));
      expect(s.status, LiveScanStatus.noSheet);
      expect(s.foundCorners, isEmpty);
      expect(s.capture, isFalse);
    });

    test('says too dark before anything else when the room is dark', () {
      final t = LiveScanTracker();
      expect(
        t.update(_analysis(corners: {}, meanLuma: 20), _ms(0)).status,
        LiveScanStatus.tooDark,
      );
      expect(
        t
            .update(
              _analysis(corners: {MarkerCorner.topLeft}, meanLuma: 20),
              _ms(125),
            )
            .status,
        LiveScanStatus.tooDark,
      );
      expect(
        t.update(_analysis(meanLuma: 20), _ms(250)).status,
        LiveScanStatus.tooDark,
      );
    });

    test('says blurry when no marker can be found in a blurred frame', () {
      final s = LiveScanTracker().update(
        _analysis(corners: {}, sharpness: 0.1),
        _ms(0),
      );
      expect(s.status, LiveScanStatus.blurry);
    });

    test(
      'says blurry when all four markers are seen but the frame is soft',
      () {
        final t = LiveScanTracker()..update(_analysis(sharpness: 0.1), _ms(0));
        expect(
          t.update(_analysis(sharpness: 0.1), _ms(125)).status,
          LiveScanStatus.blurry,
        );
      },
    );

    test('lights the corners it sees and asks for the whole sheet', () {
      final s = LiveScanTracker().update(
        _analysis(corners: {MarkerCorner.topLeft, MarkerCorner.topRight}),
        _ms(0),
      );
      expect(s.status, LiveScanStatus.partialSheet);
      expect(s.foundCorners, {MarkerCorner.topLeft, MarkerCorner.topRight});
    });

    test('asks to come closer when the sheet is small in the frame', () {
      final s = LiveScanTracker().update(_analysis(spread: 0.25), _ms(0));
      expect(s.status, LiveScanStatus.tooFar);
      expect(s.foundCorners, hasLength(4));
    });

    test('says hold still while the markers move', () {
      final t = LiveScanTracker();
      expect(t.update(_analysis(), _ms(0)).status, LiveScanStatus.shaking);
      // 0,03 cạnh dài trong 125 ms = 0,24/giây.
      expect(
        t.update(_analysis(dx: 0.03), _ms(125)).status,
        LiveScanStatus.shaking,
      );
    });

    test('captures once after holding still for half a second', () {
      final t = LiveScanTracker();
      final states = [
        for (var i = 0; i <= 6; i++) t.update(_analysis(), _ms(i * 125)),
      ];
      expect(states.first.status, LiveScanStatus.shaking);
      expect(states[1].status, LiveScanStatus.steadying);
      // Yên từ 125 ms: 625 ms là khung đầu tiên sau 0,5 giây.
      expect(
        [for (final s in states) s.capture],
        [false, false, false, false, false, true, false],
      );
      expect(states.last.status, LiveScanStatus.awaitingNextSheet);
    });

    test('a shake restarts the half second', () {
      final t = LiveScanTracker();
      t.update(_analysis(), _ms(0));
      t.update(_analysis(), _ms(125));
      t.update(_analysis(), _ms(250));
      t.update(_analysis(dx: 0.03), _ms(375));
      final captures = [
        for (var i = 4; i <= 9; i++)
          t.update(_analysis(dx: 0.03), _ms(i * 125)).capture,
      ];
      // Yên lại từ 500 ms: chụp ở 1000 ms.
      expect(captures, [false, false, false, false, true, false]);
    });

    test('waits for the captured sheet to leave before the next one', () {
      final t = LiveScanTracker();
      var at = 0;
      LiveScanState feed(FrameAnalysis a) {
        at += 125;
        return t.update(a, _ms(at));
      }

      var guard = 0;
      while (!feed(_analysis()).capture) {
        expect(++guard, lessThan(20));
      }
      for (var i = 0; i < 10; i++) {
        final s = feed(_analysis());
        expect(s.status, LiveScanStatus.awaitingNextSheet);
        expect(s.capture, isFalse);
      }
      expect(
        feed(_analysis(corners: {MarkerCorner.topLeft})).status,
        LiveScanStatus.partialSheet,
      );
      expect(feed(_analysis()).status, LiveScanStatus.steadying);
      var captured = false;
      for (var i = 0; i < 5 && !captured; i++) {
        captured = feed(_analysis()).capture;
      }
      expect(captured, isTrue);
    });

    test('a manual capture also waits for the sheet to leave', () {
      final t = LiveScanTracker()..update(_analysis(), _ms(0));
      t.markCaptured();
      expect(
        t.update(_analysis(), _ms(125)).status,
        LiveScanStatus.awaitingNextSheet,
      );
      t.reset();
      expect(t.update(_analysis(), _ms(250)).status, LiveScanStatus.shaking);
    });

    test('drives the states from analysed synthetic frames', () {
      final t = LiveScanTracker();
      expect(
        t.update(analyzeLumaFrame(_frame(fillFraction: 0.45)), _ms(0)).status,
        LiveScanStatus.tooFar,
      );
      final sharp = analyzeLumaFrame(_frame());
      t.update(sharp, _ms(125));
      expect(t.update(sharp, _ms(250)).status, LiveScanStatus.steadying);
    });
  });
}
