/// Tổng hợp kết quả bộ ảnh hồi quy, kết luận gate và so với lần chạy trước.
/// Thuần Dart: không đọc ghi tệp.
library;

import 'dart:convert';

import 'evaluate.dart';
import 'fixture.dart';

/// Ngưỡng của một gate (`docs/02-ke-hoach-phat-hanh.md`).
class GateSpec {
  const GateSpec({
    required this.id,
    required this.minBubbleRate,
    required this.minRealPhotos,
    required this.requireZeroSilentErrors,
    this.minPhones = 0,
    this.minLights = 0,
  });

  final String id;
  final double minBubbleRate;
  final int minRealPhotos;
  final bool requireZeroSilentErrors;

  /// Số điện thoại khác nhau tối thiểu (`conditions.phone` của ảnh thật).
  final int minPhones;

  /// Số kiểu ánh sáng khác nhau tối thiểu (`conditions.light` của ảnh thật).
  final int minLights;

  /// Gate 1 (US-06): ≥ 98% ô đọc đúng trên ≥ 30 phiếu thật và 0 lỗi im lặng
  /// (quy tắc "không có lỗi im lặng" áp cho mọi gate).
  static const gate1 = GateSpec(
    id: 'gate1',
    minBubbleRate: 0.98,
    minRealPhotos: 30,
    requireZeroSilentErrors: true,
  );

  /// Gate 2 (US-31): ≥ 99,5% ô đọc đúng và 0 lỗi im lặng trên bộ phiếu
  /// thật: khoảng 200 phiếu, chụp trên 3–4 điện thoại dưới 3 kiểu ánh sáng
  /// (`docs/01-ke-hoach-san-pham.md`, story US-31).
  static const gate2 = GateSpec(
    id: 'gate2',
    minBubbleRate: 0.995,
    minRealPhotos: 200,
    requireZeroSilentErrors: true,
    minPhones: 3,
    minLights: 3,
  );

  static const all = [gate1, gate2];
}

enum GateStatus {
  passed,
  failed,

  /// Chưa kết luận được: thiếu ảnh thật, hoặc bộ ảnh có ảnh tổng hợp.
  pending,
}

class GateVerdict {
  const GateVerdict(this.spec, this.status, this.reason);

  final GateSpec spec;
  final GateStatus status;
  final String reason;

  Map<String, Object?> toJson() => {
    'gate': spec.id,
    'status': status.name,
    'reason': reason,
    'minBubbleRate': spec.minBubbleRate,
    'minRealPhotos': spec.minRealPhotos,
    'requireZeroSilentErrors': spec.requireZeroSilentErrors,
    'minPhones': spec.minPhones,
    'minLights': spec.minLights,
  };
}

/// Số liệu của cả bộ ảnh.
class RegressionSummary {
  const RegressionSummary({
    required this.photos,
    required this.realPhotos,
    required this.syntheticPhotos,
    required this.unreadablePhotos,
    required this.bubbles,
    required this.correctBubbles,
    required this.uncertainBubbles,
    required this.wrongBubbles,
    required this.questions,
    required this.correctQuestions,
    required this.reviewQuestions,
    required this.silentErrors,
    required this.fullyCorrectPhotos,
    required this.reviewPhotos,
    this.realPhones = 0,
    this.realLights = 0,
  });

  factory RegressionSummary.of(List<PhotoEvaluation> photos) {
    int sum(int Function(PhotoEvaluation p) f) =>
        photos.fold(0, (a, p) => a + f(p));
    return RegressionSummary(
      photos: photos.length,
      realPhotos: photos
          .where((p) => p.fixture.source == FixtureSource.real)
          .length,
      syntheticPhotos: photos
          .where((p) => p.fixture.source == FixtureSource.synthetic)
          .length,
      unreadablePhotos: photos.where((p) => p.scanError != null).length,
      bubbles: sum((p) => p.bubbles.length),
      correctBubbles: sum((p) => p.countBubbles(BubbleOutcome.correct)),
      uncertainBubbles: sum((p) => p.countBubbles(BubbleOutcome.uncertain)),
      wrongBubbles: sum((p) => p.countBubbles(BubbleOutcome.wrong)),
      questions: sum((p) => p.questions.length),
      correctQuestions: sum((p) => p.count(QuestionOutcome.correct)),
      reviewQuestions: sum((p) => p.count(QuestionOutcome.review)),
      silentErrors: sum((p) => p.silentErrors),
      fullyCorrectPhotos: photos.where((p) => p.fullyCorrect).length,
      reviewPhotos: photos.where((p) => p.needsTeacherReview).length,
      realPhones: _distinct(photos, 'phone'),
      realLights: _distinct(photos, 'light'),
    );
  }

