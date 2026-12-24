// Bộ ảnh hồi quy của phiếu 3 phần (US-61): định dạng kết quả mong đợi, so
// từng phần, số liệu và gate riêng của phiếu v2, bộ sinh ca. Mọi ảnh ở đây là
// ảnh TỔNG HỢP trong thư mục tạm; "ảnh thật" là kết quả đọc giả, chỉ kiểm
// cách tính gate.

import 'dart:convert';
import 'dart:io';

import 'package:omr/omr.dart';
import 'package:omr/regression.dart';
import 'package:omr/synth.dart';
import 'package:test/test.dart';

Map<String, Object?> _json({
  List<String> statements = const ['Đ', 'S', '', 'ĐS'],
  List<String> columns = const ['', '0', ',', '5'],
  String answer = 'B',
}) => {
  'questionCount': 3,
  'partCounts': {'multipleChoice': 1, 'trueFalse': 1, 'shortAnswer': 1},
  'variantCode': '101',
  'studentId': '0123',
  'answers': {'1': answer},
  'trueFalse': {'1': statements},
  'shortAnswers': {'1': columns},
  'notes': {'II.1d': 'tô cả hai'},
};

PhotoFixture _fixture({
  List<String> statements = const ['Đ', 'S', '', 'ĐS'],
  List<String> columns = const ['', '0', ',', '5'],
  FixtureSource source = FixtureSource.synthetic,
  Map<String, String> conditions = const {},
}) => PhotoFixture(
  name: 'a.jpg',
  source: source,
  conditions: conditions,
  sheet: ExpectedSheet.fromJson(
    _json(statements: statements, columns: columns),
    file: 't',
  ),
);

const _threshold = FillThreshold(
  threshold: 0.5,
  lowMean: 0.05,
  highMean: 0.9,
  hasMarks: true,
  blankLevel: 0.05,
  blankSpread: 0.01,
);

/// Kết quả đọc giả: [filled] và [uncertain] là tên ô; các ô khác trống.
ScanSuccess _scan(Set<String> filled, {Set<String> uncertain = const {}}) {
  final layout = _fixture().sheet.layout;
  double fill(Bubble b) => filled.contains(b.name)
      ? 0.9
      : uncertain.contains(b.name)
      ? 0.5
      : 0.05;
  final answers = readMarkGroup([
    for (final b in layout.bubblesForQuestion(1)) fill(b),
  ], _threshold);
  return ScanSuccess(
    payload: null,
    variantCode: '101',
    variantCodeSource: VariantCodeSource.qr,
    layout: layout,
    questions: [
      QuestionReading(
        question: 1,
        status: answers.status,
        choice: answers.index,
        fills: const [],
      ),
    ],
    trueFalse: [
      TrueFalseReading(
        question: 1,
        statements: [
          for (var s = 0; s < 4; s++)
            readStatement(s, [
              for (final b in layout.trueFalseBlocks.single.bubbles)
                if (b.statement == s) fill(b),
            ], _threshold),
        ],
      ),
    ],
    shortAnswers: [
      readShortAnswer(1, [
        for (var c = 0; c < 4; c++)
          [
            for (final b in layout.shortAnswerBlocks.single.bubbles)
              if (b.column == c) (b.symbol, fill(b)),
          ],
      ], _threshold),
    ],
    studentId: const DigitFieldReading(
      status: DigitFieldStatus.complete,
      value: '0123',
      columns: [],
    ),
    variantCodeGrid: const DigitFieldReading(
      status: DigitFieldStatus.empty,
      value: null,
      columns: [],
    ),
    bubbles: [
      for (final b in layout.allBubbles)
        BubbleReading(
          bubble: b,
          fill: fill(b),
          fillClass: classifyFill(fill(b), _threshold),
        ),
    ],
    threshold: _threshold,
    pxPerMm: 8,
    warpedWidth: 0,
    warpedHeight: 0,
    warpedImage: null,
    elapsedMs: 1,
  );
}

const _right = {
  'answer.q1.B',
  'trueFalse.q1.a.true',
  'trueFalse.q1.b.false',
  'trueFalse.q1.d.true',
  'trueFalse.q1.d.false',
  'shortAnswer.q1.c1.s0',
  'shortAnswer.q1.c2.s11',
  'shortAnswer.q1.c3.s5',
};

Map<String, QuestionOutcome> _outcomes(PhotoEvaluation e) => {
  for (final q in e.questions) q.label: q.outcome,
};

PhotoFixture _fixtureOf(SynthCase c) => PhotoFixture.fromJson(
  jsonDecode(jsonEncode(c.toFixtureJson())) as Map<String, Object?>,
  name: '${c.name}.jpg',
  file: '${c.name}.json',
  loadSheet: (_) => throw StateError('ca tổng hợp ghi trực tiếp nội dung'),
);

