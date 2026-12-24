import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/variant_plan.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_button.dart';
import '../../ui/labeled_text_field.dart';

/// Why the "Trộn đề" sheet opens.
enum ShuffleSheetMode {
  /// First shuffle of a draft set: it gets locked.
  first,

  /// "Thêm mã đề" on a shuffled set: codes continue after the last one.
  addMore,

  /// "Trộn lại toàn bộ": every variant is replaced.
  reshuffle,
}

/// The "Trộn đề" bottom sheet (S08, US-17): number of variants (1–24), first
/// code, and the two shuffle switches. Returns the chosen settings, or null
/// when dismissed.
///
/// [takenCodes] are the codes the set already has: "Thêm mã đề" starts after
/// them and the first code cannot be changed.
Future<ShuffleSettings?> showShuffleSheet(
  BuildContext context, {
  required ShuffleSheetMode mode,
  required int questionCount,
  required String maxScore,
  List<int> takenCodes = const [],
  ShuffleSettings? initial,
  int firstCount = defaultVariantCount,
  bool threeParts = false,
}) => showModalBottomSheet<ShuffleSettings>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (context) => ShuffleSheet(
    mode: mode,
    questionCount: questionCount,
    maxScore: maxScore,
    takenCodes: takenCodes,
    initial: initial,
    firstCount: firstCount,
    threeParts: threeParts,
  ),
);

class ShuffleSheet extends StatefulWidget {
  const ShuffleSheet({
    super.key,
    required this.mode,
    required this.questionCount,
    required this.maxScore,
    this.takenCodes = const [],
    this.initial,
    this.firstCount = defaultVariantCount,
    this.threeParts = false,
  });

  final ShuffleSheetMode mode;
  final int questionCount;
  final String maxScore;
  final List<int> takenCodes;
  final ShuffleSettings? initial;

  /// Count offered by the first "Trộn đề": the set's "Số mã đề" from the
  /// defaults in Cài đặt (US-34).
  final int firstCount;

  /// A "3 phần" set: "Đảo thứ tự đáp án" covers the statements too.
  final bool threeParts;

  @override
  State<ShuffleSheet> createState() => _ShuffleSheetState();
}

class _ShuffleSheetState extends State<ShuffleSheet> {
  late final _count = TextEditingController(
    text: '${widget.initial?.count ?? _defaultCount}',
  );
  late final _start = TextEditingController(
    text: '${widget.initial?.startCode ?? _defaultStart}',
  );
  late var _shuffleQuestions = widget.initial?.shuffleQuestions ?? true;
  late var _shuffleOptions = widget.initial?.shuffleOptions ?? true;

  bool get _addMore => widget.mode == ShuffleSheetMode.addMore;

  int get _defaultCount => switch (widget.mode) {
    ShuffleSheetMode.addMore => 2,
    ShuffleSheetMode.reshuffle =>
      widget.takenCodes.isEmpty
          ? widget.firstCount
          : widget.takenCodes.length.clamp(1, maxVariantCount),
    ShuffleSheetMode.first => widget.firstCount,
  };

  int get _defaultStart =>
      _addMore ? nextVariantCode(widget.takenCodes) : defaultStartCode;

  @override
  void dispose() {
    _count.dispose();
    _start.dispose();
    super.dispose();
  }

  ShuffleSettings? get _settings {
    final count = int.tryParse(_count.text.trim());
    final start = int.tryParse(_start.text.trim());
    if (count == null || start == null) return null;
    return ShuffleSettings(
      count: count,
      startCode: start,
      shuffleQuestions: _shuffleQuestions,
      shuffleOptions: _shuffleOptions,
    );
  }

  ShuffleSettingsProblem? get _problem {
    final settings = _settings;
    if (settings == null) {
      return int.tryParse(_count.text.trim()) == null
          ? ShuffleSettingsProblem.count
          : ShuffleSettingsProblem.codeRange;
    }
    return checkShuffleSettings(
      settings,
      takenCodes: widget.mode == ShuffleSheetMode.reshuffle
          ? const []
          : widget.takenCodes,
    );
  }

