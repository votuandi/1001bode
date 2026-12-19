/// Bộ sinh ca test khép vòng của bộ chấm (US-31): mỗi seed cho một phiếu
/// tổng hợp với đáp án biết trước, tô giả với độ đậm, hình dạng, vết tẩy khác
/// nhau, rồi chụp giả với nghiêng, xoay, mờ, nhiễu, bóng đổ.
///
/// Phiếu vẽ từ [SheetLayout] (cùng nguồn toạ độ với bộ vẽ PDF và bộ chấm).
/// Kết quả chỉ để đo hồi quy trên máy dev và CI; không bao giờ tính cho Gate 1
/// hay Gate 2 (`"source": "synthetic"`).
library;

import 'dart:math' as math;
import 'dart:typed_data';

import 'package:dartcv4/dartcv.dart' as cv;

import '../regression/fixture.dart';
import '../sheet_layout/sheet_layout.dart';
import '../sheet_qr_payload.dart';
import 'synthetic_sheet.dart';

/// Phiên bản bộ sinh: đổi phân phối hay cách vẽ thì tăng, để baseline cũ
/// không bị so nhầm với bộ ca mới.
const int synthGeneratorVersion = 1;

/// Độ phân giải vẽ phiếu phẳng (px/mm).
const double _ppm = 8;

/// Loại bút: khoảng mức xám (0 đen, 255 trắng) của vết tô.
enum SynthPen {
  ballpoint(20, 55),
  pencil2B(60, 110),
  pencilHB(110, 150),
  light(150, 190);

  const SynthPen(this.minGray, this.maxGray);
  final int minGray;
  final int maxGray;
}

/// Hình dạng vết tô.
enum SynthShape {
  /// Tô kín ô.
  full,

  /// Tô lệch tâm.
  offset,

  /// Tô nửa ô.
  half,

  /// Tô nguệch ngoạc bằng nét dày.
  scribble,
}

/// Một vết trên ô: đáp án thật hay vết tẩy còn sót (không tính là tô).
class SynthMark {
  const SynthMark({
    required this.question,
    required this.choice,
    required this.gray,
    required this.shape,
    this.erased = false,
  });

  final int question;
  final int choice;
  final int gray;
  final SynthShape shape;

  /// Vết tẩy dở: vẫn thấy vệt xám nhạt, đáp án mong đợi là không tô.
  final bool erased;
}

/// Tham số chụp giả.
class SynthPhoto {
  const SynthPhoto({
    required this.rotationDeg,
    required this.tiltDeg,
    required this.yawDeg,
    required this.width,
    required this.height,
    required this.fillFraction,
    required this.lightFalloff,
    required this.noiseSigma,
    required this.blurSigma,
    required this.background,
    required this.jpegQuality,
    this.shadow,
  });

  final double rotationDeg;
  final double tiltDeg;
  final double yawDeg;
  final int width;
  final int height;
  final double fillFraction;
  final double lightFalloff;
  final double noiseSigma;
  final double blurSigma;
  final int background;
  final int jpegQuality;
  final Shadow? shadow;

  Map<String, String> toConditions() => {
    'rotation': rotationDeg.toStringAsFixed(1),
    'tilt': tiltDeg.toStringAsFixed(1),
    'yaw': yawDeg.toStringAsFixed(1),
    'size': '${width}x$height',
    'fill': fillFraction.toStringAsFixed(2),
    'light': lightFalloff.toStringAsFixed(2),
    'noise': noiseSigma.toStringAsFixed(1),
    'blur': blurSigma.toStringAsFixed(2),
    'background': '$background',
    'jpeg': '$jpegQuality',
    'shadow': shadow == null ? 'none' : shadow!.strength.toStringAsFixed(2),
  };
}

/// Một ca test tổng hợp.
class SynthCase {
  const SynthCase({
    required this.seed,
    required this.sheet,
    required this.pen,
    required this.marks,
    required this.photo,
  });

  final int seed;
  final ExpectedSheet sheet;
  final SynthPen pen;
  final List<SynthMark> marks;
  final SynthPhoto photo;

  String get name => 'synth-${seed.toString().padLeft(6, '0')}';

  /// Tệp kết quả mong đợi theo định dạng bộ ảnh hồi quy (US-06).
  Map<String, Object?> toFixtureJson() => {
    'schema': fixtureSchemaVersion,
    'source': FixtureSource.synthetic.name,
    'conditions': {
      'generator': 'v$synthGeneratorVersion',
      'seed': '$seed',
      'pen': pen.name,
      ...photo.toConditions(),
    },
    ...sheet.toJson(),
  };

