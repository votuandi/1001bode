// Bộ ảnh hồi quy OMR (US-06): định dạng kết quả mong đợi, so sánh, gate và
// script chạy trên thư mục. Ảnh ở đây là ảnh tổng hợp sinh trong thư mục tạm,
// ghi `"source": "synthetic"`; chúng chỉ kiểm script, không bao giờ nằm
// trong test/fixtures/omr/ và không được tính cho gate.

import 'dart:convert';
import 'dart:io';

import 'package:omr/omr.dart';
import 'package:omr/regression.dart';
import 'package:test/test.dart';

import 'support/synthetic_sheet.dart';

const _n = 8;

Map<String, Object?> _sheetJson({
  Map<int, String> answers = const {},
  String? studentId = '0123',
  String variantCode = '101',
  int questionCount = _n,
}) => {
  'id': 'S01',
  'questionCount': questionCount,
  'variantCode': variantCode,
  'studentId': studentId,
  'answers': {for (var q = 1; q <= questionCount; q++) '$q': answers[q] ?? ''},
};

PhotoFixture _fixture(
  Map<int, String> answers, {
  FixtureSource source = FixtureSource.real,
  String name = 'a.jpg',
  String? studentId = '0123',
}) => PhotoFixture(
  name: name,
  source: source,
  conditions: const {},
  sheet: ExpectedSheet.fromJson(
    _sheetJson(answers: answers, studentId: studentId),
    file: 't',
  ),
);

/// Kết quả chấm giả: [read] là câu → (trạng thái, các ô tô rõ, các ô sát
/// ngưỡng).
ScanSuccess _fakeScan(
  Map<int, (MarkStatus, Set<int>, Set<int>)> read, {
  String variantCode = '101',
  VariantCodeSource source = VariantCodeSource.qr,
  DigitFieldReading studentId = const DigitFieldReading(
    status: DigitFieldStatus.complete,
    value: '0123',
    columns: [],
  ),
}) {
  final layout = layoutFor(questionCount: _n);
  final bubbles = <BubbleReading>[];
  final questions = <QuestionReading>[];
  for (var q = 1; q <= _n; q++) {
    final (status, filled, uncertain) =
        read[q] ?? (MarkStatus.blank, <int>{}, <int>{});
    for (final b in layout.bubblesForQuestion(q)) {
      final cls = filled.contains(b.choice)
          ? FillClass.filled
          : uncertain.contains(b.choice)
          ? FillClass.uncertain
          : FillClass.empty;
      bubbles.add(BubbleReading(bubble: b, fill: 0, fillClass: cls));
    }
    questions.add(
      QuestionReading(
        question: q,
        status: status,
        choice: status == MarkStatus.marked ? filled.single : null,
        fills: const [0, 0, 0, 0],
      ),
    );
  }
  const empty = DigitFieldReading(
    status: DigitFieldStatus.empty,
    value: null,
    columns: [],
  );
  return ScanSuccess(
    payload: null,
    variantCode: variantCode,
    variantCodeSource: source,
    layout: layout,
    questions: questions,
    studentId: studentId,
    variantCodeGrid: empty,
    bubbles: bubbles,
    threshold: const FillThreshold(
      threshold: 0.5,
      lowMean: 0.05,
      highMean: 0.9,
      hasMarks: true,
      blankLevel: 0.05,
      blankSpread: 0.01,
    ),
    pxPerMm: 8,
    warpedWidth: 0,
    warpedHeight: 0,
    warpedImage: null,
    elapsedMs: 1,
  );
}

(MarkStatus, Set<int>, Set<int>) _marked(int c) => (MarkStatus.marked, {c}, {});

