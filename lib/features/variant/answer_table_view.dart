import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/theme.dart';
import '../../domain/exam_parts.dart' show SheetPart;
import '../../domain/variant.dart' show scoreAllMark;
import '../../domain/variant_preview.dart';
import '../../l10n/app_localizations.dart';
import 'answer_cell_text.dart';

/// Opens the system share sheet for PNG pages. [origin] anchors the iPad
/// popover.
typedef ImageSharerFn = Future<void> Function(
  List<Uint8List> pngs,
  List<String> fileNames,
  Rect? origin,
);

/// Shares through `share_plus` (Android: ACTION_SEND; iOS: share sheet).
/// The files stay on the device until the teacher picks where they go.
final imageSharerProvider = Provider<ImageSharerFn>(
  (ref) => (pngs, fileNames, origin) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [
          for (final png in pngs) XFile.fromData(png, mimeType: 'image/png'),
        ],
        fileNameOverrides: fileNames,
        sharePositionOrigin: origin,
      ),
    );
  },
);

/// Codes that fit the width before the table scrolls sideways (US-18-AC2).
const answerTableVisibleCodes = 6;

/// Answers of every code (S11): a row per question, a column per code, and a
/// heading row above each part of a "3 phần" set (US-59). More than
/// [answerTableVisibleCodes] codes scroll sideways while the question column
/// stays pinned on the left (US-18-AC2).
class AnswerTableView extends StatelessWidget {
  const AnswerTableView({super.key, required this.table});

  final AnswerTable table;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final scaler = MediaQuery.textScalerOf(context);
    final bodyLine = theme.textTheme.bodyLarge?.fontSize ?? 16;
    final rowHeight = math.max(
      spacing.touchMin,
      scaler.scale(bodyLine * 1.5) + spacing.xs,
    );
    final divider = BorderSide(color: tokens.border);

    Widget cell(
      Widget? child, {
      required double width,
      bool header = false,
      bool last = false,
      AlignmentGeometry alignment = Alignment.center,
    }) => Container(
      width: width,
      height: rowHeight,
      alignment: alignment,
      padding: EdgeInsets.symmetric(horizontal: spacing.xs),
      decoration: BoxDecoration(
        color: header ? tokens.primaryTint : tokens.surface,
        border: last ? null : Border(bottom: divider),
      ),
      child: child == null
          ? null
          : FittedBox(fit: BoxFit.scaleDown, child: child),
    );

    // Rows of the grid; a null row number is the heading of its section.
    final rows = [
      for (final section in table.sections) ...[
        if (section.part != null) (section: section, row: null),
        for (var r = 0; r < section.questionCount; r++)
          (section: section, row: r),
      ],
    ];
    final grid = LayoutBuilder(
      builder: (context, constraints) {
        final questionWidth = math.min(
          scaler.scale(spacing.xxl + spacing.lg),
          constraints.maxWidth * 0.3,
        );
        // The pinned column has a 1 px border on its right.
        final codesWidth = constraints.maxWidth - questionWidth - divider.width;
        final codeWidth = math.max(
          // "Đ S Đ S" needs more room than a letter.
          scaler.scale(
            table.hasParts ? spacing.xxl + spacing.xl : spacing.xl + spacing.xs,
          ),
          codesWidth /
              math.max(
                1,
                math.min(table.codes.length, answerTableVisibleCodes),
              ),
        );
        final questionColumn = Column(
          key: const Key('answerTableQuestions'),
          children: [
            cell(
              Text(
                l10n.answerTableQuestionHeader,
                style: theme.textTheme.titleSmall,
              ),
              width: questionWidth,
              header: true,
              alignment: AlignmentDirectional.centerStart,
            ),
            for (final (i, (:section, :row)) in rows.indexed)
              cell(
                row == null
                    ? Semantics(
                        header: true,
                        child: Text(
                          l10n.examPartName(section.part!.numeral),
                          key: ValueKey(
                            'answerTablePart-${section.part!.name}',
                          ),
                          style: theme.textTheme.titleSmall,
                        ),
                      )
                    : Text(
                        l10n.answerTableRow(row + 1),
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: tokens.textMuted,
                        ),
                      ),
                width: questionWidth,
                header: row == null,
                last: i == rows.length - 1,
                alignment: AlignmentDirectional.centerStart,
              ),
          ],
        );
        final codeColumns = Row(
          children: [
            for (final (c, code) in table.codes.indexed)
              Column(
                key: ValueKey('answerTableCode-$code'),
                children: [
                  cell(
                    Text(
                      '$code',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: tokens.primary,
                      ),
                    ),
                    width: codeWidth,
                    header: true,
                  ),
                  for (final (i, (:section, :row)) in rows.indexed)
                    cell(
                      row == null
                          ? null
                          : Text(
                              answerCellText(l10n, section.cell(row, c)),
                              key: ValueKey(switch (section.part) {
                                null => 'answerTableCell-$row-$code',
                                final part =>
                                  'answerTableCell-${part.name}-$row-$code',
                              }),
                              style: theme.textTheme.titleMedium,
                            ),
                      width: codeWidth,
                      header: row == null,
                      last: i == rows.length - 1,
                    ),
                ],
              ),
          ],
        );
        return DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            border: Border.fromBorderSide(divider),
            borderRadius: BorderRadius.circular(spacing.radiusControl),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(spacing.radiusControl),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(border: Border(right: divider)),
                  child: questionColumn,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    key: const Key('answerTableScroll'),
                    scrollDirection: Axis.horizontal,
                    child: codeColumns,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    final withVerdicts = table.sections.any(
      (s) => s.part == SheetPart.trueFalse,
    );
    if (!table.hasScoreAll && !withVerdicts) return grid;
    final noteStyle = theme.textTheme.bodySmall?.copyWith(
      color: tokens.textMuted,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        grid,
        if (withVerdicts) ...[
          SizedBox(height: spacing.xs),
          Text(l10n.answerTableVerdictsNote, style: noteStyle),
        ],
        // A "cho điểm mọi bài" question shows [scoreAllMark] (US-28-AC4).
        if (table.hasScoreAll) ...[
          SizedBox(height: spacing.xs),
          Text(
            l10n.answerKeyScoreAllNote(scoreAllMark),
            key: const Key('answerTableScoreAllNote'),
            style: noteStyle,
          ),
        ],
      ],
    );
  }
}
