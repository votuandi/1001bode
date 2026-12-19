import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../domain/exam_set.dart';
import '../../domain/grading.dart';
import '../../domain/scoring.dart';
import '../../domain/sheet_review.dart';
import '../../domain/submission.dart';
import '../../domain/variant.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/confirm_dialog.dart';
import '../../ui/empty_state.dart';
import '../../ui/labeled_text_field.dart';
import '../grading/submission_recorder.dart';

/// Everything the review screen needs about one sheet.
class SheetForReview {
  const SheetForReview({
    required this.submission,
    required this.variant,
    required this.examSet,
    this.image,
  });

  final Submission submission;
  final Variant variant;
  final ExamSet examSet;

  /// The straightened picture; null when none was kept or it is gone.
  final File? image;
}

/// One sheet for review, read once when the screen opens; null when the
/// sheet or its set is gone.
final sheetForReviewProvider = FutureProvider.autoDispose
    .family<SheetForReview?, String>((ref, submissionId) async {
      final found = await ref
          .read(submissionRepositoryProvider)
          .getForReview(submissionId);
      if (found == null) return null;
      final examSet = await ref
          .read(examSetRepositoryProvider)
          .getExamSet(found.variant.examSetId);
      if (examSet == null) return null;
      File? image;
      final path = found.submission.imagePath;
      if (path != null) {
        try {
          final file = await ref
              .read(submissionImageStoreProvider)
              .resolve(path);
          // One stat call; a missing picture shows "Không có ảnh phiếu".
          if (file.existsSync()) image = file;
        } on Object {
          image = null;
        }
      }
      return SheetForReview(
        submission: found.submission,
        variant: found.variant,
        examSet: examSet,
        image: image,
      );
    });

/// "Xem lại & sửa tay" (C05, US-27): the sheet picture (zoom up to 4×), the
/// score that follows every change, the student number, and one row of
/// A–D per question with the unsure ones first. The machine result is kept;
/// "Khôi phục" brings it back. Leaving with unsaved changes asks first.
class SheetReviewScreen extends ConsumerStatefulWidget {
  const SheetReviewScreen({
    super.key,
    required this.examSetId,
    required this.submissionId,
  });

  final String examSetId;
  final String submissionId;

  @override
  ConsumerState<SheetReviewScreen> createState() => _SheetReviewScreenState();
}

class _SheetReviewScreenState extends ConsumerState<SheetReviewScreen> {
  ReviewDraft? _draft;
  final _studentCode = TextEditingController();
  var _saving = false;
  var _leaving = false;

  @override
  void dispose() {
    _studentCode.dispose();
    super.dispose();
  }

  void _open(SheetForReview sheet) {
    final draft = ReviewDraft.open(
      submission: sheet.submission,
      answerKey: sheet.variant.answerKey,
      maxScore: sheet.examSet.maxScore,
      rounding: ScoreRounding.fromStep(sheet.examSet.roundingStep),
    );
    _draft = draft;
    _studentCode.text = draft.studentCode;
  }

  void _update(ReviewDraft next) => setState(() => _draft = next);

  /// Student numbers of the other sheets of the set; null while they are
  /// still loading, so a number cannot be saved before it was checked.
  Set<String>? _taken() {
    final rows = ref.watch(examSetResultsProvider(widget.examSetId)).value;
    if (rows == null) return null;
    return {
      for (final r in rows)
        if (r.id != widget.submissionId) ?r.submission.studentCode,
    };
  }

  Future<void> _confirmDiscard() async {
    final l10n = AppLocalizations.of(context)!;
    final discard = await showConfirmDialog(
      context,
      title: l10n.discardChangesTitle,
      message: l10n.reviewDiscardMessage,
      confirmLabel: l10n.discardChangesConfirm,
      cancelLabel: l10n.discardChangesStay,
      destructive: true,
    );
    if (discard && mounted) _leave();
  }

  void _leave() {
    setState(() => _leaving = true);
    Navigator.of(context).pop();
  }

