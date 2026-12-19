import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/theme.dart';
import '../../domain/variant.dart' show scoreAllMark;
import '../../domain/variant_preview.dart';
import '../../l10n/app_localizations.dart';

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

/// Answer letters of every code (S11): a row per question, a column per
/// code. More than [answerTableVisibleCodes] codes scroll sideways while the
/// question column stays pinned on the left (US-18-AC2).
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
      Widget child, {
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
      child: FittedBox(fit: BoxFit.scaleDown, child: child),
    );

    final rows = table.questionCount;
    final grid = LayoutBuilder(
      builder: (context, constraints) {
        final questionWidth = math.min(
          scaler.scale(spacing.xxl + spacing.lg),
          constraints.maxWidth * 0.3,
        );
        // The pinned column has a 1 px border on its right.
        final codesWidth = constraints.maxWidth - questionWidth - divider.width;
        final codeWidth = math.max(
          scaler.scale(spacing.xl + spacing.xs),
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
            for (var r = 0; r < rows; r++)
              cell(
                Text(
                  l10n.answerTableRow(r + 1),
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: tokens.textMuted,
                  ),
                ),
                width: questionWidth,
                last: r == rows - 1,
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
                  for (var r = 0; r < rows; r++)
                    cell(
                      Text(
                        table.letter(r, c),
                        key: ValueKey('answerTableCell-$r-$code'),
                        style: theme.textTheme.titleMedium,
                      ),
                      width: codeWidth,
                      last: r == rows - 1,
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
    if (!table.hasScoreAll) return grid;
    // A "cho điểm mọi bài" question shows [scoreAllMark] (US-28-AC4).
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        grid,
        SizedBox(height: spacing.xs),
        Text(
          l10n.answerKeyScoreAllNote(scoreAllMark),
          key: const Key('answerTableScoreAllNote'),
          style: theme.textTheme.bodySmall?.copyWith(color: tokens.textMuted),
        ),
      ],
    );
  }
}
