import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/theme.dart';
import '../../domain/exam_set.dart';
import '../../domain/export_file_name.dart';
import '../../domain/results.dart';
import '../../domain/score_export.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_button.dart';

/// What the teacher picked in "Xuất điểm".
class ScoreExportChoice {
  const ScoreExportChoice({required this.format, required this.withAnswers});

  final ScoreExportFormat format;
  final bool withAnswers;
}

/// Opens the system share sheet for one file. [origin] anchors the iPad
/// popover.
typedef ScoreFileSharerFn = Future<void> Function(
  Uint8List bytes,
  String fileName,
  String mimeType,
  Rect? origin,
);

/// Shares through `share_plus`. The file stays on the device until the
/// teacher picks where it goes (AGENTS.md rule 7).
final scoreFileSharerProvider = Provider<ScoreFileSharerFn>(
  (ref) => (bytes, fileName, mimeType, origin) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, mimeType: mimeType, name: fileName)],
        fileNameOverrides: [fileName],
        sharePositionOrigin: origin,
      ),
    );
  },
);

/// The "Xuất điểm" bottom sheet (DS-07). [questionCount] is the number of
/// answer columns the switch adds. Returns null when dismissed.
Future<ScoreExportChoice?> showScoreExportSheet(
  BuildContext context, {
  required int questionCount,
}) => showModalBottomSheet<ScoreExportChoice>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (context) => ScoreExportSheet(questionCount: questionCount),
);

class ScoreExportSheet extends StatefulWidget {
  const ScoreExportSheet({super.key, required this.questionCount});

  final int questionCount;

  @override
  State<ScoreExportSheet> createState() => _ScoreExportSheetState();
}

class _ScoreExportSheetState extends State<ScoreExportSheet> {
  var _format = ScoreExportFormat.xlsx;
  var _withAnswers = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    final tokens = BodeColorTokens.of(context);
    Widget option(ScoreExportFormat format, String title, String hint) =>
        RadioListTile<ScoreExportFormat>(
          key: Key('scoreExport-${format.name}'),
          contentPadding: EdgeInsets.zero,
          value: format,
          title: Text(title),
          subtitle: Text(
            hint,
            style: theme.textTheme.bodySmall?.copyWith(color: tokens.textMuted),
          ),
        );
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(spacing.lg, 0, spacing.lg, spacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.scoreExportTitle, style: theme.textTheme.titleLarge),
          SizedBox(height: spacing.xs),
          Semantics(
            label: l10n.scoreExportFormat,
            container: true,
            child: RadioGroup<ScoreExportFormat>(
              groupValue: _format,
              onChanged: (f) {
                if (f != null) setState(() => _format = f);
              },
              child: Column(
                children: [
                  option(
                    ScoreExportFormat.xlsx,
                    l10n.scoreExportXlsx,
                    l10n.scoreExportXlsxHint,
                  ),
                  option(
                    ScoreExportFormat.csv,
                    l10n.scoreExportCsv,
                    l10n.scoreExportCsvHint,
                  ),
                ],
              ),
            ),
          ),
          SwitchListTile(
            key: const Key('scoreExportWithAnswers'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.scoreExportWithAnswers),
            subtitle: Text(
              l10n.scoreExportWithAnswersHint(widget.questionCount),
              style: theme.textTheme.bodySmall?.copyWith(
                color: tokens.textMuted,
              ),
            ),
            value: _withAnswers,
            onChanged: widget.questionCount == 0
                ? null
                : (v) => setState(() => _withAnswers = v),
          ),
          SizedBox(height: spacing.sm),
          AppButton(
            key: const Key('scoreExportSubmit'),
            label: l10n.scoreExportSubmit,
            icon: Icons.download_outlined,
            expand: true,
            onPressed: () => Navigator.of(context).pop(
              ScoreExportChoice(format: _format, withAnswers: _withAnswers),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Còn n bài cần xem lại. Vẫn xuất?" (US-29-AC3). True to go on.
Future<bool> confirmExportWithReview(BuildContext context, int count) async {
  final l10n = AppLocalizations.of(context)!;
  final go = await showDialog<bool>(
    context: context,
    useRootNavigator: true,
    builder: (context) => AlertDialog(
      key: const Key('scoreExportReviewDialog'),
      content: Text(l10n.scoreExportReviewWarning(count)),
      actions: [
        TextButton(
          key: const Key('scoreExportReviewCancel'),
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l10n.actionCancel),
        ),
        TextButton(
          key: const Key('scoreExportReviewConfirm'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l10n.scoreExportReviewConfirm),
        ),
      ],
    ),
  );
  return go ?? false;
}

/// The texts of the file, from [l10n].
ScoreExportLabels scoreExportLabels(AppLocalizations l10n) => ScoreExportLabels(
  index: l10n.scoreExportColumnIndex,
  studentCode: l10n.scoreExportColumnStudent,
  name: l10n.scoreExportColumnName,
  variantCode: l10n.scoreExportColumnVariant,
  correctCount: l10n.scoreExportColumnCorrect,
  score: l10n.scoreExportColumnScore,
  status: l10n.scoreExportColumnStatus,
  scannedAt: l10n.scoreExportColumnTime,
  question: l10n.scoreExportColumnQuestion,
  statusAuto: l10n.resultsStatusAuto,
  statusReview: l10n.resultsStatusReview,
  statusEdited: l10n.resultsStatusEdited,
  multiple: l10n.scoreExportMultiple,
  sheetName: l10n.scoreExportSheetName,
);

/// The exported file: name such as "KiemTra15Phut_Toan_Lop10_diem.xlsx"
/// and its bytes.
({String fileName, Uint8List bytes}) buildScoreFile(
  ExamSet set,
  List<GradedSubmission> sheets,
  ScoreExportChoice choice,
  AppLocalizations l10n, {
  Map<String, String> names = const {},
}) {
  final table = buildScoreTable(
    sheets,
    labels: scoreExportLabels(l10n),
    names: names,
    absentLabel: l10n.classAbsent,
    withAnswers: choice.withAnswers,
  );
  final bytes = switch (choice.format) {
    ScoreExportFormat.xlsx => encodeScoreXlsx(
      table,
      sheetName: l10n.scoreExportSheetName,
    ),
    ScoreExportFormat.csv => encodeScoreCsv(table),
  };
  final name =
      '${exportFileStem(set)}_${l10n.scoreExportFileSuffix}.'
      '${choice.format.extension}';
  return (fileName: name, bytes: bytes);
}