void main() {
  group('định dạng kết quả mong đợi', () {
    test('đọc và ghi lại giống nhau', () {
      final sheet = ExpectedSheet.fromJson(_json(), file: 't');
      expect(sheet.sheetVersion, SheetV2.version);
      expect(sheet.trueFalse.single.last, isA<MultipleAnswer>());
      expect(sheet.shortAnswers.single[2].filled, {11});
      expect(
        jsonDecode(jsonEncode(sheet.toJson())),
        jsonDecode(jsonEncode(_json())),
      );
    });

    test('từ chối ô không có trên phiếu, thiếu ý, thiếu câu, tổng sai', () {
      void bad(Map<String, Object?> json) => expect(
        () => ExpectedSheet.fromJson(json, file: 't'),
        throwsA(isA<FixtureFormatException>()),
        reason: '$json',
      );
      bad(_json(columns: ['', '-', '', ''])); // dấu trừ chỉ ở cột đầu
      bad(_json(columns: [',', '1', '', '']));
      bad(_json(columns: ['1', '2', '']));
      bad(_json(statements: ['Đ', 'S', '']));
      bad(_json(statements: ['Đ', 'S', '', 'A']));
      bad({..._json(), 'trueFalse': <String, Object?>{}});
      bad({..._json(), 'questionCount': 4});
      bad({
        ..._json(),
        'notes': {'1': 'thiếu tên phần'},
      });
      bad({..._json()}..remove('partCounts'));
    });

    test('đáp số đúng theo cùng luật với bộ chấm', () {
      (ShortAnswerStatus, String?) of(List<String> columns) =>
          expectedShortAnswer(
            ExpectedSheet.fromJson(
              _json(columns: columns),
              file: 't',
            ).shortAnswers.single,
          );
      expect(of(['', '0', ',', '5']), (ShortAnswerStatus.complete, '0,5'));
      expect(of(['', '', '', '']), (ShortAnswerStatus.blank, null));
      for (final columns in [
        ['1', '', '2', ''],
        ['1', '23', '', ''],
        ['-', '', '', ''],
        ['1', '?', '', ''],
      ]) {
        expect(of(columns), (ShortAnswerStatus.needsReview, null));
      }
    });
  });

  group('so từng phần', () {
    test('đọc đúng mọi phần', () {
      final e = evaluatePhoto(_fixture(), _scan(_right));
      expect(_outcomes(e), {
        for (final l in ['I.1', 'II.1a', 'II.1b', 'II.1c', 'II.1d', 'III.1'])
          l: QuestionOutcome.correct,
      });
      expect(e.fullyCorrect, isTrue);
      // 4 ô A–D, 8 ô Đúng/Sai, 11 + 11 + 11 + 10 ô phần III.
      expect(e.bubbles, hasLength(4 + 8 + 43));
    });

    test('ý đọc ngược, đáp số đọc khác là lỗi im lặng', () {
      final e = evaluatePhoto(
        _fixture(),
        _scan({
          ..._right.difference({'trueFalse.q1.a.true', 'shortAnswer.q1.c3.s5'}),
          'trueFalse.q1.a.false',
          'shortAnswer.q1.c3.s6',
        }),
      );
      expect(_outcomes(e)['II.1a'], QuestionOutcome.silentError);
      expect(_outcomes(e)['III.1'], QuestionOutcome.silentError);
      expect(e.silentErrors, 2);
    });

    test('ô sát ngưỡng ở câu rõ ràng: cần xem lại, không im lặng', () {
      final e = evaluatePhoto(
        _fixture(),
        _scan(
          _right,
          uncertain: {'trueFalse.q1.a.false', 'shortAnswer.q1.c0.s1'},
        ),
      );
      expect(_outcomes(e)['II.1a'], QuestionOutcome.review);
      expect(_outcomes(e)['III.1'], QuestionOutcome.review);
      expect(e.silentErrors, 0);
    });

    test('phiếu tô hai ô một cột: chỉ "xem lại" là đúng', () {
      final fixture = _fixture(columns: ['', '0', ',', '56']);
      final both = evaluatePhoto(
        fixture,
        _scan({..._right, 'shortAnswer.q1.c3.s6'}),
      );
      expect(_outcomes(both)['III.1'], QuestionOutcome.correct);
      // Bộ chấm bỏ sót ô thứ hai và nhận 0,5 là đoán hộ học sinh.
      final guessed = evaluatePhoto(fixture, _scan(_right));
      expect(_outcomes(guessed)['III.1'], QuestionOutcome.silentError);
    });
  });

  group('số liệu và gate riêng của phiếu v2', () {
    PhotoEvaluation real(int i, {bool wrong = false}) => evaluatePhoto(
      _fixture(
        source: FixtureSource.real,
        conditions: {'phone': 'P${i % 3}', 'light': 'L${i % 3}'},
      ),
      _scan(wrong ? {..._right, 'shortAnswer.q1.c0.s1'} : _right),
    );

    test('ngưỡng của gate2-v2 đúng bằng Gate 2', () {
      const g = GateSpec.gate2;
      final v = GateSpec.gate2V2;
      expect(
        (v.minBubbleRate, v.minRealPhotos, v.minPhones, v.minLights),
        (g.minBubbleRate, g.minRealPhotos, g.minPhones, g.minLights),
      );
      expect(v.requireZeroSilentErrors, isTrue);
      expect(v.sheetVersion, SheetV2.version);
    });

    test('chưa có ảnh thật: nói rõ là chưa đo, gate chưa kết luận', () {
      final report = RegressionReport(
        photos: [evaluatePhoto(_fixture(), _scan(_right))],
      );
      expect(report.toText(), contains('ảnh chụp thật: chưa có ảnh, chưa đo'));
      expect(report.gate('gate2-v2').status, GateStatus.pending);
      expect(report.gate('gate2-v2').reason, contains('0/200 ảnh thật'));
    });

    test('ảnh thật phiếu v2 chỉ tính cho gate2-v2, có số riêng từng phần', () {
      final report = RegressionReport(
        photos: [for (var i = 0; i < 200; i++) real(i)],
      );
      expect(report.gate('gate2-v2').status, GateStatus.passed);
      expect(report.gate('gate1').status, GateStatus.pending);
      expect(report.gate('gate2').status, GateStatus.pending);
      final parts = report.sheet(SheetV2.version, FixtureSource.real).parts;
      expect(parts[SheetPart.trueFalse]!.items, 800);
      expect(parts[SheetPart.shortAnswer]!.bubbles, 200 * 43);
      final json = report.toJson()['bySheet']! as Map;
      expect(
        ((json['v2'] as Map)['real'] as Map)['parts'],
        containsPair('shortAnswer', containsPair('silentErrors', 0)),
      );
    });

    test('một lỗi im lặng ở phần III: gate2-v2 không đạt', () {
      final report = RegressionReport(
        photos: [for (var i = 0; i < 200; i++) real(i, wrong: i == 7)],
      );
      expect(report.gate('gate2-v2').status, GateStatus.failed);
      final parts = report.sheet(SheetV2.version, FixtureSource.real).parts;
      expect(parts[SheetPart.shortAnswer]!.silentErrors, 1);
      expect(parts[SheetPart.trueFalse]!.silentErrors, 0);
      expect(report.toText(), contains('lỗi im lặng 1'));
    });
  });

  group('bộ sinh phiếu 3 phần', () {
    test('cùng seed cho cùng ca và cùng ảnh', () {
      final a = generateThreePartSynthCase(42);
      final b = generateThreePartSynthCase(42);
      expect(jsonEncode(a.toFixtureJson()), jsonEncode(b.toFixtureJson()));
      expect(a.render(), b.render());
      expect(a.name, 'synth-v2-000042');
    });

    test('đáp án khớp vết tô; đủ loại ca của cả ba phần', () {
      final seen = <String, int>{};
      void saw(String what) => seen[what] = (seen[what] ?? 0) + 1;
      for (var seed = 1; seed <= 300; seed++) {
        final c = generateThreePartSynthCase(seed);
        final sheet = _fixtureOf(c).sheet;
        Set<int> marked(SheetPart part, int q, int group) => {
          for (final m in c.marks)
            if (!m.erased &&
                m.part == part &&
                m.question == q &&
                m.group == group)
              m.choice,
        };
        for (final (i, statements) in sheet.trueFalse.indexed) {
          for (final (s, want) in statements.indexed) {
            expect(
              want.filled,
              marked(SheetPart.trueFalse, i + 1, s),
              reason: '${c.name} II.${i + 1} ý $s',
            );
            saw('ý ${want.codeIn(statementSymbols)}');
          }
        }
        for (final (i, columns) in sheet.shortAnswers.indexed) {
          for (final (col, want) in columns.indexed) {
            expect(
              want.filled,
              marked(SheetPart.shortAnswer, i + 1, col),
              reason: '${c.name} III.${i + 1} cột $col',
            );
          }
          final (status, value) = expectedShortAnswer(columns);
          saw(status.name);
          if (value != null && value.contains('-')) saw('dấu trừ');
          if (value != null && value.contains(',')) saw('dấu phẩy');
          if (columns.first is BlankAnswer && value != null) saw('trống đầu');
          if (columns.any((c) => c is MultipleAnswer)) saw('hai ô một cột');
        }
        for (final note in sheet.notes.values) {
          if (note.contains('cột trống ở giữa')) saw('trống giữa');
        }
        if (c.marks.any(
          (m) => m.erased && m.part != SheetPart.multipleChoice,
        )) {
          saw('tẩy');
        }
        if (c.pen == SynthPen.light) saw('tô nhạt');
        if (c.photo.shadow != null) saw('bóng');
        if (c.photo.tiltDeg > 15) saw('nghiêng');
        if (c.marks.any((m) => m.shape == SynthShape.offset)) saw('lệch');
      }
      for (final what in [
        'ý Đ', 'ý S', 'ý ', 'ý ĐS', //
        'complete', 'blank', 'needsReview',
        'dấu trừ', 'dấu phẩy', 'trống đầu', 'trống giữa', 'hai ô một cột',
        'tẩy', 'tô nhạt', 'bóng', 'nghiêng', 'lệch',
      ]) {
        expect(seen[what] ?? 0, greaterThan(10), reason: what);
      }
    });

    test('khép vòng: chấm lại không có lỗi im lặng', () {
      final s = RegressionReport(
        photos: [
          for (var seed = 1; seed <= 6; seed++)
            () {
              final c = generateThreePartSynthCase(seed);
              return evaluatePhoto(_fixtureOf(c), scanImage(c.render()));
            }(),
        ],
      ).summary;
      expect(s.silentErrors, 0);
      expect(s.unreadablePhotos, 0);
      expect(s.bubbleRate, greaterThan(0.95));
    });

    test('bóng đậm trên phiếu tô nhạt không làm ô trống thành ô tô', () {
      // Các seed từng có lỗi im lặng: giấy trong bóng tối như bút chì nhạt.
      for (final c in [
        generateThreePartSynthCase(742),
        generateThreePartSynthCase(749),
        generateSynthCase(13289),
      ]) {
        final e = evaluatePhoto(_fixtureOf(c), scanImage(c.render()));
        expect(e.scanError, isNull, reason: c.name);
        expect(e.silentErrors, 0, reason: c.name);
        expect(e.needsTeacherReview, isTrue, reason: c.name);
      }
    });
  });

  group('CLI', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('omr_us61_'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('sinh, ghi baseline, so lại; một phần xấu đi là đỏ', () async {
      final synth = '${dir.path}/synth';
      final options = parseSynthArgs([
        '--sheet', 'v2', '--count', '3', '--out', synth, //
      ])!;
      final manifest = await writeSynthSet(options, log: (_) {});
      expect(manifest.sheetVersion, SheetV2.version);
      expect(File('$synth/synth-v2-000001.jpg').existsSync(), isTrue);
      expect(SynthManifest.read(synth), manifest);

      final fixtures = Directory('${dir.path}/fixtures')..createSync();
      final baseline = '${dir.path}/baseline.json';
      final logs = <String>[];
      int run(List<String> extra) => runRegression(
        parseRegressArgs([
          '--fixtures', fixtures.path, '--synth', synth, '--min-rate', '0.5', //
          '--report', '${dir.path}/out/report.json', ...extra,
        ])!,
        log: logs.add,
      ).exitCode;
      expect(run(['--write-baseline', baseline]), RegressExit.ok);
      expect(run(['--baseline', baseline]), RegressExit.ok, reason: '$logs');
      expect(
        File('${dir.path}/out/report.html').readAsStringSync(),
        contains('Phiếu 3 phần, ảnh tổng hợp (3)'),
      );

      // Lần trước phần II đọc đúng nhiều hơn: tổng số không đổi vẫn đỏ.
      final j = jsonDecode(File(baseline).readAsStringSync()) as Map;
      final part = ((j['parts'] as Map)['trueFalse'] as Map)
          .cast<String, Object?>();
      part['correctBubbles'] = (part['correctBubbles']! as int) * 2;
      File(baseline).writeAsStringSync(jsonEncode(j));
      logs.clear();
      expect(run(['--baseline', baseline]), RegressExit.regression);
      expect(logs.join('\n'), contains('phần II: ô đọc đúng giảm'));
    });

    test('--sheet', () {
      expect(parseSynthArgs([])!.sheetVersion, SheetV1.version);
      expect(
        parseSynthArgs(['--sheet', 'v2'])!.outDir,
        defaultThreePartSynthDir,
      );
      expect(parseSynthArgs(['--sheet', 'v3']), isNull);
    });
  });
}