  factory RegressionSummary.fromJson(Map<String, Object?> j) =>
      RegressionSummary(
        photos: j['photos']! as int,
        realPhotos: j['realPhotos']! as int,
        syntheticPhotos: j['syntheticPhotos']! as int,
        unreadablePhotos: j['unreadablePhotos']! as int,
        bubbles: j['bubbles']! as int,
        correctBubbles: j['correctBubbles']! as int,
        uncertainBubbles: j['uncertainBubbles']! as int,
        wrongBubbles: j['wrongBubbles']! as int,
        questions: j['questions']! as int,
        correctQuestions: j['correctQuestions']! as int,
        reviewQuestions: j['reviewQuestions']! as int,
        silentErrors: j['silentErrors']! as int,
        fullyCorrectPhotos: j['fullyCorrectPhotos']! as int,
        // Báo cáo trước US-31 chưa có số này.
        reviewPhotos: j['reviewPhotos'] as int? ?? 0,
        realPhones: j['realPhones'] as int? ?? 0,
        realLights: j['realLights'] as int? ?? 0,
      );

  final int photos;
  final int realPhotos;
  final int syntheticPhotos;
  final int unreadablePhotos;

  /// Ô đáp án được tính (trừ câu cố ý mơ hồ).
  final int bubbles;
  final int correctBubbles;
  final int uncertainBubbles;
  final int wrongBubbles;
  final int questions;
  final int correctQuestions;

  /// Câu rõ ràng mà bộ chấm báo "cần xem lại".
  final int reviewQuestions;

  /// Câu, SBD, mã đề đọc sai mà không cảnh báo.
  final int silentErrors;
  final int fullyCorrectPhotos;

  /// Phiếu chấm được mà bộ chấm báo "cần xem lại" cho nội dung rõ ràng (câu,
  /// SBD hoặc mã đề): giáo viên phải mở ra sửa. Câu cố ý mơ hồ được báo xem
  /// lại là đúng, không tính. Ảnh không chấm được đếm ở [unreadablePhotos].
  final int reviewPhotos;

  /// Số điện thoại, kiểu ánh sáng khác nhau trong ảnh thật.
  final int realPhones;
  final int realLights;

  /// Tỉ lệ ô đọc đúng; `null` khi chưa có ô nào. Ảnh không chấm được tính
  /// mọi ô là không đọc đúng.
  double? get bubbleRate => bubbles == 0 ? null : correctBubbles / bubbles;

  double? get fullyCorrectRate =>
      photos == 0 ? null : fullyCorrectPhotos / photos;

  /// Tỉ lệ phiếu bị đánh dấu "cần xem lại" ([reviewPhotos] / [photos]).
  double? get reviewPhotoRate => photos == 0 ? null : reviewPhotos / photos;

  Map<String, Object?> toJson() => {
    'photos': photos,
    'realPhotos': realPhotos,
    'syntheticPhotos': syntheticPhotos,
    'unreadablePhotos': unreadablePhotos,
    'bubbles': bubbles,
    'correctBubbles': correctBubbles,
    'uncertainBubbles': uncertainBubbles,
    'wrongBubbles': wrongBubbles,
    'bubbleRate': bubbleRate,
    'questions': questions,
    'correctQuestions': correctQuestions,
    'reviewQuestions': reviewQuestions,
    'silentErrors': silentErrors,
    'fullyCorrectPhotos': fullyCorrectPhotos,
    'fullyCorrectRate': fullyCorrectRate,
    'reviewPhotos': reviewPhotos,
    'reviewPhotoRate': reviewPhotoRate,
    'realPhones': realPhones,
    'realLights': realLights,
  };
}

