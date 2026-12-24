import 'dart:async';
import 'dart:typed_data';

import 'package:bode1001/domain/student_code_conflicts.dart';
import 'package:bode1001/domain/submission.dart';
import 'package:bode1001/features/grading/gallery_grading_session.dart';
import 'package:bode1001/features/grading/live_scan_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart' show XFile;
import 'package:omr/omr.dart';

import '../../support/scan_results.dart';

/// Picture [i]: its single byte tells the fake reader which picture it is.
XFile _file(int i) => XFile.fromData(Uint8List.fromList([i]), name: '$i.jpg');

const _noMarkers = ScanFailure(
  error: ScanErrorCode.markerNotFound,
  detail: 'test',
  elapsedMs: 1,
  missingMarkerIds: [3],
);

Submission _saved(String id, String? code) => Submission(
  id: id,
  variantId: 'v1',
  studentCode: code,
  rawMarks: const [],
  status: SubmissionStatus.auto,
  scannedAt: DateTime(2026, 12, 19),
);

class _Harness {
  _Harness({
    required int count,
    this.students = const {},
    this.failing = const {},
    this.earlier = const [],
  }) {
    session = GalleryGradingSession(
      files: [for (var i = 0; i < count; i++) _file(i)],
      scan: _scan,
      record: _record,
      loadSubmissions: () async => [...earlier, ...saved],
      deleteSubmissions: (ids) async => deleted.addAll(ids),
    );
  }

  /// Student number read on picture i (default: none read).
  final Map<int, String> students;

  /// Pictures the reader refuses.
  final Set<int> failing;
  final List<Submission> earlier;
  final saved = <Submission>[];
  final deleted = <String>{};
  final scanned = <int>[];

  /// When set, each read waits for it: tests cancel mid-batch.
  Completer<void>? gate;
  late final GalleryGradingSession session;

  Future<ScanResult> _scan(Uint8List bytes) async {
    final i = bytes.single;
    scanned.add(i);
    await gate?.future;
    if (failing.contains(i)) return _noMarkers;
    return fakeScanSuccess(student: students[i], code: '$i');
  }

  Future<CaptureOutcome> _record(ScanSuccess read) async {
    final id = 'p${read.variantCode}';
    saved.add(_saved(id, read.studentId.value));
    return fakeGraded(read: read, id: id);
  }
}