  Future<void> _write(SheetReviewSave review) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await ref
          .read(submissionRepositoryProvider)
          .saveReview(widget.submissionId, review);
    } on Object {
      if (mounted) setState(() => _saving = false);
      messenger.showSnackBar(SnackBar(content: Text(l10n.examSetActionFailed)));
      return;
    }
    if (mounted) _leave();
  }

  /// Visible at once: chips, score and student number change; "Lưu thay
  /// đổi" keeps it.
  void _restore() {
    final draft = _draft!.restoreMachine();
    _studentCode.text = draft.studentCode;
    _update(draft);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final value = ref.watch(sheetForReviewProvider(widget.submissionId));
    final sheet = value.value;
    if (sheet != null && _draft == null) _open(sheet);
    final draft = _draft;

    final Widget body;
    if (value.hasError || (value.hasValue && sheet == null)) {
      body = EmptyState(
        icon: Icons.error_outline,
        title: l10n.reviewLoadFailed,
        message: l10n.reviewGoneMessage,
      );
    } else if (sheet == null || draft == null) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      body = _content(context, sheet, draft);
    }

    return PopScope(
      canPop: _leaving || !(draft?.isDirty ?? false),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_confirmDiscard());
      },
      child: Scaffold(
        appBar: _appBar(context, sheet, draft),
        body: SafeArea(bottom: false, child: body),
        bottomNavigationBar: sheet == null || draft == null
            ? null
            : _bottomBar(context, draft),
      ),
    );
  }

  static bool _largeText(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(1) > 1.3;

  static String _subtitle(AppLocalizations l10n, SheetForReview sheet) =>
      l10n.reviewSubtitle(sheet.variant.code, switch (sheet.submission.status) {
        SubmissionStatus.auto => l10n.resultsStatusAuto,
        SubmissionStatus.needsReview => l10n.resultsStatusReview,
        SubmissionStatus.edited => l10n.resultsStatusEdited,
      });

  PreferredSizeWidget _appBar(
    BuildContext context,
    SheetForReview? sheet,
    ReviewDraft? draft,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    if (sheet == null || draft == null) return AppBar();
    final code = sheet.submission.studentCode;
    final title = code == null
        ? l10n.resultsRowNoStudent
        : l10n.resultsRowStudent(code);
    final subtitle = _subtitle(l10n, sheet);
    final titleStyle = theme.textTheme.titleLarge!;
    final subtitleStyle = theme.textTheme.bodySmall!.copyWith(
      color: tokens.textMuted,
    );
    // Both lines wrap at large text; the bar grows to fit them.
    final width = math.max(
      1.0,
      MediaQuery.sizeOf(context).width - 56 - BodeSpacing.of(context).md,
    );
    double heightOf(String text, TextStyle style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout(maxWidth: width);
      final h = painter.height;
      painter.dispose();
      return h;
    }

    // At very large text the subtitle moves to the top of the list.
    final withSubtitle = !_largeText(context);
    final textHeight =
        heightOf(title, titleStyle) +
        (withSubtitle ? heightOf(subtitle, subtitleStyle) : 0);
    final spacing = BodeSpacing.of(context);
    return AppBar(
      titleSpacing: 0,
      toolbarHeight: math.max(spacing.appBar, textHeight + spacing.md),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: titleStyle, softWrap: true, maxLines: 4),
          if (withSubtitle)
            Text(subtitle, style: subtitleStyle, softWrap: true, maxLines: 4),
        ],
      ),
    );
  }

  Widget _content(
    BuildContext context,
    SheetForReview sheet,
    ReviewDraft draft,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    final grade = draft.grade;
    final review = draft.reviewQuestions;
    final reviewSet = review.toSet();
    final rest = [
      for (var i = 0; i < draft.answers.length; i++)
        if (!reviewSet.contains(i)) i,
    ];

    Widget row(int i) => _AnswerRow(
      key: Key('reviewRow-${i + 1}'),
      number: i + 1,
      answer: draft.answers[i],
      outcome: grade.outcomes[i],
      onChoose: _saving ? null : (option) => _update(draft.choose(i, option)),
    );

    return ListView(
      key: const Key('sheetReviewList'),
      padding: EdgeInsets.all(spacing.screenPaddingX),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        if (_largeText(context)) ...[
          Text(
            _subtitle(l10n, sheet),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: BodeColorTokens.of(context).textMuted,
            ),
          ),
          SizedBox(height: spacing.xs),
        ],
        _ScoreCard(
          image: sheet.image,
          draft: draft,
          grade: grade,
          studentCode: _studentCode,
          studentCodeProblem: studentCodeProblem(
            draft.studentCode,
            _taken() ?? const {},
          ),
          enabled: !_saving,
          onStudentCode: (code) => _update(draft.withStudentCode(code)),
        ),
        if (review.isNotEmpty) ...[
          SizedBox(height: spacing.md),
          _ReviewCard(
            count: review.length,
            children: [for (final i in review) row(i)],
          ),
        ],
        if (rest.isNotEmpty) ...[
          SizedBox(height: spacing.lg),
          Text(
            review.isEmpty
                ? l10n.reviewAllQuestions
                : l10n.reviewOtherQuestions,
            style: theme.textTheme.titleMedium,
          ),
          SizedBox(height: spacing.xs),
          for (final i in rest)
            Padding(
              padding: EdgeInsets.symmetric(vertical: spacing.xxs),
              child: row(i),
            ),
        ],
      ],
    );
  }

  Widget _bottomBar(BuildContext context, ReviewDraft draft) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = BodeSpacing.of(context);
    final tokens = BodeColorTokens.of(context);
    final taken = _taken();
    final codeOk =
        taken != null && studentCodeProblem(draft.studentCode, taken) == null;
    final confirm = draft.canConfirm;
    final VoidCallback? primary = _saving
        ? null
        : confirm
        ? () => unawaited(_write(draft.confirm()))
        : draft.isDirty && codeOk
        ? () => unawaited(_write(draft.save()))
        : null;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.surface,
        border: Border(top: BorderSide(color: tokens.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: spacing.screenPaddingX,
            vertical: spacing.sm,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final restoreAction = _saving || !draft.differsFromMachine
                  ? null
                  : _restore;
              // Large text on a narrow phone: icon only, so the list keeps
              // its room.
              final scale = MediaQuery.textScalerOf(context).scale(1);
              final compact = constraints.maxWidth / scale < 300;
              final Widget restore = compact
                  ? IconButton(
                      key: const Key('reviewRestore'),
                      tooltip: l10n.reviewRestoreFull,
                      onPressed: restoreAction,
                      icon: const Icon(Icons.restore),
                    )
                  : Tooltip(
                      message: l10n.reviewRestoreFull,
                      child: TextButton.icon(
                        key: const Key('reviewRestore'),
                        onPressed: restoreAction,
                        icon: const Icon(Icons.restore),
                        label: Text(
                          l10n.reviewRestore,
                          semanticsLabel: l10n.reviewRestoreFull,
                        ),
                      ),
                    );
              final save = FilledButton(
                key: Key(confirm ? 'reviewConfirm' : 'reviewSave'),
                style: FilledButton.styleFrom(
                  minimumSize: Size.fromHeight(spacing.buttonHeight),
                ),
                onPressed: primary,
                child: Text(
                  confirm ? l10n.reviewConfirm : l10n.reviewSave,
                  textAlign: TextAlign.center,
                ),
              );
              return Row(
                children: [
                  restore,
                  SizedBox(width: spacing.sm),
                  Expanded(child: save),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Picture, score and student number (top card of C05).
class _ScoreCard extends StatelessWidget {
  const _ScoreCard({
    required this.image,
    required this.draft,
    required this.grade,
    required this.studentCode,
    required this.studentCodeProblem,
    required this.enabled,
    required this.onStudentCode,
  });

  final File? image;
  final ReviewDraft draft;
  final SheetGrade grade;
  final TextEditingController studentCode;
  final StudentCodeProblem? studentCodeProblem;
  final bool enabled;
  final ValueChanged<String> onStudentCode;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final score = formatScore(grade.score);
    final max = formatScore(draft.maxScore);
    final old = draft.savedScore;
    final changed = old != null && (old - grade.score).abs() > 1e-9;
    final error = switch (studentCodeProblem) {
      StudentCodeProblem.format => l10n.reviewStudentCodeFormat,
      StudentCodeProblem.taken => l10n.reviewStudentCodeTaken(
        draft.studentCode,
      ),
      null => null,
    };

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.reviewScoreLabel,
          style: theme.textTheme.bodyMedium?.copyWith(color: tokens.textMuted),
        ),
        Semantics(
          key: const Key('reviewScore'),
          container: true,
          liveRegion: true,
          label: changed
              ? l10n.reviewScoreChangedSemantics(formatScore(old), score, max)
              : l10n.reviewScoreSemantics(score, max),
          excludeSemantics: true,
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: spacing.xs,
            children: [
              if (changed)
                Text(
                  formatScore(old),
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: tokens.textMuted,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              Text(score, style: theme.textTheme.displaySmall),
              Text(
                l10n.reviewMaxScore(max),
                style: theme.textTheme.titleLarge?.copyWith(
                  color: tokens.textMuted,
                ),
              ),
            ],
          ),
        ),
        Text(
          l10n.reviewCorrectCount(grade.correctCount, grade.questionCount),
          style: theme.textTheme.bodyLarge,
        ),
        SizedBox(height: spacing.sm),
        LabeledTextField(
          key: const Key('reviewStudentCode'),
          label: l10n.reviewStudentCode,
          controller: studentCode,
          enabled: enabled,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(studentCodeDigits),
          ],
          errorText: error,
          onChanged: onStudentCode,
        ),
      ],
    );

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: EdgeInsets.all(spacing.sm),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Side by side on a phone; stacked when text is very large.
            final scale = MediaQuery.textScalerOf(context).scale(1);
            if (constraints.maxWidth / scale < 100 + spacing.sm + 120) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SheetThumbnail(image: image, width: constraints.maxWidth),
                  SizedBox(height: spacing.sm),
                  details,
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SheetThumbnail(image: image),
                SizedBox(width: spacing.sm),
                Expanded(child: details),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Small picture of the sheet with a zoom button (C05). Opens the
/// full-screen viewer.
class _SheetThumbnail extends StatelessWidget {
  const _SheetThumbnail({required this.image, this.width = 100});

  final File? image;

  /// Width on screen; the picture keeps the A4 shape.
  final double width;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final file = image;
    final radius = BorderRadius.circular(spacing.radiusControl);
    if (file == null) {
      // Grows with large text instead of cutting the message.
      return ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: width,
          maxWidth: width,
          minHeight: width * _a4Ratio,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tokens.background,
            borderRadius: radius,
            border: Border.all(color: tokens.border),
          ),
          child: Padding(
            padding: EdgeInsets.all(spacing.xs),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.image_not_supported_outlined,
                  color: tokens.textMuted,
                ),
                SizedBox(height: spacing.xxs),
                Text(
                  l10n.reviewNoImage,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: tokens.textMuted),
                ),
              ],
            ),
          ),
        ),
      );
    }
    void zoom() => unawaited(
      Navigator.of(context).push(
        MaterialPageRoute<void>(
          fullscreenDialog: true,
          builder: (_) => SheetImageViewer(image: file),
        ),
      ),
    );
    return SizedBox(
      width: width,
      height: width * _a4Ratio,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Material(
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: BorderSide(color: tokens.border),
            ),
            child: InkWell(
              onTap: zoom,
              child: Image.file(
                file,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.medium,
                semanticLabel: l10n.reviewImageTitle,
                errorBuilder: (_, _, _) =>
                    Icon(Icons.broken_image_outlined, color: tokens.textMuted),
              ),
            ),
          ),
          Positioned(
            right: spacing.xxs,
            bottom: spacing.xxs,
            child: IconButton.filledTonal(
              key: const Key('reviewZoom'),
              tooltip: l10n.reviewZoom,
              onPressed: zoom,
              icon: const Icon(Icons.zoom_in),
            ),
          ),
        ],
      ),
    );
  }
}