int _distinct(List<PhotoEvaluation> photos, String key) => {
  for (final p in photos)
    if (p.fixture.source == FixtureSource.real)
      if (p.fixture.conditions[key] case final v? when v.isNotEmpty) v,
}.length;

/// Kết luận gate. Không bao giờ [GateStatus.passed] khi bộ ảnh có ảnh tổng
/// hợp hoặc có ít hơn [GateSpec.minRealPhotos] ảnh thật.
GateVerdict judgeGate(GateSpec spec, RegressionSummary s) {
  if (s.syntheticPhotos > 0) {
    return GateVerdict(
      spec,
      GateStatus.pending,
      'bộ ảnh có ${s.syntheticPhotos} ảnh tổng hợp; gate chỉ tính trên ảnh '
      'chụp thật',
    );
  }
  if (s.realPhotos < spec.minRealPhotos) {
    return GateVerdict(
      spec,
      GateStatus.pending,
      'mới có ${s.realPhotos}/${spec.minRealPhotos} ảnh thật',
    );
  }
  final coverage = [
    if (s.realPhones < spec.minPhones)
      '${s.realPhones}/${spec.minPhones} điện thoại',
    if (s.realLights < spec.minLights)
      '${s.realLights}/${spec.minLights} kiểu ánh sáng',
  ];
  if (coverage.isNotEmpty) {
    return GateVerdict(
      spec,
      GateStatus.pending,
      'ảnh thật mới có ${coverage.join(', ')}',
    );
  }
  final rate = s.bubbleRate ?? 0;
  final failures = [
    if (rate < spec.minBubbleRate)
      'ô đọc đúng ${formatPercent(rate)} < ${formatPercent(spec.minBubbleRate)}',
    if (spec.requireZeroSilentErrors && s.silentErrors > 0)
      '${s.silentErrors} lỗi im lặng',
  ];
  if (failures.isNotEmpty) {
    return GateVerdict(spec, GateStatus.failed, failures.join('; '));
  }
  return GateVerdict(
    spec,
    GateStatus.passed,
    'ô đọc đúng ${formatPercent(rate)} trên ${s.realPhotos} ảnh thật, '
    '${s.silentErrors} lỗi im lặng',
  );
}

/// Phần trăm không làm tròn lên: cắt (không làm tròn) ở 2 chữ số thập phân.
String formatPercent(double r) {
  final hundredths = (r * 10000).floor();
  final whole = hundredths ~/ 100;
  final frac = (hundredths % 100).toString().padLeft(2, '0');
  return '$whole,$frac%';
}

/// So hai lần chạy.
class RunComparison {
  const RunComparison(this.previous, this.current, this.changedPhotos);

  final RegressionSummary previous;
  final RegressionSummary current;

  /// Ảnh → (số ô đúng lần trước, lần này) với ảnh có thay đổi.
  final Map<String, (int, int)> changedPhotos;

  /// Tỉ lệ ô đọc đúng giảm, hoặc lỗi im lặng tăng.
  bool get regressed {
    final before = previous.bubbleRate;
    final now = current.bubbleRate;
    final rateDown = before != null && now != null && now < before;
    return rateDown || current.silentErrors > previous.silentErrors;
  }

  Map<String, Object?> toJson() => {
    'previous': previous.toJson(),
    'regressed': regressed,
    'changedPhotos': {
      for (final e in changedPhotos.entries)
        e.key: {'before': e.value.$1, 'after': e.value.$2},
    },
  };
}

const _maxListedReviewPhotos = 30;

