import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/exam_header.dart';
import '../../l10n/app_localizations.dart';

/// The top of a printed exam (T02): school on the left, exam on the right,
/// then the name line and the variant code. Lines come from
/// [buildExamHeader], so a blank field leaves no row (US-19-AC1), and every
/// line wraps inside its column instead of overflowing (US-19-AC2).
class ExamHeaderPreview extends StatelessWidget {
  const ExamHeaderPreview({
    super.key,
    required this.header,
    required this.variantCode,
  });

  final ExamHeader header;
  final int variantCode;

  /// Width, in unscaled logical pixels, below which the two columns stack.
  static const _minSideBySideWidth = 280.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final l10n = AppLocalizations.of(context)!;
    final base = theme.textTheme.bodySmall!.copyWith(color: tokens.text);

    return Container(
      key: const Key('examHeaderPreview'),
      padding: EdgeInsets.symmetric(
        horizontal: spacing.sm,
        vertical: spacing.sm + spacing.xxs / 2,
      ),
      decoration: BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(spacing.radiusCard),
        border: Border.all(color: tokens.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!header.isEmpty)
            LayoutBuilder(
              builder: (context, constraints) {
                final left = _Column(
                  key: const Key('examHeaderLeft'),
                  lines: header.left,
                  base: base,
                );
                final right = _Column(
                  key: const Key('examHeaderRight'),
                  lines: header.right,
                  base: base,
                );
                final scale = MediaQuery.textScalerOf(context).scale(1);
                // Side by side as on paper; stacked when a narrow screen or
                // large system text would leave a column too thin for one
                // uppercased word (US-19-AC2).
                if (constraints.maxWidth / scale < _minSideBySideWidth) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      left,
                      if (header.left.isNotEmpty && header.right.isNotEmpty)
                        SizedBox(height: spacing.xs),
                      right,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: left),
                    SizedBox(width: spacing.xs),
                    Expanded(child: right),
                  ],
                );
              },
            ),
          if (!header.isEmpty) SizedBox(height: spacing.sm),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: spacing.xs,
            runSpacing: spacing.xs,
            children: [
              Text(l10n.examHeaderStudent, style: base),
              DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: tokens.text),
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: spacing.xs,
                    vertical: spacing.xxs / 2,
                  ),
                  child: Text(
                    l10n.examHeaderVariantCode(variantCode),
                    style: base.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Column extends StatelessWidget {
  const _Column({super.key, required this.lines, required this.base});

  final List<HeaderLine> lines;
  final TextStyle base;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final caption = Theme.of(context).textTheme.labelSmall!
        .copyWith(color: base.color);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final line in lines)
          Text(
            examHeaderLineText(l10n, line),
            textAlign: TextAlign.center,
            style: switch (line.kind) {
              HeaderLineKind.school || HeaderLineKind.examPeriod =>
                base.copyWith(fontWeight: FontWeight.w700),
              HeaderLineKind.group => caption,
              HeaderLineKind.duration => caption.copyWith(
                fontStyle: FontStyle.italic,
              ),
              _ => base,
            },
          ),
      ],
    );
  }
}

/// Printed wording of a header [line]; the preview and the PDF (US-20) share
/// it so the paper reads like the preview.
String examHeaderLineText(AppLocalizations l10n, HeaderLine line) =>
    switch (line.kind) {
      HeaderLineKind.department ||
      HeaderLineKind.school ||
      HeaderLineKind.examPeriod => line.text.toUpperCase(),
      HeaderLineKind.group => line.text,
      HeaderLineKind.subject => switch ((line.text, line.grade)) {
        ('', final int grade) => l10n.examHeaderGrade(grade),
        (final subject, final int grade) => l10n.examHeaderSubjectGrade(
          subject,
          grade,
        ),
        (final subject, null) => l10n.examHeaderSubject(subject),
      },
      HeaderLineKind.schoolYear => l10n.examHeaderSchoolYear(line.text),
      HeaderLineKind.duration => l10n.examHeaderDuration(line.text),
    };