  /// Vẽ phiếu, tô, chụp giả; trả về JPEG.
  Uint8List render() {
    final layout = layoutFor(questionCount: sheet.questionCount);
    final payload = SheetQrPayload(
      shortId: 'SYN${(seed % 1000).toString().padLeft(3, '0')}',
      variantCode: sheet.variantCode,
      questionCount: sheet.questionCount,
    );
    final page = renderSheet(
      layout: layout,
      qrText: payload.encode(),
      marks: const SheetMarks(),
      ppm: _ppm,
    );
    final rng = math.Random(seed ^ 0x5eed);
    try {
      for (final m in marks) {
        _drawMark(
          page,
          layout.bubblesForQuestion(m.question)[m.choice],
          m.gray,
          m.shape,
          rng,
        );
      }
      final sid = sheet.studentId;
      if (sid != null) {
        for (var c = 0; c < sid.length; c++) {
          final d = int.parse(sid[c]);
          final b = layout.studentIdGrid.bubbles.firstWhere(
            (b) => b.column == c && b.digit == d,
          );
          _drawMark(page, b, _jitter(rng, pen), SynthShape.full, rng);
        }
      }
      final p = photo;
      return photograph(
        page,
        rotationDeg: p.rotationDeg,
        tiltDeg: p.tiltDeg,
        yawDeg: p.yawDeg,
        width: p.width,
        height: p.height,
        fillFraction: p.fillFraction,
        lightFalloff: p.lightFalloff,
        noiseSigma: p.noiseSigma,
        blurSigma: p.blurSigma,
        background: p.background,
        jpegQuality: p.jpegQuality,
        seed: seed,
        shadow: p.shadow,
      );
    } finally {
      page.dispose();
    }
  }
}

int _jitter(math.Random rng, SynthPen pen) =>
    pen.minGray + rng.nextInt(pen.maxGray - pen.minGray + 1);

double _uniform(math.Random rng, double a, double b) =>
    a + rng.nextDouble() * (b - a);

T _weighted<T>(math.Random rng, List<(T, double)> options) {
  final total = options.fold(0.0, (a, o) => a + o.$2);
  var x = rng.nextDouble() * total;
  for (final (value, w) in options) {
    x -= w;
    if (x < 0) return value;
  }
  return options.last.$1;
}

/// Sinh ca test từ [seed]; cùng seed cho cùng ca trên mọi máy.
SynthCase generateSynthCase(int seed) {
  final rng = math.Random(seed);
  final questionCount = 10 + rng.nextInt(51); // 10–60
  final variantCode = '${100 + rng.nextInt(900)}';
  final studentId = rng.nextDouble() < 0.85
      ? List.generate(6, (_) => rng.nextInt(10)).join()
      : null;
  final pen = _weighted(rng, const [
    (SynthPen.ballpoint, 0.3),
    (SynthPen.pencil2B, 0.35),
    (SynthPen.pencilHB, 0.25),
    (SynthPen.light, 0.1),
  ]);

  // Tỉ lệ mỗi vết: phần lớn tô kín; tô lệch, nguệch ngoạc, nửa ô và vết tẩy
  // là ca khó, đủ hiếm để giống một lớp thật nhưng 2.000 phiếu vẫn có hàng
  // trăm ca mỗi loại.
  SynthShape shape() => _weighted(rng, const [
    (SynthShape.full, 0.78),
    (SynthShape.offset, 0.1),
    (SynthShape.half, 0.02),
    (SynthShape.scribble, 0.1),
  ]);

  final answers = <int, ExpectedAnswer>{};
  final notes = <int, String>{};
  final marks = <SynthMark>[];
  for (var q = 1; q <= questionCount; q++) {
    final kind = _weighted(rng, const [
      ('blank', 0.08),
      ('single', 0.865),
      ('multi', 0.03),
      ('erasedThenSingle', 0.015),
      ('erasedBlank', 0.01),
    ]);
    final order = [0, 1, 2, 3]..shuffle(rng);
    void addMark(int choice, {bool erased = false}) {
      final s = erased ? SynthShape.full : shape();
      marks.add(
        SynthMark(
          question: q,
          choice: choice,
          gray: erased ? 215 + rng.nextInt(24) : _jitter(rng, pen),
          shape: s,
          erased: erased,
        ),
      );
      if (!erased && s != SynthShape.full) {
        notes[q] = [?notes[q], '${s.name} ${'ABCD'[choice]}'].join(', ');
      }
    }

    switch (kind) {
      case 'blank':
        answers[q] = const BlankAnswer();
      case 'single':
        addMark(order[0]);
        answers[q] = SingleAnswer(order[0]);
      case 'multi':
        final n = 2 + rng.nextInt(2);
        final chosen = order.take(n).toSet();
        chosen.forEach(addMark);
        answers[q] = MultipleAnswer(chosen);
      case 'erasedThenSingle':
        addMark(order[1], erased: true);
        addMark(order[0]);
        answers[q] = SingleAnswer(order[0]);
        notes[q] = [?notes[q], 'tẩy dở ${'ABCD'[order[1]]}'].join(', ');
      case 'erasedBlank':
        addMark(order[0], erased: true);
        answers[q] = const BlankAnswer();
        notes[q] = 'tẩy dở ${'ABCD'[order[0]]}, để trống';
    }
  }

  final base = _weighted(rng, const [
    (0.0, 0.7),
    (180.0, 0.1),
    (90.0, 0.1),
    (270.0, 0.1),
  ]);
  final wide = rng.nextDouble() < 0.3;
  final photo = SynthPhoto(
    rotationDeg: base + _uniform(rng, -6, 6),
    tiltDeg: _uniform(rng, 0, 30),
    yawDeg: _uniform(rng, -15, 15),
    width: wide ? 1200 : 1500,
    height: wide ? 1600 : 2000,
    fillFraction: _uniform(rng, 0.7, 0.92),
    lightFalloff: _uniform(rng, 0, 0.45),
    noiseSigma: _uniform(rng, 2, 8),
    blurSigma: rng.nextDouble() < 0.5 ? 0 : _uniform(rng, 0.3, 1.2),
    background: 40 + rng.nextInt(101),
    jpegQuality: 70 + rng.nextInt(26),
    shadow: rng.nextDouble() < 0.35
        ? Shadow(
            anchor: (_uniform(rng, 0.2, 0.8), _uniform(rng, 0.2, 0.8)),
            angleDeg: _uniform(rng, 0, 360),
            strength: _uniform(rng, 0.2, 0.5),
            softness: _uniform(rng, 0.01, 0.08),
          )
        : null,
  );
  return SynthCase(
    seed: seed,
    sheet: ExpectedSheet(
      questionCount: questionCount,
      variantCode: variantCode,
      studentId: studentId,
      answers: answers,
      notes: notes,
    ),
    pen: pen,
    marks: marks,
    photo: photo,
  );
}