void main() {
  test('grades every picture in order through the pipeline', () async {
    final h = _Harness(count: 3, failing: {1});
    await h.session.run();
    final view = h.session.view;
    expect(h.scanned, [0, 1, 2]);
    expect(view.finished, isTrue);
    expect(view.cancelled, isFalse);
    expect(view.succeeded, 2);
    expect(view.failed, 1);
    final rejected = view.items[1].outcome as GalleryRejected;
    expect(rejected.failure.error, ScanErrorCode.markerNotFound);
    expect(h.saved.map((s) => s.id), ['p0', 'p2']);
  });

  test('takes at most 50 pictures (US-30-AC1)', () async {
    final h = _Harness(count: 53);
    expect(h.session.files, hasLength(maxGalleryImages));
    expect(h.session.overLimit, 3);
    await h.session.run();
    expect(h.scanned, hasLength(50));
    expect(h.session.view.total, 50);
  });

  test('reports progress after each picture', () async {
    final h = _Harness(count: 3);
    final done = <int>[];
    h.session.addListener(() => done.add(h.session.view.done));
    await h.session.run();
    expect(done, containsAllInOrder([1, 2, 3]));
  });

  test(
    '"Huỷ" stops mid-batch and keeps the sheets saved (US-30-AC1)',
    () async {
      final h = _Harness(count: 5)..gate = Completer<void>();
      final running = h.session.run();
      await pumpEventQueue();
      // Picture 0 is being read: cancel, then let it finish.
      h.session.cancel();
      h.gate!.complete();
      await running;
      final view = h.session.view;
      expect(view.finished, isTrue);
      expect(view.cancelled, isTrue);
      expect(h.scanned, [0]);
      // Read after "Huỷ": not saved.
      expect(h.saved, isEmpty);
    },
  );

  test('cancel after some pictures keeps those sheets', () async {
    final h = _Harness(count: 5);
    h.session.addListener(() {
      if (h.session.view.done == 2) h.session.cancel();
    });
    await h.session.run();
    expect(h.saved.map((s) => s.id), ['p0', 'p1']);
    expect(h.session.view.cancelled, isTrue);
  });

  test('US-58 pictures of a "3 phần" set say it is not graded yet', () async {
    final session = GalleryGradingSession(
      files: [_file(0)],
      scan: (_) async => fakeScanSuccess(),
      record: (_) async => const CaptureUnsupported(),
      loadSubmissions: () async => const [],
      deleteSubmissions: (_) async {},
    );
    await session.run();
    expect(session.view.items.single.outcome, isA<GalleryUnsupported>());
    expect(session.view.succeeded, 0);
  });

  test('a grading error fails one picture, not the batch', () async {
    final session = GalleryGradingSession(
      files: [_file(0), _file(1)],
      scan: (bytes) async =>
          bytes.single == 0 ? throw StateError('x') : fakeScanSuccess(),
      record: (read) async => fakeGraded(read: read),
      loadSubmissions: () async => const [],
      deleteSubmissions: (_) async {},
    );
    await session.run();
    expect(session.view.items.first.outcome, isA<GalleryFailed>());
    expect(session.view.succeeded, 1);
  });

  group('repeated student numbers (US-30-AC2)', () {
    test('are gathered and asked once at the end', () async {
      final h = _Harness(
        count: 4,
        students: {0: '012345', 1: '000002', 2: '012345', 3: '000009'},
        earlier: [_saved('old', '000009')],
      );
      await h.session.run();
      final conflicts = h.session.view.conflicts;
      expect([for (final c in conflicts) c.studentCode], ['012345', '000009']);
      expect(h.deleted, isEmpty);
    });

    test('are not asked before the batch ends', () async {
      final h = _Harness(count: 2, students: {0: '1', 1: '1'});
      final seen = <int>[];
      h.session.addListener(() {
        if (!h.session.view.finished) {
          seen.add(h.session.view.conflicts.length);
        }
      });
      await h.session.run();
      expect(seen, everyElement(0));
      expect(h.session.view.conflicts, hasLength(1));
    });

    test('"Thay bằng bài mới" deletes the older sheets', () async {
      final h = _Harness(
        count: 1,
        students: {0: '012345'},
        earlier: [_saved('old', '012345')],
      );
      await h.session.run();
      await h.session.resolveConflicts(DuplicateStudentChoice.replaceWithNew);
      expect(h.deleted, {'old'});
      expect(h.session.view.conflicts, isEmpty);
      expect(h.session.view.dropped, {'old'});
    });

    test('"Giữ bài cũ" deletes the new sheets', () async {
      final h = _Harness(
        count: 1,
        students: {0: '012345'},
        earlier: [_saved('old', '012345')],
      );
      await h.session.run();
      await h.session.resolveConflicts(DuplicateStudentChoice.keepOld);
      expect(h.deleted, {'p0'});
    });

    test('"Lưu cả hai" deletes nothing', () async {
      final h = _Harness(
        count: 1,
        students: {0: '012345'},
        earlier: [_saved('old', '012345')],
      );
      await h.session.run();
      await h.session.resolveConflicts(DuplicateStudentChoice.keepBoth);
      expect(h.deleted, isEmpty);
      expect(h.session.view.conflicts, isEmpty);
    });

    test('a cancelled batch still asks about what it saved', () async {
      final h = _Harness(
        count: 4,
        students: {0: '000001', 1: '000001', 2: '7', 3: '7'},
      );
      h.session.addListener(() {
        if (h.session.view.done == 2) h.session.cancel();
      });
      await h.session.run();
      expect(
        [for (final c in h.session.view.conflicts) c.studentCode],
        ['000001'],
      );
    });
  });
}
