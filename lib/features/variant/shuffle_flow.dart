import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../domain/exam_set.dart';
import '../../domain/scoring.dart';
import '../../domain/variant_plan.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/confirm_dialog.dart';
import 'shuffle_sheet.dart';

/// "Trộn đề", "Thêm mã đề" or "Trộn lại toàn bộ" (US-17), from the sheet to
/// the stored variants:
///
/// 1. the S08 sheet picks the settings;
/// 2. the variants are planned; an exam too short for that many variants
///    (LOW_DIVERSITY) is said before anything is stored, and "Sửa lại"
///    reopens the sheet with the suggested count;
/// 3. the first shuffle asks to lock the set (DS-06);
/// 4. the variants are stored and the set is locked.
///
/// "Trộn lại toàn bộ" asks first, warning that exported PDFs stop matching
/// (US-17-AC4), more firmly once the set was exported (US-21-AC4). Returns the number of variants created, or null when the
/// teacher stopped. Throws when planning or saving fails.
Future<int?> runShuffleFlow(
  BuildContext context,
  WidgetRef ref, {
  required ExamSet examSet,
  required int questionCount,
  required ShuffleSheetMode mode,
  List<int> codes = const [],
}) async {
  final l10n = AppLocalizations.of(context)!;
  final repo = ref.read(variantRepositoryProvider);
  final replace = mode == ShuffleSheetMode.reshuffle;

  if (replace) {
    final go = await showConfirmDialog(
      context,
      title: examSet.published
          ? l10n.shuffleReshufflePublishedTitle
          : l10n.shuffleReshuffleTitle,
      // Once the PDFs were handed out (US-21-AC4) the warning says so.
      message: switch (examSet.publishedAt) {
        final at? => l10n.shuffleReshufflePublishedMessage(codes.length, at),
        null => l10n.shuffleReshuffleMessage(codes.length),
      },
      confirmLabel: l10n.shuffleReshuffleConfirm,
      icon: Icons.warning_amber_rounded,
      destructive: true,
    );
    if (!go || !context.mounted) return null;
  }

  ShuffleSettings? initial;
  while (true) {
    if (!context.mounted) return null;
    final settings = await showShuffleSheet(
      context,
      mode: mode,
      questionCount: questionCount,
      maxScore: formatScore(examSet.maxScore),
      takenCodes: codes,
      initial: initial,
      firstCount: examSet.firstVariantCount,
      threeParts: examSet.kind == ExamSetKind.threeParts,
    );
    if (settings == null || !context.mounted) return null;

    final plan = await repo.planVariants(
      examSet.id,
      settings,
      replace: replace,
    );
    if (!context.mounted) return null;

    final suggested = plan.suggestedCount;
    if (suggested != null) {
      final go = await showConfirmDialog(
        context,
        title: l10n.shuffleLowDiversityTitle,
        message: l10n.shuffleLowDiversityMessage(
          questionCount,
          settings.count,
          suggested,
        ),
        confirmLabel: l10n.shuffleLowDiversityContinue,
        cancelLabel: l10n.shuffleLowDiversityFix,
        icon: Icons.warning_amber_rounded,
      );
      if (!context.mounted) return null;
      if (!go) {
        initial = ShuffleSettings(
          count: suggested,
          startCode: settings.startCode,
          shuffleQuestions: settings.shuffleQuestions,
          shuffleOptions: settings.shuffleOptions,
        );
        continue;
      }
    }

    if (examSet.status == ExamSetStatus.draft) {
      final go = await showConfirmDialog(
        context,
        title: l10n.shuffleLockTitle,
        message: l10n.shuffleLockMessage,
        confirmLabel: l10n.shuffleLockConfirm,
        icon: Icons.lock_outline,
      );
      if (!go || !context.mounted) return null;
    }

    final saved = await repo.saveVariants(examSet.id, plan, replace: replace);
    return saved.length;
  }
}
