import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/pdf/exam_package_pdf.dart';
import '../../../l10n/app_localizations.dart';
import '../../../ui/app_button.dart';
import '../../../ui/labeled_text_field.dart';
import 'export_options.dart';

/// The "Xuất PDF" bottom sheet (S12, US-21): which codes (all by default),
/// the kind of export, copies and interleaving for "Gộp để in", and the
/// answer key (on). Returns the choice, or null when dismissed.
Future<ExportOptions?> showExportSheet(
  BuildContext context, {
  required List<int> codes,
  bool shared = false,
}) => showModalBottomSheet<ExportOptions>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (context) => ExportSheet(codes: codes, shared: shared),
);

class ExportSheet extends StatefulWidget {
  const ExportSheet({super.key, required this.codes, this.shared = false});
  final bool shared;

  /// Codes of the set, ascending.
  final List<int> codes;

  @override
  State<ExportSheet> createState() => _ExportSheetState();
}

class _ExportSheetState extends State<ExportSheet> {
  late final _picked = {...widget.codes};
  late var _kind = widget.shared
      ? ExamPackageKind.shared
      : ExamPackageKind.combined;
  final _copies = TextEditingController(text: '1');
  var _interleave = true;
  var _answerKey = true;

  int? get _copyCount {
    final n = int.tryParse(_copies.text);
    return n != null && n >= 1 && n <= exportMaxCopies ? n : null;
  }

  void _step(int by) {
    final n = ((_copyCount ?? 1) + by).clamp(1, exportMaxCopies);
    setState(() => _copies.text = '$n');
  }

