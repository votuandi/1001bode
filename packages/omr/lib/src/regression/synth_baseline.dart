/// Baseline của bộ tổng hợp (US-31): CI sinh lại cùng bộ ca (cùng phiên bản
/// bộ sinh, số ca, seed đầu) rồi so số liệu với baseline đã commit; PR làm
/// giảm độ chính xác thì CI đỏ.
library;

import 'dart:convert';
import 'dart:io';

import '../sheet_layout/sheet_constants.dart';
import '../sheet_layout/sheet_layout.dart';
import 'report.dart';

/// Tên tệp mô tả bộ tổng hợp trong thư mục sinh ra (không phải `.json` để
/// không bị ghép nhầm với ảnh).
const synthManifestFile = 'omr_synth.manifest';

/// Bộ ca đã sinh: phiên bản bộ sinh, số ca, seed đầu.
class SynthManifest {
  const SynthManifest({
    required this.generator,
    required this.count,
    required this.seedStart,
    this.sheetVersion = SheetV1.version,
  });

  factory SynthManifest.fromJson(Map<String, Object?> j) => SynthManifest(
    generator: j['generator']! as int,
    count: j['count']! as int,
    seedStart: j['seedStart']! as int,
    sheetVersion: j['sheetVersion'] as int? ?? SheetV1.version,
  );

  /// Đọc manifest trong [dir]; `null` khi thiếu hoặc hỏng.
  static SynthManifest? read(String dir) {
    final f = File('$dir/$synthManifestFile');
    if (!f.existsSync()) return null;
    try {
      return SynthManifest.fromJson(
        (jsonDecode(f.readAsStringSync()) as Map).cast<String, Object?>(),
      );
    } on Object {
      return null;
    }
  }

  final int generator;
  final int count;
  final int seedStart;

  /// Loại phiếu của bộ ca; không ghi trong JSON khi là phiếu v1.
  final int sheetVersion;

  void write(String dir) =>
      File('$dir/$synthManifestFile')
          .writeAsStringSync('${jsonEncode(toJson())}\n');

  Map<String, Object?> toJson() => {
    'generator': generator,
    'count': count,
    'seedStart': seedStart,
    if (sheetVersion != SheetV1.version) 'sheetVersion': sheetVersion,
  };

  @override
  bool operator ==(Object other) =>
      other is SynthManifest &&
      other.generator == generator &&
      other.count == count &&
      other.seedStart == seedStart &&
      other.sheetVersion == sheetVersion;

  @override
  int get hashCode => Object.hash(generator, count, seedStart, sheetVersion);

  @override
  String toString() =>
      'bộ sinh v$generator${sheetVersion == SheetV1.version ? '' : ' của phiếu v$sheetVersion'}, '
      '$count ca từ seed $seedStart';
}

/// Mức giảm cho phép so với baseline. Bộ ca sinh lại giống hệt từng bit trên
/// cùng bản OpenCV; dung sai nhỏ chỉ để chịu khác biệt dấu phẩy động giữa
/// các CPU (vài ô sát ngưỡng đổi phía).
class SynthTolerance {
  const SynthTolerance({required this.bubbleRate, required this.photoRate});

  /// Tỉ lệ ô đọc đúng được giảm tối đa (tuyệt đối, 0,0005 = 0,05 điểm %).
  final double bubbleRate;

  /// Tỉ lệ phiếu (đúng hoàn toàn, cần xem lại, không chấm được) được xấu đi
  /// tối đa (tuyệt đối).
  final double photoRate;

  SynthTolerance withBubbleRate(double v) =>
      SynthTolerance(bubbleRate: v, photoRate: photoRate);
}

class SynthBaseline {
  const SynthBaseline({
    required this.synth,
    required this.summary,
    this.parts = const {},
  });

  factory SynthBaseline.fromJson(Map<String, Object?> j) => SynthBaseline(
    synth: SynthManifest.fromJson((j['synth']! as Map).cast<String, Object?>()),
    summary: RegressionSummary.fromJson(
      (j['summary']! as Map).cast<String, Object?>(),
    ),
    parts: {
      if (j['parts'] case final Map<String, Object?> parts)
        for (final part in SheetPart.values)
          part: PartSummary.fromJson(
            (parts[part.name]! as Map).cast<String, Object?>(),
          ),
    },
  );

  static const defaultTolerance = SynthTolerance(
    bubbleRate: 0.0005,
    photoRate: 0.005,
  );

  final SynthManifest synth;
  final RegressionSummary summary;

  /// Số liệu từng phần của phiếu 3 phần; rỗng ở phiếu v1.
  final Map<SheetPart, PartSummary> parts;

