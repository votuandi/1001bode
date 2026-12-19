import 'dart:io';

import 'package:bode1001/core/diagnostics/tech_log.dart';
import 'package:bode1001/core/vision/sheet_scan_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:omr/omr.dart';

import '../../support/scan_results.dart';

/// Strings of the teacher's data that must never reach the log (rule 7).
const _secrets = ['012345', '8,25', 'Thủ đô của Việt Nam', 'Nguyễn Văn A'];

void main() {
  late Directory dir;
  late DateTime now;
  late TechLog log;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('bode_tech_log');
    now = DateTime.utc(2026, 12, 19, 8);
    log = TechLog(directory: () async => dir, clock: () => now);
  });
  tearDown(() => dir.delete(recursive: true));

  group('US-35 local technical log', () {
    test('a scan writes its outcome, error code and time only', () async {
      await log.recordScan(
        const ScanFailure(
          error: ScanErrorCode.wrongExamSet,
          detail: 'QR of set ABCDEF, SBD 012345, score 8,25',
          foreignShortId: 'ABCDEF',
          elapsedMs: 812,
        ),
      );
      await log.recordScan(fakeScanSuccess());
      await log.recordScan(fakeScanSuccess(student: null));

      expect(await log.entries(), [
        '2026-12-19T08:00:00.000Z scan result=failure code=WRONG_EXAM_SET '
            'ms=812',
        '2026-12-19T08:00:00.000Z scan result=ok ms=1',
        '2026-12-19T08:00:00.000Z scan result=review '
            'reasons=studentIdUnreadable ms=1',
      ]);
    });

    test('US-35-AC2 an error is logged by type, never by message', () async {
      await log.recordError(
        StateError('Câu "Thủ đô của Việt Nam" của Nguyễn Văn A: 8,25'),
        source: ErrorSource.flutter,
      );
      final [line] = await log.entries();
      expect(line, endsWith('error source=flutter type=StateError'));
      final file = File('${dir.path}/${TechLog.fileName}');
      final text = await file.readAsString();
      for (final secret in _secrets) {
        expect(text, isNot(contains(secret)));
      }
    });

    test('keeps only the last 7 days', () async {
      await log.recordError(StateError('x'), source: ErrorSource.platform);
      now = now.add(const Duration(days: 6));
      await log.recordError(StateError('x'), source: ErrorSource.scan);
      now = now.add(const Duration(days: 2));

      final entries = await log.entries();
      expect(entries, hasLength(1));
      expect(entries.single, startsWith('2026-12-25T08'));
    });

    test('log.txt starts with the header, then the entries', () async {
      await log.recordScan(fakeScanSuccess());
      final out = await Directory.systemTemp.createTemp('bode_log_out');
      addTearDown(() => out.delete(recursive: true));

      final file = await log.export(
        header: ['1001 bode 1.2.3', 'device: Pixel 8 · Android 15 (SDK 35)'],
        directory: out,
      );

      expect(file.path, endsWith('log.txt'));
      expect(await file.readAsLines(), [
        '1001 bode 1.2.3',
        'device: Pixel 8 · Android 15 (SDK 35)',
        '',
        '2026-12-19T08:00:00.000Z scan result=ok ms=1',
      ]);
    });

    test('grading notes each scan and still returns its result', () async {
      final result = fakeScanSuccess();
      expect(await scanLogged(log, () async => result), same(result));
      await expectLater(
        scanLogged(log, () async => throw StateError('isolate died')),
        throwsStateError,
      );
      final entries = await log.entries();
      expect(entries.first, endsWith('scan result=ok ms=1'));
      expect(entries.last, endsWith('error source=scan type=StateError'));
    });

    test('a log that cannot be written does not change the scan', () async {
      final broken = TechLog(
        directory: () async => Directory('${dir.path}/missing/deeper'),
      );
      final result = fakeScanSuccess();
      expect(await scanLogged(broken, () async => result), same(result));
    });
  });
}
