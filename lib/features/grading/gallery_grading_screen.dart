import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:omr/omr.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../core/vision/sheet_scan_service.dart';
import '../../data/providers.dart';
import '../../data/repositories/submission_repository.dart';
import '../../data/submission_images.dart';
import '../../domain/scoring.dart';
import '../../domain/student_code_conflicts.dart';
import '../../domain/submission.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_button.dart';
import '../../ui/app_top_bar.dart';
import 'gallery_grading_session.dart';
import 'grading_camera_screen.dart';
import 'scan_target.dart';
import 'submission_recorder.dart';

/// Opens the system photo picker for several pictures (tests override it).
typedef PickSheetImages = Future<List<XFile>> Function();

/// The system photo picker: no permission on Android 13+ and iOS, nothing
/// leaves the phone. Full resolution, so the reader sees every bubble.
final pickSheetImagesProvider = Provider<PickSheetImages>(
  (ref) =>
      () => ImagePicker().pickMultiImage(
        limit: maxGalleryImages,
        requestFullMetadata: false,
      ),
);

/// Sheets of an exam set as the gallery batch needs them (tests override
/// it: Drift I/O hangs on a widget test's fake clock).
class GalleryBatchStore {
  const GalleryBatchStore(this._submissions, this._images);

  final SubmissionRepository _submissions;
  final SubmissionImageStore _images;

  /// Every sheet of [examSetId].
  Future<List<Submission>> load(String examSetId) =>
      _submissions.watchForExamSet(examSetId).first;

  /// Deletes the sheets [ids] and their pictures.
  Future<void> delete(Set<String> ids) async {
    for (final id in ids) {
      final gone = await _submissions.deleteSubmission(id);
      final path = gone?.imagePath;
      if (path != null) await _images.delete(path);
    }
  }
}

final galleryBatchStoreProvider = Provider<GalleryBatchStore>(
  (ref) => GalleryBatchStore(
    ref.watch(submissionRepositoryProvider),
    ref.watch(submissionImageStoreProvider),
  ),
);

/// Lets the teacher pick sheet pictures, then grades them for
/// [examSetId] (US-30). Completes when the grading screen closes; does
/// nothing when no picture was picked. [beforeOpen] runs right before the
/// grading screen opens (the camera gives its camera back).
Future<void> gradeFromGallery(
  BuildContext context,
  WidgetRef ref,
  String examSetId, {
  Future<void> Function()? beforeOpen,
}) async {
  final List<XFile> files;
  try {
    files = await ref.read(pickSheetImagesProvider)();
  } on PlatformException {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.galleryPickFailed),
        ),
      );
    }
    return;
  }
  if (files.isEmpty || !context.mounted) return;
  await beforeOpen?.call();
  if (!context.mounted) return;
  await context.push(AppRoutes.galleryGrading(examSetId), extra: files);
}

/// Grading pictures from the library (US-30): progress "Đang chấm 6/15"
/// with "Huỷ", then "13 thành công · 2 lỗi" with one row per picture.
/// A failed row opens the picture and the reason. Repeated student numbers
/// are asked once at the end (US-30-AC2).
class GalleryGradingScreen extends ConsumerStatefulWidget {
  const GalleryGradingScreen({
    super.key,
    required this.examSetId,
    required this.files,
  });

  final String examSetId;
  final List<XFile> files;

  @override
  ConsumerState<GalleryGradingScreen> createState() =>
      _GalleryGradingScreenState();
}

class _GalleryGradingScreenState extends ConsumerState<GalleryGradingScreen> {
  late final GalleryGradingSession _session;
  bool _asked = false;

