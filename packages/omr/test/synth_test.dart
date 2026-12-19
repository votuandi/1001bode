// Bộ sinh ca test khép vòng (US-31): ca sinh ra có đáp án khớp vết tô, cùng
// seed cho cùng ảnh, và bộ chấm đọc lại không có lỗi im lặng. Ảnh tổng hợp
// chỉ đo hồi quy, không bao giờ tính cho gate.

import 'dart:convert';
import 'dart:io';

import 'package:omr/omr.dart';
import 'package:omr/regression.dart';
import 'package:omr/synth.dart';
import 'package:test/test.dart';

PhotoFixture _fixtureOf(SynthCase c) => PhotoFixture.fromJson(
  jsonDecode(jsonEncode(c.toFixtureJson())) as Map<String, Object?>,
  name: '${c.name}.jpg',
  file: '${c.name}.json',
  loadSheet: (_) => throw StateError('ca tổng hợp ghi trực tiếp nội dung'),
);

void main() {
  group('sinh ca', () {
    test('cùng seed cho cùng ca và cùng ảnh', () {
      final a = generateSynthCase(42);
      final b = generateSynthCase(42);
      expect(jsonEncode(a.toFixtureJson()), jsonEncode(b.toFixtureJson()));
      expect(a.render(), b.render());
      expect(
        jsonEncode(generateSynthCase(43).toFixtureJson()),
        isNot(jsonEncode(a.toFixtureJson())),
      );
    });

    test('JSON đúng định dạng bộ ảnh hồi quy và ghi nguồn tổng hợp', () {
      for (var seed = 1; seed <= 50; seed++) {
        final c = generateSynthCase(seed);
        final f = _fixtureOf(c);
        expect(f.source, FixtureSource.synthetic);
        expect(f.sheet.questionCount, inInclusiveRange(10, 60));
        expect(f.conditions['seed'], '$seed');
        expect(f.conditions['generator'], 'v$synthGeneratorVersion');
      }
    });

    test('đáp án mong đợi khớp vết tô; vết tẩy không tính là tô', () {
      var erased = 0;
      var multi = 0;
      for (var seed = 1; seed <= 300; seed++) {
        final c = generateSynthCase(seed);
        for (var q = 1; q <= c.sheet.questionCount; q++) {
          final marks = c.marks.where((m) => m.question == q);
          final real = {
            for (final m in marks)
              if (!m.erased) m.choice,
          };
          expect(c.sheet.answers[q]!.filled, real, reason: '${c.name} câu $q');
          for (final m in marks) {
            if (m.erased) {
              erased++;
              // Vết tẩy nhạt hơn hẳn mọi loại bút.
              expect(m.gray, greaterThan(SynthPen.light.maxGray + 20));
            } else {
              expect(m.gray, inInclusiveRange(c.pen.minGray, c.pen.maxGray));
            }
          }
          if (real.length > 1) multi++;
        }
      }
      expect(erased, greaterThan(0));
      expect(multi, greaterThan(0));
    });

    test('đủ mọi loại bút, hình dạng vết tô và điều kiện chụp', () {
      final pens = <SynthPen>{};
      final shapes = <SynthShape>{};
      var shadows = 0;
      var blurred = 0;
      var turned = 0;
      for (var seed = 1; seed <= 300; seed++) {
        final c = generateSynthCase(seed);
        pens.add(c.pen);
        shapes.addAll(c.marks.where((m) => !m.erased).map((m) => m.shape));
        if (c.photo.shadow != null) shadows++;
        if (c.photo.blurSigma > 0) blurred++;
        if (c.photo.rotationDeg.abs() > 45) turned++;
      }
      expect(pens, SynthPen.values.toSet());
      expect(shapes, SynthShape.values.toSet());
      expect(shadows, greaterThan(50));
      expect(blurred, greaterThan(50));
      expect(turned, greaterThan(30));
    });
  });

  test('khép vòng: chấm lại ca tổng hợp không có lỗi im lặng', () {
    final evaluations = [
      for (var seed = 1; seed <= 8; seed++)
        () {
          final c = generateSynthCase(seed);
          return evaluatePhoto(_fixtureOf(c), scanImage(c.render()));
        }(),
    ];
    final s = RegressionReport(photos: evaluations).summary;
    expect(s.silentErrors, 0);
    expect(s.unreadablePhotos, 0);
    expect(s.bubbleRate, greaterThan(0.95));
  });

  group('CLI sinh bộ ca', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('omr_synth_'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('ghi ảnh, JSON, manifest; xoá ca cũ', () async {
      File('${dir.path}/synth-999999.jpg').writeAsStringSync('cũ');
      final options = parseSynthArgs([
        '--count',
        '3',
        '--out',
        dir.path,
        '--seed-start',
        '7',
        '--jobs',
        '2',
      ])!;
      final manifest = await writeSynthSet(options, log: (_) {});
      expect(
        manifest,
        const SynthManifest(generator: 1, count: 3, seedStart: 7),
      );
      final names = dir.listSync().map((f) => f.uri.pathSegments.last).toSet();
      expect(names, {
        for (final s in [7, 8, 9]) ...[
          'synth-00000$s.jpg',
          'synth-00000$s.json',
        ],
        synthManifestFile,
      });
      expect(SynthManifest.read(dir.path), manifest);
    });

    test('tham số sai: trả null', () {
      expect(parseSynthArgs(['--count', '0']), isNull);
      expect(parseSynthArgs(['--lạ']), isNull);
    });
  });
}