  void _step(int by) {
    final count = (int.tryParse(_count.text.trim()) ?? 0) + by;
    setState(() => _count.text = '${count.clamp(1, maxVariantCount)}');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    final tokens = BodeColorTokens.of(context);
    final settings = _settings;
    final problem = _problem;
    final count = int.tryParse(_count.text.trim());
    final countError = problem == ShuffleSettingsProblem.count
        ? l10n.shuffleSheetErrorCount(maxVariantCount)
        : null;
    final codeError = switch (problem) {
      ShuffleSettingsProblem.codeRange => l10n.shuffleSheetErrorCodeRange(
        minVariantCode,
        maxVariantCode,
      ),
      ShuffleSettingsProblem.codeTaken => l10n.shuffleSheetErrorCodeTaken,
      _ => null,
    };
    final codes = problem == null ? settings!.codes : const <int>[];

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(spacing.lg, 0, spacing.lg, spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(switch (widget.mode) {
              ShuffleSheetMode.first => l10n.shuffleSheetTitle,
              ShuffleSheetMode.addMore => l10n.shuffleSheetAddTitle,
              ShuffleSheetMode.reshuffle => l10n.shuffleSheetReshuffleTitle,
            }, style: theme.textTheme.titleLarge),
            SizedBox(height: spacing.xxs / 2),
            Text(
              l10n.shuffleSheetSubtitle(widget.questionCount, widget.maxScore),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: tokens.textMuted,
              ),
            ),
            SizedBox(height: spacing.md),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _countField(l10n, count, countError)),
                SizedBox(width: spacing.sm),
                Expanded(
                  child: LabeledTextField(
                    key: const Key('shuffleStartCode'),
                    label: l10n.shuffleSheetStartCode,
                    controller: _start,
                    enabled: !_addMore,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(3),
                    ],
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium,
                    errorText: codeError,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
              ],
            ),
            SizedBox(height: spacing.xs),
            if (codes.isNotEmpty)
              Text(
                codes.length <= 6
                    ? l10n.shuffleSheetPreview(codes.join(', '))
                    : l10n.shuffleSheetPreviewRange(codes.first, codes.last),
                style: theme.textTheme.bodySmall,
              ),
            SizedBox(height: spacing.xs),
            SwitchListTile(
              key: const Key('shuffleQuestionsSwitch'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.shuffleSheetShuffleQuestions),
              value: _shuffleQuestions,
              onChanged: (v) => setState(() => _shuffleQuestions = v),
            ),
            SwitchListTile(
              key: const Key('shuffleOptionsSwitch'),
              contentPadding: EdgeInsets.zero,
              title: Text(
                widget.threeParts
                    ? l10n.shuffleSheetShuffleStatements
                    : l10n.shuffleSheetShuffleOptions,
              ),
              subtitle: Text(l10n.shuffleSheetShuffleOptionsHint),
              value: _shuffleOptions,
              onChanged: (v) => setState(() => _shuffleOptions = v),
            ),
            if (widget.mode == ShuffleSheetMode.first) ...[
              SizedBox(height: spacing.xs),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: tokens.accentTint,
                  borderRadius: BorderRadius.circular(spacing.radiusCard),
                ),
                child: Padding(
                  padding: EdgeInsets.all(spacing.sm),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.lock_outline, color: tokens.onAccentTint),
                      SizedBox(width: spacing.xs),
                      Expanded(
                        child: Text(
                          l10n.shuffleSheetLockNote,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            SizedBox(height: spacing.md),
            AppButton(
              key: const Key('shuffleCreate'),
              label: _addMore
                  ? l10n.shuffleSheetAdd(count ?? 0)
                  : l10n.shuffleSheetCreate(count ?? 0),
              icon: Icons.shuffle,
              variant: AppButtonVariant.accent,
              large: true,
              expand: true,
              onPressed: problem == null
                  ? () => Navigator.of(context).pop(settings)
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _countField(AppLocalizations l10n, int? count, String? error) {
    final theme = Theme.of(context);
    return LabeledTextField(
      key: const Key('shuffleCount'),
      label: l10n.shuffleSheetCount,
      controller: _count,
      keyboardType: TextInputType.number,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(2),
      ],
      textAlign: TextAlign.center,
      style: theme.textTheme.titleMedium,
      errorText: error,
      onChanged: (_) => setState(() {}),
      prefixIcon: IconButton(
        key: const Key('shuffleCountDecrease'),
        tooltip: l10n.shuffleSheetDecrease,
        icon: const Icon(Icons.remove),
        onPressed: count != null && count > 1 ? () => _step(-1) : null,
      ),
      suffixIcon: IconButton(
        key: const Key('shuffleCountIncrease'),
        tooltip: l10n.shuffleSheetIncrease,
        icon: const Icon(Icons.add),
        onPressed: count == null || count < maxVariantCount
            ? () => _step(1)
            : null,
      ),
    );
  }
}