  @override
  void initState() {
    super.initState();
    final examSetId = widget.examSetId;
    final scanner = ref.read(examSetScannerProvider);
    final loadTarget = ref.read(scanTargetLoaderProvider);
    final record = ref.read(recordSheetProvider);
    final store = ref.read(galleryBatchStoreProvider);
    _session = GalleryGradingSession(
      files: widget.files,
      // The exam set is loaded again per picture, like the camera does.
      scan: (image) async => scanner(await loadTarget(examSetId), image),
      record: (read) => record(examSetId, read),
      loadSubmissions: () => store.load(examSetId),
      deleteSubmissions: store.delete,
    )..addListener(_onChange);
    if (widget.files.isEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.pop();
      });
    } else {
      unawaited(_session.run());
    }
  }

  @override
  void dispose() {
    _session
      ..removeListener(_onChange)
      ..dispose();
    super.dispose();
  }

  void _onChange() {
    final view = _session.view;
    if (view.finished && view.conflicts.isNotEmpty && !_asked) {
      _asked = true;
      unawaited(_askDuplicates(view.conflicts));
    }
  }

  Future<void> _askDuplicates(List<StudentCodeConflict> conflicts) async {
    final choice = await showDialog<DuplicateStudentChoice>(
      context: context,
      barrierDismissible: false,
      builder: (context) => DuplicateStudentsDialog(conflicts: conflicts),
    );
    await _session.resolveConflicts(choice ?? DuplicateStudentChoice.keepBoth);
  }

  void _onBack() {
    if (_session.view.finished) {
      context.pop();
    } else {
      _session.cancel();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ListenableBuilder(
      listenable: _session,
      builder: (context, _) {
        final view = _session.view;
        return PopScope(
          canPop: view.finished,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) _onBack();
          },
          child: Scaffold(
            appBar: buildAppBar(context, title: l10n.galleryTitle),
            body: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Header(view: view, overLimit: _session.overLimit),
                  const Divider(height: 1),
                  Expanded(child: _ItemList(view: view)),
                  _BottomBar(
                    view: view,
                    onCancel: _session.cancel,
                    onResults: () =>
                        context.go(AppRoutes.examSetResults(widget.examSetId)),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.view, required this.overLimit});

  final GalleryGradingView view;
  final int overLimit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    final tokens = BodeColorTokens.of(context);
    return Padding(
      padding: EdgeInsets.all(spacing.screenPaddingX),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              view.finished
                  ? l10n.gallerySummary(view.succeeded, view.failed)
                  : l10n.galleryProgress(view.done, view.total),
              key: const Key('galleryStatus'),
              style: theme.textTheme.titleLarge,
            ),
          ),
          SizedBox(height: spacing.sm),
          LinearProgressIndicator(
            value: view.total == 0 ? 0 : view.done / view.total,
          ),
          if (view.cancelling && !view.finished) ...[
            SizedBox(height: spacing.sm),
            Text(l10n.galleryCancelling, style: theme.textTheme.bodyMedium),
          ],
          if (view.cancelled) ...[
            SizedBox(height: spacing.sm),
            Text(
              l10n.galleryCancelledNote(view.done, view.total),
              style: theme.textTheme.bodyMedium,
            ),
          ],
          if (overLimit > 0) ...[
            SizedBox(height: spacing.sm),
            Text(
              l10n.galleryOverLimit(maxGalleryImages, overLimit),
              key: const Key('galleryOverLimit'),
              style: theme.textTheme.bodyMedium?.copyWith(color: tokens.review),
            ),
          ],
        ],
      ),
    );
  }
}

class _ItemList extends StatelessWidget {
  const _ItemList({required this.view});

  final GalleryGradingView view;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: view.items.length,
      separatorBuilder: (context, _) => const Divider(height: 1),
      itemBuilder: (context, i) =>
          _ItemRow(number: i + 1, item: view.items[i], dropped: view.dropped),
    );
  }
}

class _ItemRow extends ConsumerWidget {
  const _ItemRow({
    required this.number,
    required this.item,
    required this.dropped,
  });

  final int number;
  final GalleryItem item;
  final Set<String> dropped;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = BodeColorTokens.of(context);
    final outcome = item.outcome;
    final title = l10n.galleryItemTitle(number);
    if (outcome is GalleryPending) {
      return ListTile(
        key: Key('galleryItem$number'),
        leading: Icon(Icons.error_outline, color: tokens.review),
        title: Text(title),
        subtitle: Text(
          [
            l10n.resultsStatusReview,
            outcome.blank ? l10n.blankMissing : l10n.blankInvalid,
          ].join(' · '),
        ),
      );
    }
    if (outcome is GalleryGraded) {
      final capture = outcome.capture;
      final code = capture.submission.studentCode;
      final isDropped = dropped.contains(capture.submission.id);
      return ListTile(
        key: Key('galleryItem$number'),
        leading: Icon(
          capture.needsReview ? Icons.error_outline : Icons.check_circle,
          color: isDropped
              ? tokens.textMuted
              : capture.needsReview
              ? tokens.review
              : tokens.correct,
        ),
        title: Text(title),
        subtitle: Text(
          isDropped
              ? l10n.galleryItemDropped
              : [
                  ?capture.studentName,
                  if (capture.outsideRoster) l10n.classOutside,
                  l10n.galleryItemScore(formatScore(capture.grade.score)),
                  if (code == null)
                    l10n.scanResultStudentUnread
                  else
                    l10n.scanResultStudent(code),
                  l10n.scanResultVariant(capture.read.variantCode),
                  if (capture.needsReview) l10n.scanResultReviewSheet,
                ].join(' · '),
        ),
      );
    }
    final reason = _reason(l10n, ref, outcome);
    return ListTile(
      key: Key('galleryItem$number'),
      leading: Icon(Icons.cancel, color: tokens.wrong),
      title: Text(title),
      subtitle: Text(reason),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => showDialog<void>(
        context: context,
        builder: (context) =>
            _FailedPictureDialog(title: title, reason: reason, file: item.file),
      ),
    );
  }

  static String _reason(
    AppLocalizations l10n,
    WidgetRef ref,
    GalleryOutcome outcome,
  ) => switch (outcome) {
    GalleryRejected(:final failure) => scanFailureMessage(
      l10n,
      failure,
      foreignTitle: switch (failure) {
        ScanFailure(:final foreignShortId?) =>
          ref.watch(examSetTitleByShortIdProvider(foreignShortId)).value,
        _ => null,
      },
    ),
    GalleryRepeated() => l10n.galleryItemRepeated,
    GalleryUnsupported() => l10n.threePartsNotGraded,
    GalleryPending() ||
    GalleryFailed() ||
    GalleryGraded() => l10n.galleryItemFailed,
  };
}

