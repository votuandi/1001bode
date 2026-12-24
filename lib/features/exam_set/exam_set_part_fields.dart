import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/exam_parts.dart';
import '../../domain/scoring.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/labeled_text_field.dart';
import 'exam_set_form_logic.dart';

/// "Phần II · Đúng/Sai".
String examPartTitle(AppLocalizations l10n, SheetPart part) =>
    l10n.examPartTitle(part.numeral, switch (part) {
      SheetPart.multipleChoice => l10n.questionTypeMcq4,
      SheetPart.trueFalse => l10n.questionTypeTrueFalse,
      SheetPart.shortAnswer => l10n.questionTypeShortAnswer,
    });

/// What is typed for the three parts in the exam-set form (US-58).
class PartInputs {
  final _counts = {
    for (final part in SheetPart.values) part: TextEditingController(),
  };
  final _points = {
    for (final part in SheetPart.values) part: TextEditingController(),
  };

  /// The suggestion filled in last; null once the fields come from a stored
  /// set.
  PartStructure? _suggested;

  TextEditingController count(SheetPart part) => _counts[part]!;
  TextEditingController points(SheetPart part) => _points[part]!;

  /// Everything typed, to tell whether anything changed.
  String get text => [
    for (final part in SheetPart.values) ...[
      count(part).text.trim(),
      points(part).text.trim(),
    ],
  ].join('|');

  bool get isEmpty => text.replaceAll('|', '').isEmpty;

  /// Fills in the usual numbers of the subject, unless the teacher typed
  /// their own.
  void suggest({required bool math}) {
    final last = _suggested;
    if (!isEmpty && (last == null || text != _textOf(last))) return;
    final next = suggestedPartStructure(math: math);
    _write(next);
    _suggested = next;
  }

  void load(PartStructure stored) {
    _write(stored);
    _suggested = null;
  }

  void _write(PartStructure s) {
    for (final part in SheetPart.values) {
      count(part).text = '${s.counts.of(part)}';
      points(part).text = formatScore(s.points.of(part));
    }
  }

  static String _textOf(PartStructure s) => [
    for (final part in SheetPart.values) ...[
      '${s.counts.of(part)}',
      formatScore(s.points.of(part)),
    ],
  ].join('|');

  /// Whether [part] has questions; its points matter only then.
  bool used(SheetPart part) => parseWhole(count(part).text) != 0;

  /// The numbers typed; null while one of them cannot be used.
  PartStructure? get value {
    for (final part in SheetPart.values) {
      if (validatePartCount(part, count(part).text) != null) return null;
      if (used(part) && validatePartPoints(points(part).text) != null) {
        return null;
      }
    }
    int countOf(SheetPart part) => parseWhole(count(part).text)!;
    // Points of an unused part are kept for when it is used again.
    double pointsOf(SheetPart part) =>
        validatePartPoints(points(part).text) == null
        ? parseDecimal(points(part).text)!
        : suggestedPartStructure(math: false).points.of(part);
    return (
      counts: SheetPartCounts(
        multipleChoice: countOf(SheetPart.multipleChoice),
        trueFalse: countOf(SheetPart.trueFalse),
        shortAnswer: countOf(SheetPart.shortAnswer),
      ),
      points: PartPoints(
        part1: pointsOf(SheetPart.multipleChoice),
        part2: pointsOf(SheetPart.trueFalse),
        part3: pointsOf(SheetPart.shortAnswer),
      ),
    );
  }

  /// [value] when the set as a whole can be saved with it.
  PartStructure? get valid {
    final s = value;
    return s == null || validatePartTotals(s) != null ? null : s;
  }

  void dispose() {
    for (final c in [..._counts.values, ..._points.values]) {
      c.dispose();
    }
  }
}

/// Count and points per question of Phần I, II, III and their total, which
/// is the max score of the set (US-58-AC1).
class ExamSetPartFields extends StatelessWidget {
  const ExamSetPartFields({
    super.key,
    required this.inputs,
    required this.onChanged,
    this.countsLocked = false,
  });

  final PartInputs inputs;
  final VoidCallback onChanged;

  /// A shuffled set keeps its questions.
  final bool countsLocked;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final structure = inputs.value;
    final problem = structure == null ? null : validatePartTotals(structure);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final part in SheetPart.values) ...[
          Text(examPartTitle(l10n, part), style: theme.textTheme.titleMedium),
          SizedBox(height: spacing.xs),
          _fields(context, l10n, part),
          SizedBox(height: spacing.md),
        ],
        Semantics(
          liveRegion: true,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: tokens.accentTint,
              borderRadius: BorderRadius.circular(spacing.radiusControl),
            ),
            child: Padding(
              padding: EdgeInsets.all(spacing.sm),
              child: Text(
                key: const Key('examSetPartsTotal'),
                structure == null
                    ? l10n.examPartsTotalUnknown
                    : l10n.examPartsTotal(
                        structure.counts.total,
                        formatScore(
                          structure.points.maxScore(structure.counts),
                        ),
                      ),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: tokens.onAccentTint,
                ),
              ),
            ),
          ),
        ),
        if (problem != null) ...[
          SizedBox(height: spacing.xs),
          FieldError(switch (problem) {
            PartTotalsError.empty => l10n.examPartsEmpty,
            PartTotalsError.tooManyPoints => l10n.examPartsTooManyPoints,
          }),
        ],
      ],
    );
  }

  Widget _fields(BuildContext context, AppLocalizations l10n, SheetPart part) {
    final spacing = BodeSpacing.of(context);
    final style = Theme.of(context).textTheme.titleLarge;
    final countText = inputs.count(part).text;
    final used = inputs.used(part);
    final count = LabeledTextField(
      key: Key('examPartCount.${part.name}'),
      label: l10n.examPartCountField,
      isRequired: true,
      controller: inputs.count(part),
      enabled: !countsLocked,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      textAlign: TextAlign.center,
      style: style,
      helperText: countsLocked
          ? l10n.examSetQuestionCountLocked
          : used
          ? l10n.examPartCountHint(part.maxQuestions)
          : l10n.examPartUnused,
      errorText: switch (validatePartCount(part, countText)) {
        null => null,
        PartCountError.missing => l10n.examPartCountRequired,
        PartCountError.tooMany => l10n.sheetPartTooManyQuestions(
          part.numeral,
          part.maxQuestions,
        ),
      },
      onChanged: (_) => onChanged(),
    );
    final points = LabeledTextField(
      key: Key('examPartPoints.${part.name}'),
      label: part == SheetPart.trueFalse
          ? l10n.examPartMaxPointsField
          : l10n.examPartPointsField,
      isRequired: used,
      controller: inputs.points(part),
      enabled: used,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.next,
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
      textAlign: TextAlign.center,
      style: style,
      errorText: used && validatePartPoints(inputs.points(part).text) != null
          ? l10n.examPartPointsInvalid
          : null,
      onChanged: (_) => onChanged(),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        if (constraints.maxWidth / scale < 340) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              count,
              SizedBox(height: spacing.sm),
              points,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: count),
            SizedBox(width: spacing.sm),
            Expanded(child: points),
          ],
        );
      },
    );
  }
}
