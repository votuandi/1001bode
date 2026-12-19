import 'dart:async';

import 'package:bode1001/core/diagnostics/release_logging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Lines that reach `print` (the console, logcat) while [body] runs.
Future<List<String>> _printed(void Function() body) async {
  final lines = <String>[];
  await runZoned(
    () async {
      body();
      // debugPrint is throttled: let the queue drain.
      await Future<void>.delayed(const Duration(milliseconds: 50));
    },
    zoneSpecification: ZoneSpecification(
      print: (self, parent, zone, line) => lines.add(line),
    ),
  );
  return lines;
}

void main() {
  tearDown(() => debugPrint = debugPrintThrottled);

  group('US-36-AC2 release build has no debug log', () {
    test('debugPrint writes nothing in a release build', () async {
      silenceDebugLogs(release: true);

      expect(await _printed(() => debugPrint('scan camera: 12 ms')), isEmpty);
    });

    test('debug builds keep debugPrint', () async {
      silenceDebugLogs(release: false);

      expect(await _printed(() => debugPrint('scan camera: 12 ms')), [
        'scan camera: 12 ms',
      ]);
    });
  });
}