/// The picture of a failed row and why it was not graded.
class _FailedPictureDialog extends StatelessWidget {
  const _FailedPictureDialog({
    required this.title,
    required this.reason,
    required this.file,
  });

  final String title;
  final String reason;
  final XFile file;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = BodeSpacing.of(context);
    final size = MediaQuery.sizeOf(context);
    return AlertDialog(
      scrollable: true,
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: size.height * 0.5),
            child: FutureBuilder<Uint8List>(
              future: file.readAsBytes(),
              builder: (context, snapshot) => switch (snapshot.data) {
                final bytes? => Image.memory(
                  bytes,
                  fit: BoxFit.contain,
                  errorBuilder: (context, _, _) =>
                      const Icon(Icons.broken_image_outlined),
                ),
                null when snapshot.hasError => const Icon(
                  Icons.broken_image_outlined,
                ),
                null => const Center(child: CircularProgressIndicator()),
              },
            ),
          ),
          SizedBox(height: spacing.md),
          Text(reason, key: const Key('galleryFailureReason')),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.scanClose),
        ),
      ],
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.view,
    required this.onCancel,
    required this.onResults,
  });

  final GalleryGradingView view;
  final VoidCallback onCancel;
  final VoidCallback onResults;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = BodeSpacing.of(context);
    return Padding(
      padding: EdgeInsets.all(spacing.screenPaddingX),
      child: view.finished
          ? AppButton(
              key: const Key('galleryShowResults'),
              label: l10n.galleryShowResults,
              expand: true,
              onPressed: onResults,
            )
          : AppButton(
              key: const Key('galleryCancel'),
              label: l10n.galleryCancel,
              variant: AppButtonVariant.secondary,
              expand: true,
              onPressed: view.cancelling ? null : onCancel,
            ),
    );
  }
}

/// "N SBD đã có bài" (DS-06): one question for every repeated student
/// number of the batch, answered once (US-30-AC2). Pops the choice.
///
/// [DuplicateStudentsDialog.camera] asks about the one sheet the camera
/// just saved (US-53): "SBD 012345 đã có bài" with both scores; closing it
/// pops null, which keeps both sheets.
class DuplicateStudentsDialog extends StatelessWidget {
  const DuplicateStudentsDialog({super.key, required this.conflicts})
    : dismissible = false;

  DuplicateStudentsDialog.camera({
    super.key,
    required StudentCodeConflict conflict,
  }) : conflicts = [conflict],
       dismissible = true;

  final List<StudentCodeConflict> conflicts;

  /// Back and a tap outside close it (camera); the batch dialog needs a
  /// choice.
  final bool dismissible;

  static String _scores(AppLocalizations l10n, List<Submission> sheets) =>
      sheets.isEmpty
      ? l10n.galleryDuplicateNone
      : sheets
            .map(
              (s) =>
                  s.score == null ? l10n.resultsNoScore : formatScore(s.score!),
            )
            .join(', ');

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    void choose(DuplicateStudentChoice c) => Navigator.of(context).pop(c);
    final one = dismissible ? conflicts.single : null;
    return PopScope(
      canPop: dismissible,
      child: AlertDialog(
        key: Key(
          one == null ? 'galleryDuplicateDialog' : 'scanDuplicateDialog',
        ),
        scrollable: true,
        icon: const Icon(Icons.badge_outlined),
        title: Text(
          one == null
              ? l10n.galleryDuplicateTitle(conflicts.length)
              : l10n.duplicateOneTitle(one.studentCode),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (one != null) ...[
              Text(l10n.duplicateOneEarlier(_scores(l10n, one.earlier))),
              SizedBox(height: spacing.xxs),
              Text(l10n.duplicateOneAdded(_scores(l10n, one.added))),
            ] else ...[
              Text(l10n.galleryDuplicateMessage),
              SizedBox(height: spacing.sm),
              for (final c in conflicts)
                Padding(
                  padding: EdgeInsets.only(bottom: spacing.xxs),
                  child: Text(
                    l10n.galleryDuplicateLine(
                      c.studentCode,
                      _scores(l10n, c.earlier),
                      _scores(l10n, c.added),
                    ),
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
            ],
            SizedBox(height: spacing.md),
            AppButton(
              key: const Key('duplicateReplace'),
              label: l10n.duplicateReplace,
              expand: true,
              onPressed: () => choose(DuplicateStudentChoice.replaceWithNew),
            ),
            SizedBox(height: spacing.xs),
            AppButton(
              key: const Key('duplicateKeepOld'),
              label: l10n.duplicateKeepOld,
              variant: AppButtonVariant.secondary,
              expand: true,
              onPressed: () => choose(DuplicateStudentChoice.keepOld),
            ),
            SizedBox(height: spacing.xs),
            AppButton(
              key: const Key('duplicateKeepBoth'),
              label: l10n.duplicateKeepBoth,
              variant: AppButtonVariant.text,
              expand: true,
              onPressed: () => choose(DuplicateStudentChoice.keepBoth),
            ),
          ],
        ),
      ),
    );
  }
}