void main() {
  group('định dạng kết quả mong đợi', () {
    test('đọc trống, một ô, nhiều ô, mơ hồ', () {
      expect(ExpectedAnswer.parse('', file: 't'), isA<BlankAnswer>());
      expect(
        ExpectedAnswer.parse('c', file: 't'),
        isA<SingleAnswer>().having((a) => a.choice, 'choice', 2),
      );
      expect(
        ExpectedAnswer.parse('DA', file: 't'),
        isA<MultipleAnswer>().having((a) => a.code, 'code', 'AD'),
      );
      expect(ExpectedAnswer.parse('?', file: 't'), isA<AmbiguousAnswer>());
    });

    test('từ chối đáp án lạ hoặc lặp', () {
      for (final bad in ['E', 'AA', 'A?']) {
        expect(
          () => ExpectedAnswer.parse(bad, file: 't'),
          throwsA(isA<FixtureFormatException>()),
          reason: bad,
        );
      }
    });

    test('thiếu câu là lỗi, không coi là bỏ trống', () {
      final json = _sheetJson()..['answers'] = {'1': 'A'};
      expect(
        () => ExpectedSheet.fromJson(json, file: 't'),
        throwsA(
          isA<FixtureFormatException>().having(
            (e) => e.message,
            'message',
            contains('câu 2'),
          ),
        ),
      );
    });

    test('ảnh tham chiếu phiếu chung và ghi đè vài câu', () {
      final f = PhotoFixture.fromJson(
        {
          'schema': 1,
          'source': 'real',
          'sheet': 'S01',
          'conditions': {'light': 'HQ'},
          'answersOverride': {'2': 'B'},
        },
        name: 'S01-P1-HQ-THANG-PHANG.jpg',
        file: 'x.json',
        loadSheet: (id) => _sheetJson(answers: {1: 'A', 2: 'C'}),
      );
      expect(f.sheet.answers[1]!.code, 'A');
      expect(f.sheet.answers[2]!.code, 'B');
      expect(f.conditions, {'light': 'HQ'});
    });

    test('bắt buộc ghi nguồn ảnh', () {
      expect(
        () => PhotoFixture.fromJson(
          {'schema': 1, 'sheet': 'S01'},
          name: 'a.jpg',
          file: 'a.json',
          loadSheet: (_) => _sheetJson(),
        ),
        throwsA(isA<FixtureFormatException>()),
      );
    });
  });

  group('so kết quả chấm với mong đợi', () {
    test('đọc đúng mọi câu là phiếu đúng hoàn toàn', () {
      final e = evaluatePhoto(
        _fixture({1: 'A', 2: 'D'}),
        _fakeScan({1: _marked(0), 2: _marked(3)}),
      );
      expect(e.fullyCorrect, isTrue);
      expect(e.bubbles, hasLength(_n * 4));
      expect(e.countBubbles(BubbleOutcome.correct), _n * 4);
      expect(e.silentErrors, 0);
    });

    test('đọc chắc chắn sai đáp án là lỗi im lặng', () {
      final e = evaluatePhoto(_fixture({1: 'A'}), _fakeScan({1: _marked(1)}));
      expect(e.questions.first.outcome, QuestionOutcome.silentError);
      expect(e.silentErrors, 1);
      expect(e.countBubbles(BubbleOutcome.wrong), 2);
    });

    test('tô nhạt bị đọc thành trống là lỗi im lặng', () {
      final e = evaluatePhoto(_fixture({1: 'A'}), _fakeScan({}));
      expect(e.questions.first.outcome, QuestionOutcome.silentError);
      expect(e.countBubbles(BubbleOutcome.wrong), 1);
    });

    test('một ô bị đọc thành nhiều ô là lỗi im lặng', () {
      final e = evaluatePhoto(
        _fixture({1: 'A'}),
        _fakeScan({
          1: (MarkStatus.multiple, {0, 2}, <int>{}),
        }),
      );
      expect(e.questions.first.outcome, QuestionOutcome.silentError);
    });

    test('tô nhiều ô đọc đúng tập ô là đúng', () {
      final e = evaluatePhoto(
        _fixture({1: 'AC'}),
        _fakeScan({
          1: (MarkStatus.multiple, {0, 2}, <int>{}),
        }),
      );
      expect(e.questions.first.outcome, QuestionOutcome.correct);
    });

    test('tô nhiều ô, một ô tô sát ngưỡng: câu đúng, ô đó chưa đúng', () {
      // US-31: câu tô nhiều không có điểm dù ô nào tô; ô sát ngưỡng không
      // đổi kết quả chấm nên không phải lỗi im lặng.
      final e = evaluatePhoto(
        _fixture({1: 'ABD'}),
        _fakeScan({
          1: (MarkStatus.multiple, {0, 1}, {3}),
        }),
      );
      expect(e.questions.first.outcome, QuestionOutcome.correct);
      expect(e.silentErrors, 0);
      expect(e.countBubbles(BubbleOutcome.uncertain), 1);
      expect(e.fullyCorrect, isTrue);
    });

    test('tô nhiều ô, đọc thêm một ô không tô là lỗi im lặng', () {
      final e = evaluatePhoto(
        _fixture({1: 'AB'}),
        _fakeScan({
          1: (MarkStatus.multiple, {0, 1, 2}, <int>{}),
        }),
      );
      expect(e.questions.first.outcome, QuestionOutcome.silentError);
    });

    test('cần xem lại cho câu rõ ràng là chưa đúng nhưng không im lặng', () {
      final e = evaluatePhoto(
        _fixture({1: 'A'}),
        _fakeScan({
          1: (MarkStatus.needsReview, <int>{}, {0}),
        }),
      );
      expect(e.questions.first.outcome, QuestionOutcome.review);
      expect(e.silentErrors, 0);
      expect(e.countBubbles(BubbleOutcome.uncertain), 1);
      expect(e.fullyCorrect, isFalse);
    });

    test('câu cố ý mơ hồ chỉ đúng khi cần xem lại, không tính ô', () {
      final review = evaluatePhoto(
        _fixture({1: '?'}),
        _fakeScan({
          1: (MarkStatus.needsReview, <int>{}, {1}),
        }),
      );
      expect(review.questions.first.outcome, QuestionOutcome.correct);
      expect(review.bubbles, hasLength((_n - 1) * 4));
      final guessed = evaluatePhoto(
        _fixture({1: '?'}),
        _fakeScan({1: _marked(1)}),
      );
      expect(guessed.questions.first.outcome, QuestionOutcome.silentError);
    });

    test('SBD hoặc mã đề sai không cảnh báo là lỗi im lặng', () {
      final e = evaluatePhoto(
        _fixture({}),
        _fakeScan(
          {},
          variantCode: '102',
          studentId: const DigitFieldReading(
            status: DigitFieldStatus.complete,
            value: '0124',
            columns: [],
          ),
        ),
      );
      expect(e.variantCode, FieldOutcome.silentError);
      expect(e.studentId, FieldOutcome.silentError);
      expect(e.silentErrors, 2);
    });

    test('SBD đã tô mà đọc ra trống là lỗi im lặng', () {
      // Bộ chấm không bật "cần xem lại" cho SBD trống, nên phiếu có tô SBD
      // (chì quá nhạt) mà đọc trống là mất SBD không cảnh báo.
      final e = evaluatePhoto(
        _fixture({}),
        _fakeScan(
          {},
          studentId: const DigitFieldReading(
            status: DigitFieldStatus.empty,
            value: null,
            columns: [],
          ),
        ),
      );
      expect(e.studentId, FieldOutcome.silentError);
      expect(e.silentErrors, 1);
    });

    test('SBD không tô và đọc trống là đúng', () {
      final e = evaluatePhoto(
        _fixture({}, studentId: null),
        _fakeScan(
          {},
          studentId: const DigitFieldReading(
            status: DigitFieldStatus.empty,
            value: null,
            columns: [],
          ),
        ),
      );
      expect(e.studentId, FieldOutcome.correct);
      expect(e.silentErrors, 0);
    });

    test('mã đề lấy từ lưới tô tay là cần xem lại', () {
      final e = evaluatePhoto(
        _fixture({}),
        _fakeScan({}, source: VariantCodeSource.grid),
      );
      expect(e.variantCode, FieldOutcome.review);
      expect(e.silentErrors, 0);
    });

    test('ảnh không chấm được tính mọi ô là không đọc đúng', () {
      final e = evaluatePhoto(
        _fixture({1: 'A'}),
        const ScanFailure(
          error: ScanErrorCode.markerNotFound,
          detail: 'x',
          elapsedMs: 1,
        ),
      );
      final report = RegressionReport(photos: [e]);
      expect(report.summary.bubbleRate, 0);
      expect(report.summary.unreadablePhotos, 1);
      expect(report.summary.silentErrors, 0);
    });
  });

  group('gate', () {
    RegressionSummary summary({
      int real = 30,
      int synthetic = 0,
      int bubbles = 10000,
      int correct = 10000,
      int silent = 0,
      int phones = 4,
      int lights = 3,
    }) => RegressionSummary(
      photos: real + synthetic,
      realPhotos: real,
      syntheticPhotos: synthetic,
      unreadablePhotos: 0,
      bubbles: bubbles,
      correctBubbles: correct,
      uncertainBubbles: 0,
      wrongBubbles: bubbles - correct,
      questions: bubbles ~/ 4,
      correctQuestions: 0,
      reviewQuestions: 0,
      silentErrors: silent,
      fullyCorrectPhotos: 0,
      reviewPhotos: 0,
      realPhones: phones,
      realLights: lights,
    );

    test('không bao giờ đạt khi bộ ảnh có ảnh tổng hợp', () {
      final v = judgeGate(GateSpec.gate1, summary(real: 30, synthetic: 1));
      expect(v.status, GateStatus.pending);
      expect(
        judgeGate(GateSpec.gate1, summary(real: 0, synthetic: 30)).status,
        GateStatus.pending,
      );
    });

    test('chưa kết luận khi dưới 30 ảnh thật', () {
      expect(
        judgeGate(GateSpec.gate1, summary(real: 29)).status,
        GateStatus.pending,
      );
    });

    test('Gate 1: đạt ở đúng 98%, không đạt ngay dưới', () {
      expect(
        judgeGate(GateSpec.gate1, summary(correct: 9800)).status,
        GateStatus.passed,
      );
      final v = judgeGate(GateSpec.gate1, summary(correct: 9799));
      expect(v.status, GateStatus.failed);
      expect(v.reason, contains('97,99%'));
    });

    test('Gate 1 và Gate 2 cần 0 lỗi im lặng', () {
      expect(
        judgeGate(GateSpec.gate2, summary(real: 200, silent: 1)).status,
        GateStatus.failed,
      );
      expect(
        judgeGate(GateSpec.gate1, summary(silent: 1)).status,
        GateStatus.failed,
      );
      expect(
        judgeGate(GateSpec.gate1, summary(silent: 0)).status,
        GateStatus.passed,
      );
    });

    test('Gate 2: 200 ảnh thật, 3 điện thoại, 3 kiểu ánh sáng, 99,5%', () {
      expect(
        judgeGate(GateSpec.gate2, summary(real: 200, correct: 9950)).status,
        GateStatus.passed,
      );
      expect(
        judgeGate(GateSpec.gate2, summary(real: 200, correct: 9949)).status,
        GateStatus.failed,
      );
      final few = judgeGate(GateSpec.gate2, summary(real: 199));
      expect(few.status, GateStatus.pending);
      expect(few.reason, contains('199/200'));
      final phones = judgeGate(GateSpec.gate2, summary(real: 200, phones: 2));
      expect(phones.status, GateStatus.pending);
      expect(phones.reason, contains('2/3 điện thoại'));
      expect(
        judgeGate(GateSpec.gate2, summary(real: 200, lights: 2)).status,
        GateStatus.pending,
      );
      // Gate 1 không đòi số máy (kịch bản cho phép chỉ một máy).
      expect(
        judgeGate(GateSpec.gate1, summary(phones: 1, lights: 1)).status,
        GateStatus.passed,
      );
    });

    test('đếm điện thoại và ánh sáng chỉ trên ảnh thật', () {
      PhotoEvaluation photo(String phone, String light, FixtureSource src) {
        final f = PhotoFixture(
          name: '$phone-$light-${src.name}',
          source: src,
          conditions: {'phone': phone, 'light': light},
          sheet: _fixture({}).sheet,
        );
        return evaluatePhoto(f, _fakeScan({}));
      }

      final s = RegressionSummary.of([
        photo('P1', 'HQ', FixtureSource.real),
        photo('P2', 'HQ', FixtureSource.real),
        photo('P3', 'NANG', FixtureSource.synthetic),
      ]);
      expect(s.realPhones, 2);
      expect(s.realLights, 1);
    });

    test('phần trăm cắt, không làm tròn lên', () {
      expect(formatPercent(0.979999), '97,99%');
      expect(formatPercent(1), '100,00%');
    });
  });

  group('script trên thư mục ảnh tổng hợp', () {
    late Directory dir;
    late String reportPath;
    final logs = <String>[];

    setUp(() {
      dir = Directory.systemTemp.createTempSync('omr_regress_');
      reportPath = '${dir.path}/out/report.json';
      logs.clear();
    });
    tearDown(() => dir.deleteSync(recursive: true));

    final layout = layoutFor(questionCount: _n);
    final payload = SheetQrPayload(
      shortId: 'GATE01',
      variantCode: '101',
      questionCount: _n,
    );
    const marked = {1: 0, 2: 1, 3: 2, 4: 3, 6: 0, 7: 2};

    void writePhoto(String stem, Map<String, Object?> json) {
      final page = renderSheet(
        layout: layout,
        qrText: payload.encode(),
        marks: const SheetMarks(answers: marked, studentId: '0123'),
      );
      try {
        File('${dir.path}/$stem.jpg').writeAsBytesSync(photograph(page));
      } finally {
        page.dispose();
      }
      File('${dir.path}/$stem.json').writeAsStringSync(jsonEncode(json));
    }

    Map<String, Object?> photoJson(Map<int, String> answers) => {
      'schema': 1,
      'source': 'synthetic',
      'conditions': {'note': 'ảnh tổng hợp để kiểm script'},
      ..._sheetJson(answers: answers),
    };

    final truth = {for (final e in marked.entries) e.key: 'ABCD'[e.value]};

    RegressRun run({List<String> extra = const []}) => runRegression(
      parseRegressArgs([
        '--fixtures',
        dir.path,
        '--report',
        reportPath,
        ...extra,
      ])!,
      log: logs.add,
    );

    test('bộ ảnh đúng: thoát 0, ghi JSON và HTML, gate chưa kết luận', () {
      writePhoto('syn-1', photoJson(truth));
      final r = run();
      expect(r.exitCode, RegressExit.ok, reason: logs.join('\n'));
      final s = r.report!.summary;
      expect(s.photos, 1);
      expect(s.syntheticPhotos, 1);
      expect(s.bubbleRate, 1);
      expect(s.silentErrors, 0);
      expect(r.report!.gate('gate1').status, GateStatus.pending);
      final json = jsonDecode(
        File(reportPath).readAsStringSync(),
      ) as Map<String, Object?>;
      expect((json['summary']! as Map)['bubbleRate'], 1);
      expect(File('${dir.path}/out/report.html').existsSync(), isTrue);
      expect(logs.join('\n'), contains('Ô đọc đúng:            100,00%'));
    });

    test('mong đợi khác ảnh: báo lỗi im lặng, khoanh ô sai, thoát 1', () {
      writePhoto('syn-1', photoJson({...truth, 1: 'B'}));
      final r = run();
      expect(r.exitCode, RegressExit.regression);
      expect(r.report!.summary.silentErrors, 1);
      final html = File('${dir.path}/out/report.html').readAsStringSync();
      expect(html, contains('syn-1.jpg'));
      expect(html, contains('data:image/jpeg;base64,'));
    });

    test('--require-gate với ảnh tổng hợp không bao giờ đạt', () {
      writePhoto('syn-1', photoJson(truth));
      final r = run(extra: ['--require-gate', 'gate1']);
      expect(r.exitCode, RegressExit.gatePending);
    });

    test('chạy lại so với lần trước', () {
      writePhoto('syn-1', photoJson(truth));
      expect(run().exitCode, RegressExit.ok);
      File('${dir.path}/syn-1.json')
          .writeAsStringSync(jsonEncode(photoJson({...truth, 1: 'B'})));
      final r = run(extra: ['--fail-on-decrease']);
      final c = r.report!.comparison!;
      expect(c.regressed, isTrue);
      expect(c.changedPhotos['syn-1.jpg'], (_n * 4, _n * 4 - 2));
      expect(logs.join('\n'), contains('So với lần trước'));
    });

    test('ảnh thiếu JSON hoặc JSON thiếu ảnh: thoát 2', () {
      writePhoto('syn-1', photoJson(truth));
      File('${dir.path}/syn-1.json').renameSync('${dir.path}/other.json');
      final r = run();
      expect(r.exitCode, RegressExit.badFixtures);
      expect(r.problems, hasLength(2));
    });

    test('hai ảnh cùng tên gốc: báo lỗi, không bỏ ảnh nào, thoát 2', () {
      writePhoto('syn-1', photoJson(truth));
      File('${dir.path}/syn-1.jpg').copySync('${dir.path}/syn-1.png');
      final r = run();
      expect(r.exitCode, RegressExit.badFixtures);
      expect(r.problems, hasLength(1));
      expect(r.problems.single, contains('syn-1.jpg'));
      expect(r.problems.single, contains('syn-1.png'));
    });

    test('thư mục rỗng: thoát 0, báo chưa có ảnh', () {
      final r = run();
      expect(r.exitCode, RegressExit.ok);
      expect(r.report!.summary.bubbleRate, isNull);
      expect(logs.join('\n'), contains('Chưa có ảnh'));
    });

    test('--write-stubs tạo JSON từ tên ảnh theo kịch bản chụp', () {
      Directory('${dir.path}/sheets').createSync();
      File('${dir.path}/sheets/S01.json')
          .writeAsStringSync(jsonEncode(_sheetJson(answers: truth)));
      writePhoto('tmp', {});
      File('${dir.path}/tmp.json').deleteSync();
      File('${dir.path}/tmp.jpg')
          .renameSync('${dir.path}/S01-P1-HQ-THANG-PHANG.jpg');
      final r = run(extra: ['--write-stubs']);
      final stub = jsonDecode(
        File('${dir.path}/S01-P1-HQ-THANG-PHANG.json').readAsStringSync(),
      ) as Map<String, Object?>;
      expect(stub['source'], 'real');
      expect(stub['sheet'], 'S01');
      expect(stub['conditions'], {
        'phone': 'P1',
        'light': 'HQ',
        'angle': 'THANG',
        'paper': 'PHANG',
      });
      // Ảnh tổng hợp dưới nhãn "real" ở đây chỉ để kiểm việc tạo stub.
      expect(r.report!.summary.realPhotos, 1);
    });
  });

  group('bộ tổng hợp và baseline (US-31)', () {
    late Directory dir;
    late Directory synth;
    late String reportPath;
    final logs = <String>[];

    setUp(() async {
      dir = Directory.systemTemp.createTempSync('omr_us31_');
      synth = Directory('${dir.path}/synth')..createSync();
      reportPath = '${dir.path}/out/report.json';
      logs.clear();
      await writeSynthSet(
        SynthOptions(count: 3, outDir: synth.path, jobs: 3),
        log: (_) {},
      );
    });
    tearDown(() => dir.deleteSync(recursive: true));

    RegressOptions options(List<String> extra) => parseRegressArgs([
      '--fixtures',
      dir.path,
      '--report',
      reportPath,
      '--synth',
      synth.path,
      // 3 phiếu tổng hợp có câu cần xem lại: ngưỡng hồi quy 98% không áp ở
      // đây, chỉ kiểm luồng.
      '--min-rate',
      '0.5',
      ...extra,
    ])!;

    test('chấm chung ảnh thật và tổng hợp; gate chỉ tính ảnh thật', () async {
      final r = await runRegressionAsync(options([]), log: logs.add);
      expect(r.exitCode, RegressExit.ok, reason: logs.join('\n'));
      final report = r.report!;
      expect(report.syntheticSummary.photos, 3);
      expect(report.realSummary.photos, 0);
      expect(report.summary.silentErrors, 0);
      expect(report.gate('gate2').status, GateStatus.pending);
      expect(report.gate('gate2').reason, contains('0/200 ảnh thật'));
      final json = jsonDecode(
        File(reportPath).readAsStringSync(),
      ) as Map<String, Object?>;
      expect(
        (json['bySource']! as Map).keys,
        containsAll(['real', 'synthetic']),
      );
      final html = File('${dir.path}/out/report.html').readAsStringSync();
      expect(html, contains('Chỉ lỗi im lặng'));
      expect(html, contains('Lỗi im lặng (0 ảnh)'));
    });

    test('bản async cho cùng kết quả với bản tuần tự', () async {
      final a = await runRegressionAsync(options(['--jobs', '2']), log: (_) {});
      final b = runRegression(options([]), log: (_) {});
      expect(a.report!.summary.toJson(), b.report!.summary.toJson());
    });

    test('ảnh ghi "real" trong bộ tổng hợp: thoát 2', () {
      final json = File('${synth.path}/synth-000001.json');
      json.writeAsStringSync(
        json.readAsStringSync().replaceFirst('"synthetic"', '"real"'),
      );
      final r = runRegression(options([]), log: logs.add);
      expect(r.exitCode, RegressExit.badFixtures);
      expect(logs.join('\n'), contains('phải ghi "source": "synthetic"'));
    });

    test('--all khi chưa sinh bộ tổng hợp: thoát 2, chỉ cách sinh', () {
      final r = runRegression(
        parseRegressArgs([
          '--fixtures',
          dir.path,
          '--report',
          reportPath,
          '--synth',
          '${dir.path}/chua-co',
        ])!,
        log: logs.add,
      );
      expect(r.exitCode, RegressExit.badFixtures);
      expect(logs.join('\n'), contains('omr_synth.dart'));
      expect(parseRegressArgs(['--all'])!.synthDirs, [defaultSynthDir]);
    });

    test('ghi baseline rồi so: đạt; baseline tốt hơn: thoát 1', () {
      final baseline = '${dir.path}/out/baseline.json';
      expect(
        runRegression(
          options(['--write-baseline', baseline]),
          log: logs.add,
        ).exitCode,
        RegressExit.ok,
      );
      expect(
        runRegression(
          options(['--baseline', baseline]),
          log: logs.add,
        ).exitCode,
        RegressExit.ok,
        reason: logs.join('\n'),
      );

      // Giả lập PR làm giảm độ chính xác: baseline đúng hết mọi ô.
      final j = jsonDecode(File(baseline).readAsStringSync()) as Map;
      final summary = (j['summary'] as Map).cast<String, Object?>();
      summary['correctBubbles'] = summary['bubbles'];
      summary['fullyCorrectPhotos'] = summary['photos'];
      summary['reviewPhotos'] = 0;
      File(baseline).writeAsStringSync(jsonEncode(j));
      logs.clear();
      final r = runRegression(options(['--baseline', baseline]), log: logs.add);
      final s = r.report!.syntheticSummary;
      if (s.correctBubbles < s.bubbles) {
        expect(r.exitCode, RegressExit.regression);
        expect(logs.join('\n'), contains('ô đọc đúng giảm'));
      }
    });

    test('baseline của bộ ca khác: thoát 2', () async {
      final baseline = '${dir.path}/out/baseline.json';
      runRegression(options(['--write-baseline', baseline]), log: (_) {});
      await writeSynthSet(
        SynthOptions(count: 2, outDir: synth.path, jobs: 2),
        log: (_) {},
      );
      final r = runRegression(options(['--baseline', baseline]), log: logs.add);
      expect(r.exitCode, RegressExit.badFixtures);
      expect(logs.join('\n'), contains('sinh lại đúng tham số'));
    });
  });

  group('so với baseline', () {
    RegressionSummary s({
      int correct = 990,
      int silent = 0,
      int review = 10,
      int full = 80,
      int unreadable = 0,
    }) => RegressionSummary(
      photos: 100,
      realPhotos: 0,
      syntheticPhotos: 100,
      unreadablePhotos: unreadable,
      bubbles: 1000,
      correctBubbles: correct,
      uncertainBubbles: 1000 - correct,
      wrongBubbles: 0,
      questions: 250,
      correctQuestions: 240,
      reviewQuestions: 10,
      silentErrors: silent,
      fullyCorrectPhotos: full,
      reviewPhotos: review,
    );
    const m = SynthManifest(generator: 1, count: 100, seedStart: 1);
    final base = SynthBaseline(synth: m, summary: s());
    const tol = SynthBaseline.defaultTolerance;

    test('bằng hoặc tốt hơn: đạt', () {
      expect(base.compare(s(), tol), isEmpty);
      expect(
        base.compare(s(correct: 1000, review: 0, full: 100), tol),
        isEmpty,
      );
    });

    test('mỗi chỉ số xấu đi đều làm đỏ', () {
      expect(base.compare(s(correct: 989), tol), hasLength(1));
      expect(base.compare(s(silent: 1), tol), hasLength(1));
      expect(base.compare(s(review: 11), tol), hasLength(1));
      expect(base.compare(s(full: 79), tol), hasLength(1));
      expect(base.compare(s(unreadable: 1), tol), hasLength(1));
    });

    test('đọc lại từ JSON đã ghi', () {
      final again = SynthBaseline.fromJson(
        jsonDecode(base.encode()) as Map<String, Object?>,
      );
      expect(again.matches(m), isTrue);
      expect(again.summary.toJson(), base.summary.toJson());
    });
  });

  group('bộ ảnh test/fixtures/omr và kế hoạch chụp', () {
    const root = '../../test/fixtures/omr';
    final sheetIds = [
      for (final f in Directory('$root/sheets').listSync().whereType<File>())
        if (f.path.endsWith('.json'))
          f.uri.pathSegments.last.replaceAll('.json', ''),
    ]..sort();

    test('mọi phiếu trong sheets/ đọc được và khớp PLAN.md', () {
      expect(sheetIds, hasLength(10));
      final plan = File('$root/sheets/PLAN.md').readAsStringSync();
      for (final id in sheetIds) {
        final json = jsonDecode(
          File('$root/sheets/$id.json').readAsStringSync(),
        ) as Map<String, Object?>;
        final sheet = ExpectedSheet.fromJson(json, file: '$id.json');
        expect(sheet.id, id);
        final section = plan.split('## ').firstWhere((s) => s.startsWith(id));
        expect(
          section,
          contains(
            '$id · ${sheet.questionCount} câu · mã đề '
            '${sheet.variantCode}',
          ),
        );
        for (var q = 1; q <= sheet.questionCount; q++) {
          final code = sheet.answers[q]!.code;
          expect(
            section,
            matches(
              RegExp(
                '(^|[ ·-])$q${RegExp.escape(code.isEmpty ? '—' : code)}( |\$)',
                multiLine: true,
              ),
            ),
            reason: '$id câu $q',
          );
        }
      }
    });

    test('kịch bản chụp: 30 ảnh, tên theo mẫu, mỗi phiếu 3 ảnh', () {
      final readme = File('$root/README.md').readAsStringSync();
      final names = [
        for (final m in RegExp(
          r'`(S\d{2}-[A-Z0-9-]+)\.jpg`',
        ).allMatches(readme))
          m.group(1)!,
      ];
      expect(names, hasLength(30));
      expect(names.toSet(), hasLength(30));
      for (final n in names) {
        final m = photoNamePattern.firstMatch(n);
        expect(m, isNotNull, reason: n);
        expect(sheetIds, contains(m!.group(1)), reason: n);
      }
      for (final id in sheetIds) {
        expect(names.where((n) => n.startsWith('$id-')), hasLength(3));
      }
    });

    test('không có ảnh tổng hợp trong test/fixtures/omr', () {
      for (final f in Directory(root).listSync().whereType<File>()) {
        if (!f.path.endsWith('.json')) continue;
        final json = jsonDecode(f.readAsStringSync()) as Map<String, Object?>;
        expect(json['source'], 'real', reason: f.path);
      }
    });
  });
}