void _drawMark(
  cv.Mat page,
  Bubble b,
  int gray,
  SynthShape shape,
  math.Random rng,
) {
  int px(double mm) => (mm * _ppm).round();
  final color = cv.Scalar.all(gray.toDouble());
  final r = b.radius;
  switch (shape) {
    case SynthShape.full:
      final c = cv.Point(px(b.center.x), px(b.center.y));
      cv.circle(
        page,
        c,
        px(r * _uniform(rng, 0.85, 1.0)),
        color,
        thickness: -1,
        lineType: cv.LINE_AA,
      );
      c.dispose();
    case SynthShape.offset:
      final a = rng.nextDouble() * 2 * math.pi;
      final d = r * _uniform(rng, 0.15, 0.3);
      final c = cv.Point(
        px(b.center.x + d * math.cos(a)),
        px(b.center.y + d * math.sin(a)),
      );
      cv.circle(
        page,
        c,
        px(r * 0.9),
        color,
        thickness: -1,
        lineType: cv.LINE_AA,
      );
      c.dispose();
    case SynthShape.half:
      final c = cv.Point(px(b.center.x), px(b.center.y));
      final start = rng.nextDouble() * 360;
      cv.ellipse(
        page,
        c,
        cv.Point(px(r * 0.9), px(r * 0.9)),
        0,
        start,
        start + 180,
        color,
        thickness: -1,
        lineType: cv.LINE_AA,
      );
      c.dispose();
    case SynthShape.scribble:
      // Nét ngang zigzag dày phủ phần lớn ô.
      final strokes = 4 + rng.nextInt(3);
      final thickness = math.max(1, px(r * 0.5));
      final pts = <cv.Point>[];
      for (var i = 0; i <= strokes; i++) {
        final y = b.center.y - r * 0.75 + 1.5 * r * i / strokes;
        final x = b.center.x + (i.isEven ? -1 : 1) * r * 0.75;
        pts.add(
          cv.Point(
            px(x + _uniform(rng, -0.1, 0.1) * r),
            px(y + _uniform(rng, -0.08, 0.08) * r),
          ),
        );
      }
      for (var i = 0; i + 1 < pts.length; i++) {
        cv.line(
          page,
          pts[i],
          pts[i + 1],
          color,
          thickness: thickness,
          lineType: cv.LINE_AA,
        );
      }
      for (final p in pts) {
        p.dispose();
      }
  }
}