/// Báo cáo một lần chạy.
class RegressionReport {
  RegressionReport({required this.photos, this.previousJson})
    : summary = RegressionSummary.of(photos),
      realSummary = RegressionSummary.of([
        for (final p in photos)
          if (p.fixture.source == FixtureSource.real) p,
      ]),
      syntheticSummary = RegressionSummary.of([
        for (final p in photos)
          if (p.fixture.source == FixtureSource.synthetic) p,
      ]) {
    // Gate chỉ tính trên ảnh chụp thật (US-31: `--all` chấm chung với bộ
    // tổng hợp, ảnh tổng hợp không bao giờ được tính).
    gates = [for (final g in GateSpec.all) judgeGate(g, realSummary)];
    comparison = previousJson == null ? null : _compare(previousJson!);
  }

  final List<PhotoEvaluation> photos;
  final RegressionSummary summary;

  /// Số liệu riêng của ảnh chụp thật: nguồn duy nhất của gate.
  final RegressionSummary realSummary;

  /// Số liệu riêng của ảnh tổng hợp (bộ sinh ca test, US-31).
  final RegressionSummary syntheticSummary;

  /// JSON báo cáo lần trước, nếu có.
  final Map<String, Object?>? previousJson;
  late final List<GateVerdict> gates;
  late final RunComparison? comparison;

  GateVerdict gate(String id) => gates.firstWhere((g) => g.spec.id == id);

  RunComparison _compare(Map<String, Object?> prev) {
    final prevSummary = RegressionSummary.fromJson(
      (prev['summary']! as Map).cast<String, Object?>(),
    );
    final prevPhotos = <String, int>{
      for (final p in (prev['photos']! as List).cast<Map<String, Object?>>())
        p['name']! as String: p['correctBubbles']! as int,
    };
    final changed = <String, (int, int)>{};
    for (final p in photos) {
      final now = p.countBubbles(BubbleOutcome.correct);
      final before = prevPhotos[p.fixture.name];
      if (before != null && before != now) {
        changed[p.fixture.name] = (before, now);
      }
    }
    return RunComparison(prevSummary, summary, changed);
  }

  Map<String, Object?> toJson() => {
    'schema': fixtureSchemaVersion,
    'summary': summary.toJson(),
    'bySource': {
      'real': realSummary.toJson(),
      'synthetic': syntheticSummary.toJson(),
    },
    'gates': [for (final g in gates) g.toJson()],
    'comparison': ?comparison?.toJson(),
    'photos': [
      for (final p in photos)
        {
          'name': p.fixture.name,
          'source': p.fixture.source.name,
          'sheet': p.fixture.sheet.id,
          'conditions': p.fixture.conditions,
          'scanError': p.scanError?.code,
          'elapsedMs': p.elapsedMs,
          'bubbles': p.bubbles.length,
          'correctBubbles': p.countBubbles(BubbleOutcome.correct),
          'uncertainBubbles': p.countBubbles(BubbleOutcome.uncertain),
          'wrongBubbles': p.countBubbles(BubbleOutcome.wrong),
          'reviewQuestions': p.count(QuestionOutcome.review),
          'silentErrors': p.silentErrors,
          'studentId': p.studentId.name,
          'variantCode': p.variantCode.name,
          'fullyCorrect': p.fullyCorrect,
          'needsReview': p.needsTeacherReview,
          'issues': [
            for (final q in p.questions)
              if (q.outcome != QuestionOutcome.correct)
                {
                  'question': q.question,
                  'expected': q.expected.code,
                  'read': q.read,
                  'outcome': q.outcome.name,
                  'note': ?p.fixture.sheet.notes[q.question],
                },
          ],
        },
    ],
  };

  String encodeJson() => const JsonEncoder.withIndent('  ').convert(toJson());