/// Height ÷ width of an A4 sheet.
const _a4Ratio = 1.414;

/// Largest zoom of the sheet picture (US-27-AC3).
const sheetImageMaxZoom = 4.0;

/// The sheet picture full screen; pinch to zoom up to [sheetImageMaxZoom].
/// The picture keeps its full resolution (up to 1600 px on the long edge)
/// and is drawn with high-quality filtering so bubbles stay sharp.
class SheetImageViewer extends StatelessWidget {
  const SheetImageViewer({super.key, required this.image});

  final File image;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = BodeColorTokens.of(context);
    return Scaffold(
      backgroundColor: tokens.cameraBackground,
      appBar: AppBar(title: Text(l10n.reviewImageTitle)),
      body: InteractiveViewer(
        key: const Key('reviewImageViewer'),
        minScale: 1,
        maxScale: sheetImageMaxZoom,
        child: Center(
          child: Image.file(
            image,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            semanticLabel: l10n.reviewImageTitle,
            errorBuilder: (_, _, _) =>
                Icon(Icons.broken_image_outlined, color: tokens.textMuted),
          ),
        ),
      ),
    );
  }
}

/// The unsure questions, first and tinted (C05).
class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.count, required this.children});

  final int count;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    return DecoratedBox(
      key: const Key('reviewCard'),
      decoration: BoxDecoration(
        color: tokens.reviewTint,
        borderRadius: BorderRadius.circular(spacing.radiusCard),
        border: Border.all(color: tokens.review.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: EdgeInsets.all(spacing.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber_outlined, color: tokens.review),
                SizedBox(width: spacing.xs),
                Expanded(
                  child: Text(
                    l10n.reviewNeedsReviewTitle(count),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: tokens.review,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: spacing.xs),
            for (final child in children)
              Padding(
                padding: EdgeInsets.symmetric(vertical: spacing.xxs),
                child: child,
              ),
            SizedBox(height: spacing.xxs),
            Text(l10n.reviewNeedsReviewHint, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

/// "Câu n", options A–D (tap to choose, tap again to leave blank) and the
/// outcome with icon and spoken text.
class _AnswerRow extends StatelessWidget {
  const _AnswerRow({
    super.key,
    required this.number,
    required this.answer,
    required this.outcome,
    required this.onChoose,
  });

  final int number;
  final SheetAnswer answer;
  final AnswerOutcome outcome;
  final ValueChanged<int>? onChoose;

  static const _letters = ['A', 'B', 'C', 'D'];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final (icon, color, text) = switch (outcome) {
      AnswerOutcome.correct => (
        Icons.check,
        tokens.correct,
        l10n.reviewOutcomeCorrect,
      ),
      AnswerOutcome.wrong => (
        Icons.close,
        tokens.wrong,
        l10n.reviewOutcomeWrong,
      ),
      AnswerOutcome.blank => (
        Icons.remove,
        tokens.textMuted,
        l10n.reviewOutcomeBlank,
      ),
      AnswerOutcome.needsReview => (
        Icons.warning_amber_outlined,
        tokens.review,
        l10n.reviewOutcomeReview,
      ),
    };
    final label = Text(
      l10n.reviewQuestion(number),
      style: theme.textTheme.bodyLarge?.copyWith(color: tokens.textMuted),
    );
    final options = Row(
      children: [
        for (var o = 0; o < 4; o++) ...[
          if (o > 0) SizedBox(width: spacing.xs),
          Expanded(child: _option(context, o)),
        ],
        SizedBox(width: spacing.xs),
        Tooltip(
          message: text,
          child: Semantics(
            label: text,
            child: Icon(icon, color: color),
          ),
        ),
      ],
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final labelWidth = MediaQuery.textScalerOf(context).scale(56);
        final needed =
            labelWidth + 4 * spacing.buttonHeight + 5 * spacing.xs + 24;
        if (constraints.maxWidth < needed) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              label,
              SizedBox(height: spacing.xxs),
              options,
            ],
          );
        }
        return Row(
          children: [
            SizedBox(width: labelWidth, child: label),
            Expanded(child: options),
          ],
        );
      },
    );
  }

  Widget _option(BuildContext context, int o) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = BodeSpacing.of(context);
    final selected = answer.choice == o;
    final choose = onChoose;
    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(0, spacing.buttonHeight)),
      padding: const WidgetStatePropertyAll(EdgeInsets.zero),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(spacing.radiusControl),
        ),
      ),
    );
    final child = Text(_letters[o]);
    return Semantics(
      selected: selected,
      label: l10n.reviewOptionSemantics(number, _letters[o]),
      excludeSemantics: true,
      button: true,
      onTap: choose == null ? null : () => choose(o),
      child: selected
          ? FilledButton(
              key: Key('reviewOption-$number-${_letters[o]}'),
              style: style,
              onPressed: choose == null ? null : () => choose(o),
              child: child,
            )
          : OutlinedButton(
              key: Key('reviewOption-$number-${_letters[o]}'),
              style: style,
              onPressed: choose == null ? null : () => choose(o),
              child: child,
            ),
    );
  }
}
