import 'dart:async';

import 'package:image_picker/image_picker.dart' show XFile;
import 'package:flutter/foundation.dart';
import 'package:omr/omr.dart';

import '../../domain/student_code_conflicts.dart';
import '../../domain/submission.dart';
import 'live_scan_session.dart';

/// Most pictures graded in one go (US-30-AC1).
const maxGalleryImages = 50;

/// What happened to one picture of the batch.
sealed class GalleryOutcome {
  const GalleryOutcome();
}

final class GalleryPending extends GalleryOutcome {
  const GalleryPending(this.blank);
  final bool blank;
}

/// Graded and saved.
final class GalleryGraded extends GalleryOutcome {
  const GalleryGraded(this.capture);

  final CaptureGraded capture;
}

/// The reader refused the picture with a reason (rule 2: no guessing).
final class GalleryRejected extends GalleryOutcome {
  const GalleryRejected(this.failure);

  final ScanFailure failure;
}

/// The same sheet as the picture just before: not saved again (US-25-AC3).
final class GalleryRepeated extends GalleryOutcome {
  const GalleryRepeated();
}

/// The set has three parts, which are not graded yet (US-62).
final class GalleryUnsupported extends GalleryOutcome {
  const GalleryUnsupported();
}

/// The file could not be opened, or grading failed.
final class GalleryFailed extends GalleryOutcome {
  const GalleryFailed();
}

/// One picture of the batch and, once graded, its outcome.
@immutable
class GalleryItem {
  const GalleryItem(this.file, this.outcome);

  final XFile file;
  final GalleryOutcome outcome;

  bool get succeeded => outcome is GalleryGraded || outcome is GalleryPending;
}

/// What the gallery screen shows.
@immutable
class GalleryGradingView {
  const GalleryGradingView({
    required this.total,
    this.items = const [],
    this.cancelling = false,
    this.finished = false,
    this.conflicts = const [],
    this.dropped = const {},
  });

  /// Pictures to grade (at most [maxGalleryImages]).
  final int total;

  /// Pictures graded so far, in order.
  final List<GalleryItem> items;

  /// "Huỷ" was tapped; the batch stops after the picture in progress.
  final bool cancelling;

  /// Done, or stopped by "Huỷ".
  final bool finished;

  /// Student numbers to ask about, once, at the end (US-30-AC2).
  final List<StudentCodeConflict> conflicts;

  /// Sheets removed by the answer to [conflicts].
  final Set<String> dropped;

  int get done => items.length;
  int get succeeded => items.where((i) => i.succeeded).length;
  int get failed => items.length - succeeded;

  /// Stopped by "Huỷ" before every picture was graded.
  bool get cancelled => finished && done < total;

  GalleryGradingView copyWith({
    List<GalleryItem>? items,
    bool? cancelling,
    bool? finished,
    List<StudentCodeConflict>? conflicts,
    Set<String>? dropped,
  }) => GalleryGradingView(
    total: total,
    items: items ?? this.items,
    cancelling: cancelling ?? this.cancelling,
    finished: finished ?? this.finished,
    conflicts: conflicts ?? this.conflicts,
    dropped: dropped ?? this.dropped,
  );
}

/// Grades pictures from the library one after another through the camera's
/// pipeline (US-30): each picture is read in a background isolate by
/// [scan], then saved by [record] exactly like a camera capture. Sheets
/// whose student number already has a sheet are saved too and gathered;
/// the screen asks once at the end what to keep ([resolveConflicts]).
///
/// Never logs pictures, student numbers or scores (rule 7).
class GalleryGradingSession extends ChangeNotifier {
  GalleryGradingSession({
    required List<XFile> files,
    required this._scan,
    required this._record,
    required this._loadSubmissions,
    required this._deleteSubmissions,
  }) : files = files.take(maxGalleryImages).toList(),
       overLimit = files.length > maxGalleryImages
           ? files.length - maxGalleryImages
           : 0 {
    _view = GalleryGradingView(total: this.files.length);
  }

  /// The pictures this batch grades.
  final List<XFile> files;

  /// Pictures picked beyond [maxGalleryImages], left out.
  final int overLimit;

  final Future<ScanResult> Function(Uint8List image) _scan;
  final Future<CaptureOutcome> Function(ScanSuccess read) _record;
  final Future<List<Submission>> Function() _loadSubmissions;
  final Future<void> Function(Set<String> ids) _deleteSubmissions;

  late GalleryGradingView _view;
  GalleryGradingView get view => _view;
  bool _started = false;
  bool _disposed = false;

  void _emit(GalleryGradingView next) {
    _view = next;
    if (!_disposed) notifyListeners();
  }

  /// Grades every picture, then looks for repeated student numbers. Runs
  /// once; later calls do nothing.
  Future<void> run() async {
    if (_started) return;
    _started = true;
    final batchIds = <String>[];
    for (final file in files) {
      if (_view.cancelling || _disposed) break;
      final outcome = await _grade(file);
      if (outcome == null) break;
      if (outcome is GalleryGraded) {
        batchIds.add(outcome.capture.submission.id);
      }
      _emit(
        _view.copyWith(items: [..._view.items, GalleryItem(file, outcome)]),
      );
    }
    var conflicts = const <StudentCodeConflict>[];
    if (batchIds.isNotEmpty && !_disposed) {
      try {
        conflicts = findStudentCodeConflicts(
          all: await _loadSubmissions(),
          batchIds: batchIds,
        );
      } on Object {
        // Every sheet stays saved; the teacher sees both in the results.
        conflicts = const [];
      }
    }
    _emit(_view.copyWith(finished: true, conflicts: conflicts));
  }

  /// Outcome of [file]; null when "Huỷ" came while it was being read, so
  /// it is not saved.
  Future<GalleryOutcome?> _grade(XFile file) async {
    try {
      final result = await _scan(await file.readAsBytes());
      if (_view.cancelling || _disposed) return null;
      return switch (result) {
        final ScanFailure f => GalleryRejected(f),
        final ScanSuccess s => switch (await _record(s)) {
          final CaptureGraded g => GalleryGraded(g),
          CapturePending(:final blank) => GalleryPending(blank),
          CaptureRepeated() => const GalleryRepeated(),
          CaptureUnsupported() => const GalleryUnsupported(),
          _ => const GalleryFailed(),
        },
      };
    } on Object {
      return const GalleryFailed();
    }
  }

  /// "Huỷ": stops after the picture in progress; sheets already saved stay.
  void cancel() {
    if (_view.finished || _view.cancelling) return;
    _emit(_view.copyWith(cancelling: true));
  }

  /// Applies the teacher's answer to every repeated student number.
  Future<void> resolveConflicts(DuplicateStudentChoice choice) async {
    final drop = submissionsToDrop(_view.conflicts, choice);
    if (drop.isNotEmpty) await _deleteSubmissions(drop);
    _emit(_view.copyWith(conflicts: const [], dropped: drop));
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