  bool matches(SynthManifest m) => m == synth;

  /// Các chỉ số xấu đi quá [tol] so với baseline; rỗng là đạt. Từng phần
  /// trong [parts] cũng phải giữ tỉ lệ của mình: phần II chỉ có ít ô, xấu đi
  /// sẽ chìm trong số liệu cả phiếu.
  List<String> compare(
    RegressionSummary now,
    SynthTolerance tol, {
    Map<SheetPart, PartSummary> parts = const {},
  }) {
    final b = summary;
    double rate(int n, int d) => d == 0 ? 0 : n / d;
    final out = <String>[];
    final before = b.bubbleRate ?? 0;
    final after = now.bubbleRate ?? 0;
    if (after < before - tol.bubbleRate) {
      out.add(
        'ô đọc đúng giảm ${formatPercent(before)} → ${formatPercent(after)}',
      );
    }
    if (now.silentErrors > b.silentErrors) {
      out.add('lỗi im lặng tăng ${b.silentErrors} → ${now.silentErrors}');
    }
    final fcBefore = rate(b.fullyCorrectPhotos, b.photos);
    final fcAfter = rate(now.fullyCorrectPhotos, now.photos);
    if (fcAfter < fcBefore - tol.photoRate) {
      out.add(
        'phiếu đúng hoàn toàn giảm ${formatPercent(fcBefore)} → '
        '${formatPercent(fcAfter)}',
      );
    }
    final rvBefore = rate(b.reviewPhotos, b.photos);
    final rvAfter = rate(now.reviewPhotos, now.photos);
    if (rvAfter > rvBefore + tol.photoRate) {
      out.add(
        'phiếu cần xem lại tăng ${formatPercent(rvBefore)} → '
        '${formatPercent(rvAfter)}',
      );
    }
    final urBefore = rate(b.unreadablePhotos, b.photos);
    final urAfter = rate(now.unreadablePhotos, now.photos);
    if (urAfter > urBefore + tol.photoRate) {
      out.add(
        'ảnh không chấm được tăng ${b.unreadablePhotos} → '
        '${now.unreadablePhotos}',
      );
    }
    for (final MapEntry(key: part, value: was) in this.parts.entries) {
      final name = 'phần ${part.numeral}';
      final got = parts[part];
      if (got == null) {
        out.add('$name: không có số liệu');
        continue;
      }
      for (final (what, before, after, allowed) in [
        ('ô đọc đúng', was.bubbleRate, got.bubbleRate, tol.bubbleRate),
        ('câu đọc đúng', was.itemRate, got.itemRate, tol.photoRate),
      ]) {
        if ((after ?? 0) < (before ?? 0) - allowed) {
          out.add(
            '$name: $what giảm ${formatPercent(before ?? 0)} → '
            '${formatPercent(after ?? 0)}',
          );
        }
      }
    }
    return out;
  }

  /// Dòng so sánh in ra màn hình.
  List<String> describe(
    RegressionSummary now, {
    Map<SheetPart, PartSummary> parts = const {},
  }) {
    String r(double? v) => v == null ? '—' : formatPercent(v);
    final b = summary;
    return [
      'Ô đọc đúng:           ${r(b.bubbleRate)} → ${r(now.bubbleRate)}',
      'Phiếu đúng hoàn toàn: ${r(b.fullyCorrectRate)} → '
          '${r(now.fullyCorrectRate)}',
      'Phiếu cần xem lại:    ${r(b.reviewPhotoRate)} → '
          '${r(now.reviewPhotoRate)}',
      'Không chấm được:      ${b.unreadablePhotos} → ${now.unreadablePhotos}',
      'Lỗi im lặng:          ${b.silentErrors} → ${now.silentErrors}',
      for (final MapEntry(key: part, value: was) in this.parts.entries)
        'Phần ${part.numeral}, ô đọc đúng: ${r(was.bubbleRate)} → '
            '${r(parts[part]?.bubbleRate)}',
    ];
  }

  String encode() {
    final json = {
      'schema': 1,
      'note':
          'Baseline bộ tổng hợp OMR (${parts.isEmpty ? 'US-31' : 'US-61, phiếu 3 phần'}). '
          'Không phải số đo gate: gate chỉ tính trên ảnh chụp thật. Cập nhật '
          'bằng --write-baseline khi PR cải thiện bộ chấm hoặc đổi bộ sinh.',
      'synth': synth.toJson(),
      'summary': summary.toJson(),
      if (parts.isNotEmpty)
        'parts': {for (final e in parts.entries) e.key.name: e.value.toJson()},
    };
    return '${const JsonEncoder.withIndent('  ').convert(json)}\n';
  }
}