  @override
  void dispose() {
    _copies.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    final combined = _kind == ExamPackageKind.combined;
    final copies = _copyCount;
    final needsCopies = combined || widget.shared;
    final ready = _picked.isNotEmpty && (!needsCopies || copies != null);
    final label = theme.textTheme.titleSmall;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(spacing.lg, 0, spacing.lg, spacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.shared) ...[
              Text(l10n.blankMenu, style: theme.textTheme.titleLarge),
              SizedBox(height: spacing.sm),
              Text(l10n.blankShared),
              _combinedOptions(l10n, copies),
            ] else ...[
              Text(l10n.exportSheetTitle, style: theme.textTheme.titleLarge),
              SizedBox(height: spacing.sm),
              Text(l10n.exportSheetCodes, style: label),
              SizedBox(height: spacing.xs),
              Wrap(
                spacing: spacing.xs,
                runSpacing: spacing.xs,
                children: [
                  for (final code in widget.codes)
                    FilterChip(
                      key: ValueKey('exportCode-$code'),
                      label: Text('$code'),
                      selected: _picked.contains(code),
                      onSelected: (on) => setState(
                        () => on ? _picked.add(code) : _picked.remove(code),
                      ),
                    ),
                ],
              ),
              if (_picked.isEmpty) ...[
                SizedBox(height: spacing.xxs),
                Text(
                  l10n.exportNoCode,
                  key: const Key('exportNoCode'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                  ),
                ),
              ],
              SizedBox(height: spacing.md),
              Text(l10n.exportSheetKind, style: label),
              SizedBox(height: spacing.xs),
              RadioGroup<ExamPackageKind>(
                groupValue: _kind,
                onChanged: (k) {
                  if (k != null) setState(() => _kind = k);
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _KindTile(
                      kind: ExamPackageKind.perVariant,
                      selected: _kind == ExamPackageKind.perVariant,
                      title: l10n.exportKindPerVariant,
                      hint: l10n.exportKindPerVariantHint,
                      onTap: () =>
                          setState(() => _kind = ExamPackageKind.perVariant),
                    ),
                    SizedBox(height: spacing.xs),
                    _KindTile(
                      kind: ExamPackageKind.combined,
                      selected: combined,
                      title: l10n.exportKindCombined,
                      hint: l10n.exportKindCombinedHint,
                      onTap: () =>
                          setState(() => _kind = ExamPackageKind.combined),
                      extra: combined ? _combinedOptions(l10n, copies) : null,
                    ),
                    SizedBox(height: spacing.xs),
                    _KindTile(
                      kind: ExamPackageKind.sheetsOnly,
                      selected: _kind == ExamPackageKind.sheetsOnly,
                      title: l10n.exportKindSheets,
                      hint: l10n.exportKindSheetsHint,
                      onTap: () =>
                          setState(() => _kind = ExamPackageKind.sheetsOnly),
                    ),
                  ],
                ),
              ),
              SizedBox(height: spacing.xs),
              CheckboxListTile(
                key: const Key('exportAnswerKey'),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(l10n.exportAnswerKey),
                value: _answerKey,
                onChanged: (v) => setState(() => _answerKey = v ?? false),
              ),
              SizedBox(height: spacing.sm),
            ],
            SizedBox(height: spacing.sm),
            AppButton(
              key: const Key('exportCreate'),
              label: l10n.exportCreate,
              icon: Icons.download,
              large: true,
              expand: true,
              onPressed: ready
                  ? () => Navigator.of(context).pop(
                      ExportOptions(
                        codes: [
                          for (final c in widget.codes)
                            if (_picked.contains(c)) c,
                        ],
                        kind: _kind,
                        copies: needsCopies ? copies! : 1,
                        interleave: _interleave,
                        includeAnswerKey: !widget.shared && _answerKey,
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _combinedOptions(AppLocalizations l10n, int? copies) {
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    final picked = [
      for (final c in widget.codes)
        if (_picked.contains(c)) c,
    ];
    // "101, 102, 103, 104, 101…": the start of the printed order.
    final sample = [...picked.take(4), ?picked.firstOrNull];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: spacing.sm),
        LabeledTextField(
          key: const Key('exportCopies'),
          label: widget.shared ? l10n.blankCopies : l10n.exportCopies,
          controller: _copies,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(3),
          ],
          textAlign: TextAlign.center,
          style: theme.textTheme.titleMedium,
          errorText: copies == null
              ? l10n.exportCopiesRange(exportMaxCopies)
              : null,
          onChanged: (_) => setState(() {}),
          prefixIcon: IconButton(
            key: const Key('exportCopiesDecrease'),
            tooltip: l10n.exportCopiesDecrease,
            icon: const Icon(Icons.remove),
            onPressed: copies != null && copies > 1 ? () => _step(-1) : null,
          ),
          suffixIcon: IconButton(
            key: const Key('exportCopiesIncrease'),
            tooltip: l10n.exportCopiesIncrease,
            icon: const Icon(Icons.add),
            onPressed: copies == null || copies < exportMaxCopies
                ? () => _step(1)
                : null,
          ),
        ),
        if (!widget.shared)
          SwitchListTile(
            key: const Key('exportInterleave'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.exportInterleave),
            subtitle: sample.isEmpty
                ? null
                : Text(l10n.exportInterleaveHint(sample.join(', '))),
            value: _interleave,
            onChanged: (v) => setState(() => _interleave = v),
          ),
      ],
    );
  }
}

/// One kind of export: a radio card, outlined in blue when picked, with the
/// options of that kind under it.
class _KindTile extends StatelessWidget {
  const _KindTile({
    required this.kind,
    required this.selected,
    required this.title,
    required this.hint,
    required this.onTap,
    this.extra,
  });

  final ExamPackageKind kind;
  final bool selected;
  final String title;
  final String hint;
  final VoidCallback onTap;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final radius = BorderRadius.circular(spacing.radiusCard);
    return Material(
      key: ValueKey('exportKind-${kind.name}'),
      color: selected ? tokens.primaryTint : tokens.surface,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: selected ? tokens.primary : tokens.border,
          width: selected ? 2 : 1.5,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: spacing.md,
          vertical: spacing.sm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              borderRadius: radius,
              onTap: onTap,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Radio<ExamPackageKind>(value: kind),
                  SizedBox(width: spacing.xs),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(top: spacing.xxs),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title, style: theme.textTheme.titleSmall),
                          Text(
                            hint,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: tokens.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ?extra,
          ],
        ),
      ),
    );
  }
}