  /// Bảng tóm tắt in ra màn hình.
  String toText() {
    final s = summary;
    final b = StringBuffer();
    String rate(double? r) => r == null ? '—' : formatPercent(r);
    b.writeln('Bộ ảnh hồi quy OMR');
    b.writeln(
      '  Số ảnh:                ${s.photos} '
      '(thật ${s.realPhotos}, tổng hợp ${s.syntheticPhotos}, '
      'không chấm được ${s.unreadablePhotos})',
    );
    void block(RegressionSummary s, String indent) {
      b.writeln(
        '$indent Ô đọc đúng:            ${rate(s.bubbleRate)} '
        '(${s.correctBubbles}/${s.bubbles}; sát ngưỡng ${s.uncertainBubbles}, '
        'sai ${s.wrongBubbles})',
      );
      b.writeln(
        '$indent Phiếu đúng hoàn toàn:  ${rate(s.fullyCorrectRate)} '
        '(${s.fullyCorrectPhotos}/${s.photos})',
      );
      b.writeln(
        '$indent Phiếu cần xem lại:     ${rate(s.reviewPhotoRate)} '
        '(${s.reviewPhotos}/${s.photos})',
      );
      b.writeln('$indent Câu cần xem lại:       ${s.reviewQuestions}');
      b.writeln('$indent Lỗi im lặng:           ${s.silentErrors}');
    }

    block(s, ' ');
    if (s.realPhotos > 0 && s.syntheticPhotos > 0) {
      b.writeln('  Ảnh thật (${s.realPhotos}):');
      block(realSummary, '   ');
      b.writeln('  Ảnh tổng hợp (${s.syntheticPhotos}):');
      block(syntheticSummary, '   ');
    }
    for (final g in gates) {
      b.writeln('  ${g.spec.id}: ${g.status.name} — ${g.reason}');
    }
    final c = comparison;
    if (c != null) {
      String delta(double? before, double? now) {
        if (before == null || now == null) return '—';
        final d = (now - before) * 100;
        final sign = d > 0 ? '+' : (d < 0 ? '−' : '±');
        return '$sign${d.abs().toStringAsFixed(2).replaceAll('.', ',')} điểm';
      }

      b.writeln('So với lần trước:');
      b.writeln(
        '  Ô đọc đúng:            ${rate(c.previous.bubbleRate)} → '
        '${rate(s.bubbleRate)} (${delta(c.previous.bubbleRate, s.bubbleRate)})',
      );
      b.writeln(
        '  Phiếu đúng hoàn toàn:  ${c.previous.fullyCorrectPhotos} → '
        '${s.fullyCorrectPhotos}',
      );
      b.writeln(
        '  Câu cần xem lại:       ${c.previous.reviewQuestions} → '
        '${s.reviewQuestions}',
      );
      b.writeln(
        '  Lỗi im lặng:           ${c.previous.silentErrors} → '
        '${s.silentErrors}',
      );
      for (final e in c.changedPhotos.entries) {
        final (before, now) = e.value;
        b.writeln(
          '  ${now > before ? 'tăng' : 'giảm'} ${e.key}: '
          '$before → $now ô đúng',
        );
      }
    }
    // Ảnh có lỗi im lặng hoặc không chấm được luôn in; ảnh chỉ có câu cần
    // xem lại in tối đa [_maxListedReviewPhotos] dòng (bộ tổng hợp 2.000 ảnh).
    var listedReview = 0;
    var hiddenReview = 0;
    for (final p in photos) {
      if (p.fullyCorrect) continue;
      if (p.silentErrors == 0 && p.scanError == null) {
        if (listedReview >= _maxListedReviewPhotos) {
          hiddenReview++;
          continue;
        }
        listedReview++;
      }
      final parts = [
        if (p.scanError != null) p.scanError!.code,
        if (p.silentErrors > 0) '${p.silentErrors} lỗi im lặng',
        if (p.count(QuestionOutcome.review) > 0)
          '${p.count(QuestionOutcome.review)} câu xem lại',
        if (p.countBubbles(BubbleOutcome.wrong) > 0)
          '${p.countBubbles(BubbleOutcome.wrong)} ô sai',
        if (p.scanError == null && p.studentId != FieldOutcome.correct)
          'SBD ${p.studentId.name}',
        if (p.scanError == null && p.variantCode != FieldOutcome.correct)
          'mã đề ${p.variantCode.name}',
      ];
      b.writeln('  ✗ ${p.fixture.name}: ${parts.join(', ')}');
    }
    if (hiddenReview > 0) {
      b.writeln(
        '  … và $hiddenReview ảnh khác chỉ cần xem lại (xem report.html)',
      );
    }
    return b.toString();
  }
}
