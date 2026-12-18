import 'dart:async';

import 'package:bode1001/features/question_editor/autosaver.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('US-11-AC2: autosave', () {
    testWidgets('saves 500 ms after the last change', (tester) async {
      var saves = 0;
      final saver = Autosaver(save: () async => saves++);
      addTearDown(saver.dispose);

      saver.schedule();
      await tester.pump(const Duration(milliseconds: 300));
      saver.schedule();
      await tester.pump(const Duration(milliseconds: 400));
      expect(saves, 0, reason: 'typing again restarts the countdown');
      await tester.pump(const Duration(milliseconds: 100));
      expect(saves, 1);
      expect(saver.isDirty, isFalse);
    });

    testWidgets('flush saves at once and only when something changed', (
      tester,
    ) async {
      var saves = 0;
      final saver = Autosaver(save: () async => saves++);
      addTearDown(saver.dispose);

      await saver.flush();
      expect(saves, 0);
      saver.schedule();
      await saver.flush();
      expect(saves, 1);
      await tester.pump(const Duration(seconds: 1));
      expect(saves, 1, reason: 'the pending timer was cancelled');
    });

    testWidgets('saves run one after another', (tester) async {
      final first = Completer<void>();
      final log = <String>[];
      var call = 0;
      final saver = Autosaver(
        save: () async {
          final n = ++call;
          log.add('start $n');
          if (n == 1) await first.future;
          log.add('end $n');
        },
      );
      addTearDown(saver.dispose);

      saver.schedule();
      unawaited(saver.flush());
      saver.schedule();
      final second = saver.flush();
      await tester.pump();
      expect(log, ['start 1']);
      first.complete();
      await second;
      expect(log, ['start 1', 'end 1', 'start 2', 'end 2']);
    });

    testWidgets('a failed save stays dirty and reports the error', (
      tester,
    ) async {
      Object? reported;
      var fail = true;
      var saved = 0;
      final saver = Autosaver(
        save: () async {
          if (fail) throw StateError('disk full');
          saved++;
        },
        onError: (e) => reported = e,
      );
      addTearDown(saver.dispose);

      saver.schedule();
      await saver.flush();
      expect(reported, isA<StateError>());
      expect(saver.isDirty, isTrue);
      fail = false;
      await saver.flush();
      expect(saved, 1);
    });
  });
}
