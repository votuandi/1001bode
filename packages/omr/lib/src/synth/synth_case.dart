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
import '../sheet_layout/sheet_constants.dart';
import '../sheet_layout/sheet_constants_v2.dart';
import '../sheet_layout/sheet_layout.dart';
import '../sheet_qr_payload.dart';
import '../short_answer_rule.dart';
import 'synthetic_sheet.dart';

/// Phiên bản bộ sinh: đổi phân phối hay cách vẽ thì tăng, để baseline cũ
/// không bị so nhầm với bộ ca mới.
const int synthGeneratorVersion = 1;

/// Như [synthGeneratorVersion], cho bộ sinh phiếu 3 phần
/// ([generateThreePartSynthCase], US-61).
const int synthThreePartGeneratorVersion = 1;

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
    this.part = SheetPart.multipleChoice,
    this.group = 0,
  });

  final SheetPart part;

  /// Số câu trong phần, từ 1.
  final int question;

  /// Ý (phần II) hoặc cột (phần III); 0 ở câu A–D.
  final int group;

  /// Ô trong nhóm: A–D; 0 Đúng, 1 Sai; hoặc chỉ số trong
  /// [ShortAnswerBubble.symbols].
  final int choice;
  final int gray;
  final SynthShape shape;

  /// Vết tẩy dở: vẫn thấy vệt xám nhạt, đáp án mong đợi là không tô.
  final bool erased;

  Bubble bubbleOn(SheetLayout layout) => switch (part) {
    SheetPart.multipleChoice => layout.bubblesForQuestion(question)[choice],
    SheetPart.trueFalse =>
      layout.trueFalseBlocks[question - 1].bubbles.firstWhere(
        (b) => b.statement == group && b.isTrue == (choice == 0),
      ),
    SheetPart.shortAnswer =>
      layout.shortAnswerBlocks[question - 1].bubbles.firstWhere(
        (b) => b.column == group && b.symbol == choice,
      ),
  };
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

  bool get _threeParts => sheet.partCounts != null;

  String get name =>
      'synth-${_threeParts ? 'v2-' : ''}${seed.toString().padLeft(6, '0')}';

  /// Tệp kết quả mong đợi theo định dạng bộ ảnh hồi quy (US-06).
  Map<String, Object?> toFixtureJson() => {
    'schema': fixtureSchemaVersion,
    'source': FixtureSource.synthetic.name,
    'conditions': {
      'generator': _threeParts
          ? '3phan-v$synthThreePartGeneratorVersion'
          : 'v$synthGeneratorVersion',
      'seed': '$seed',
      'pen': pen.name,
      ...photo.toConditions(),
    },
    ...sheet.toJson(),
  };

  /// Vẽ phiếu, tô, chụp giả; trả về JPEG.
  Uint8List render() {
    final layout = sheet.layout;
    final shortId = 'SYN${(seed % 1000).toString().padLeft(3, '0')}';
    final counts = sheet.partCounts;
    final payload = counts == null
        ? SheetQrPayload(
            shortId: shortId,
            variantCode: sheet.variantCode,
            questionCount: sheet.questionCount,
          )
        : SheetQrPayload.threeParts(
            shortId: shortId,
            variantCode: sheet.variantCode,
            partCounts: counts,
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
        _drawMark(page, m.bubbleOn(layout), m.gray, m.shape, rng);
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

/// Sinh ca test phiếu v1 từ [seed]; cùng seed cho cùng ca trên mọi máy.
SynthCase generateSynthCase(int seed) {
  final rng = math.Random(seed);
  final questionCount = 10 + rng.nextInt(51); // 10–60
  final (:variantCode, :studentId, :pen) = _header(rng);
  final marks = _MarkMaker(rng, pen);
  final answers = {
    for (var q = 1; q <= questionCount; q++)
      q: marks.group(SheetPart.multipleChoice, q, 0, 4, '$q'),
  };
  return SynthCase(
    seed: seed,
    sheet: ExpectedSheet(
      questionCount: questionCount,
      variantCode: variantCode,
      studentId: studentId,
      answers: answers,
      notes: marks.notes,
    ),
    pen: pen,
    marks: marks.marks,
    photo: _photo(rng),
  );
}

/// Sinh ca test phiếu 3 phần (v2, US-61) từ [seed]: cùng phân phối bút, hình
/// dạng vết tô, vết tẩy và điều kiện chụp với [generateSynthCase].
SynthCase generateThreePartSynthCase(int seed) {
  final rng = math.Random(seed);
  // Phần lớn theo khung đề của Bộ (Toán, môn khoa học, môn không có phần
  // III); còn lại là phiếu đầy và số câu bất kỳ, có cả phần 0 câu.
  var counts = _weighted(rng, [
    (_counts(12, 4, 6), 0.35),
    (_counts(18, 4, 6), 0.2),
    (_counts(24, 4, 0), 0.1),
    (_counts(40, 8, 6), 0.1),
    (
      _counts(
        rng.nextInt(SheetV2.maxMultipleChoice + 1),
        rng.nextInt(SheetV2.maxTrueFalse + 1),
        rng.nextInt(SheetV2.maxShortAnswer + 1),
      ),
      0.25,
    ),
  ]);
  if (counts.total == 0) counts = _counts(1, 1, 1);
  final (:variantCode, :studentId, :pen) = _header(rng);
  final marks = _MarkMaker(rng, pen);
  final answers = {
    for (var q = 1; q <= counts.multipleChoice; q++)
      q: marks.group(
        SheetPart.multipleChoice,
        q,
        0,
        SheetV2.choicesPerQuestion,
        'I.$q',
      ),
  };
  final trueFalse = [
    for (var q = 1; q <= counts.trueFalse; q++)
      [
        for (var s = 0; s < SheetV2.statementsPerQuestion; s++)
          marks.group(
            SheetPart.trueFalse,
            q,
            s,
            2,
            'II.$q${TrueFalseBubble.statementLetters[s]}',
          ),
      ],
  ];
  final shortAnswers = [
    for (var q = 1; q <= counts.shortAnswer; q++) marks.shortAnswer(q),
  ];
  return SynthCase(
    seed: seed,
    sheet: ExpectedSheet(
      questionCount: counts.total,
      partCounts: counts,
      variantCode: variantCode,
      studentId: studentId,
      answers: answers,
      trueFalse: trueFalse,
      shortAnswers: shortAnswers,
      notes: marks.notes,
    ),
    pen: pen,
    marks: marks.marks,
    photo: _photo(rng),
  );
}

SheetPartCounts _counts(int one, int two, int three) =>
    SheetPartCounts(multipleChoice: one, trueFalse: two, shortAnswer: three);

/// Ca của loại phiếu [sheetVersion].
SynthCase generateSynthCaseFor(int sheetVersion, int seed) =>
    switch (sheetVersion) {
      SheetV1.version => generateSynthCase(seed),
      SheetV2.version => generateThreePartSynthCase(seed),
      _ => throw ArgumentError.value(sheetVersion, 'sheetVersion'),
    };

({String variantCode, String? studentId, SynthPen pen}) _header(
  math.Random rng,
) => (
  variantCode: '${100 + rng.nextInt(900)}',
  studentId: rng.nextDouble() < 0.85
      ? List.generate(6, (_) => rng.nextInt(10)).join()
      : null,
  pen: _weighted(rng, const [
    (SynthPen.ballpoint, 0.3),
    (SynthPen.pencil2B, 0.35),
    (SynthPen.pencilHB, 0.25),
    (SynthPen.light, 0.1),
  ]),
);

/// Sinh vết tô của một phiếu và ghi chú từng câu.
class _MarkMaker {
  _MarkMaker(this._rng, this._pen);

  final math.Random _rng;
  final SynthPen _pen;
  final marks = <SynthMark>[];
  final notes = <String, String>{};

  // Tỉ lệ mỗi vết: phần lớn tô kín; tô lệch, nguệch ngoạc, nửa ô và vết tẩy
  // là ca khó, đủ hiếm để giống một lớp thật nhưng 2.000 phiếu vẫn có hàng
  // trăm ca mỗi loại.
  SynthShape _shape() => _weighted(_rng, const [
    (SynthShape.full, 0.78),
    (SynthShape.offset, 0.1),
    (SynthShape.half, 0.02),
    (SynthShape.scribble, 0.1),
  ]);

  void _note(String label, String text) =>
      notes[label] = [?notes[label], text].join(', ');

  void _add(
    SheetPart part,
    int question,
    int group,
    int choice,
    String label, {
    bool erased = false,
  }) {
    final s = erased ? SynthShape.full : _shape();
    marks.add(
      SynthMark(
        part: part,
        question: question,
        group: group,
        choice: choice,
        gray: erased ? 215 + _rng.nextInt(24) : _jitter(_rng, _pen),
        shape: s,
        erased: erased,
      ),
    );
    if (!erased && s != SynthShape.full) {
      _note(label, '${s.name} ${_nameOf(part, choice)}');
    }
  }

  static String _nameOf(SheetPart part, int choice) => switch (part) {
    SheetPart.multipleChoice => AnswerBubble.choiceLetters[choice],
    SheetPart.trueFalse => statementSymbols[choice],
    SheetPart.shortAnswer => ShortAnswerBubble.symbols[choice],
  };

  /// Một nhóm [size] ô: một câu A–D hoặc một ý phần II.
  ExpectedAnswer group(
    SheetPart part,
    int question,
    int group,
    int size,
    String label,
  ) {
    final kind = _weighted(_rng, const [
      ('blank', 0.08),
      ('single', 0.865),
      ('multi', 0.03),
      ('erasedThenSingle', 0.015),
      ('erasedBlank', 0.01),
    ]);
    final order = List.generate(size, (i) => i)..shuffle(_rng);
    void add(int choice, {bool erased = false}) =>
        _add(part, question, group, choice, label, erased: erased);

    switch (kind) {
      case 'single':
        add(order[0]);
        return SingleAnswer(order[0]);
      case 'multi':
        final n = size > 2 ? 2 + _rng.nextInt(2) : size;
        final chosen = order.take(n).toSet();
        chosen.forEach(add);
        return MultipleAnswer(chosen);
      case 'erasedThenSingle':
        add(order[1], erased: true);
        add(order[0]);
        _note(label, 'tẩy dở ${_nameOf(part, order[1])}');
        return SingleAnswer(order[0]);
      case 'erasedBlank':
        add(order[0], erased: true);
        _note(label, 'tẩy dở ${_nameOf(part, order[0])}, để trống');
        return const BlankAnswer();
      default:
        return const BlankAnswer();
    }
  }

  /// Ký tự có ô ở cột [column] phần III.
  static List<int> _symbolsAt(int column) => [
    for (final b in fullLayouts.last.shortAnswerBlocks.first.bubbles)
      if (b.column == column) b.symbol,
  ];

  /// Một đáp số viết được, đặt ở một chỗ bất kỳ trên các cột; mỗi cột là một
  /// ký tự hoặc null.
  List<int?> _writable(int minLength) {
    const width = SheetV2.shortAnswerColumns;
    while (true) {
      final length = minLength + _rng.nextInt(width - minLength + 1);
      final start = _rng.nextInt(width - length + 1);
      final columns = List<int?>.filled(width, null);
      for (var c = start; c < start + length; c++) {
        final symbols = _symbolsAt(c);
        // Dấu trừ và dấu phẩy là hai ký tự sau 0–9: tô nhiều hơn ngẫu nhiên
        // đều để có đủ ca.
        final signs = symbols.where((s) => s > 9).toList();
        columns[c] = signs.isNotEmpty && _rng.nextDouble() < 0.3
            ? signs[_rng.nextInt(signs.length)]
            : _rng.nextInt(10);
      }
      final text = [
        for (final s in columns)
          if (s != null) ShortAnswerBubble.symbols[s],
      ].join();
      if (isValidShortAnswer(text)) return columns;
    }
  }

  /// Một câu phần III: đáp số viết được, bỏ trống, hoặc các cách tô không
  /// thành đáp số (tô hai ô một cột, cột trống ở giữa, chuỗi sai).
  List<ExpectedAnswer> shortAnswer(int question) {
    final label = 'III.$question';
    final kind = _weighted(_rng, const [
      ('answer', 0.8),
      ('blank', 0.06),
      ('double', 0.03),
      ('gap', 0.03),
      ('invalid', 0.03),
      ('erasedThenAnswer', 0.03),
      ('erasedColumn', 0.02),
    ]);
    int symbol(String s) => ShortAnswerBubble.symbols.indexOf(s);
    final columns = switch (kind) {
      'blank' => List<int?>.filled(SheetV2.shortAnswerColumns, null),
      'gap' => _writable(3),
      'invalid' => switch (_rng.nextInt(3)) {
        0 => [symbol('-'), null, null, null],
        1 => [null, symbol(','), _rng.nextInt(10), null],
        _ => [_rng.nextInt(10), symbol(','), null, null],
      },
      'erasedColumn' => [..._writable(1).take(3), null],
      _ => _writable(1),
    };
    if (kind == 'erasedColumn' && columns.every((c) => c == null)) {
      columns[0] = _rng.nextInt(10);
    }
    final used = [
      for (final (c, s) in columns.indexed)
        if (s != null) c,
    ];
    if (kind == 'gap') {
      columns[used[1 + _rng.nextInt(used.length - 2)]] = null;
      _note(label, 'cột trống ở giữa');
    }
    final filled = [
      for (final s in columns) {?s},
    ];
    void erase(int column, int s) {
      _add(SheetPart.shortAnswer, question, column, s, label, erased: true);
      _note(label, 'tẩy dở ${ShortAnswerBubble.symbols[s]} cột ${column + 1}');
    }

    int other(int column) {
      final symbols = _symbolsAt(column)..removeWhere(filled[column].contains);
      return symbols[_rng.nextInt(symbols.length)];
    }

    switch (kind) {
      case 'double':
        final c = used[_rng.nextInt(used.length)];
        filled[c].add(other(c));
        _note(label, 'tô hai ô cột ${c + 1}');
      case 'erasedThenAnswer':
        final c = used[_rng.nextInt(used.length)];
        erase(c, other(c));
      case 'erasedColumn':
        final c = SheetV2.shortAnswerColumns - 1;
        erase(c, other(c));
    }
    for (final (c, symbols) in filled.indexed) {
      for (final s in symbols) {
        _add(SheetPart.shortAnswer, question, c, s, label);
      }
    }
    return [for (final symbols in filled) ExpectedAnswer.of(symbols)];
  }
}

/// Điều kiện chụp ngẫu nhiên.
SynthPhoto _photo(math.Random rng) {
  final base = _weighted(rng, const [
    (0.0, 0.7),
    (180.0, 0.1),
    (90.0, 0.1),
    (270.0, 0.1),
  ]);
  final wide = rng.nextDouble() < 0.3;
  return SynthPhoto(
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
