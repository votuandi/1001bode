import 'dart:ui' as ui;

import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../domain/exam_statistics.dart';
import '../../domain/question_draft.dart';
import '../../domain/results.dart';
import '../../domain/scoring.dart';
import '../../l10n/app_localizations.dart';
import '../question_editor/illustration_widgets.dart';
import 'score_export_sheet.dart';

class ExamStatisticsView extends ConsumerStatefulWidget {
  const ExamStatisticsView({
    super.key,
    required this.examSetId,
    required this.sheets,
    required this.onBack,
  });
  final String examSetId;
  final List<GradedSubmission> sheets;
  final VoidCallback onBack;
  @override
  ConsumerState<ExamStatisticsView> createState() => _ExamStatisticsViewState();
}

class _ExamStatisticsViewState extends ConsumerState<ExamStatisticsView> {
  final _summary = GlobalKey();

  Future<void> _share(BuildContext button) async {
    final l = AppLocalizations.of(context)!;
    try {
      final box = button.findRenderObject()! as RenderBox;
      final origin = box.localToGlobal(Offset.zero) & box.size;
      final boundary =
          _summary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await boundary.toImage(pixelRatio: 2);
      try {
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        if (mounted) {
          await ref.read(scoreFileSharerProvider)(
            bytes!.buffer.asUint8List(),
            'thong-ke.png',
            'image/png',
            origin,
          );
        }
      } finally {
        image.dispose();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.statsShareError)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final s = BodeSpacing.of(context);
    final theme = Theme.of(context);
    final id = widget.examSetId;
    final questions = ref.watch(examSetQuestionsProvider(id));
    final variants = ref.watch(examSetVariantsProvider(id));
    final back = TextButton.icon(
      onPressed: widget.onBack,
      icon: const Icon(Icons.arrow_back),
      label: Text(l.statsList),
    );
    if (questions.hasError || variants.hasError) {
      return ListView(
        children: [
          back,
          Text(l.resultsLoadFailed),
          TextButton(
            onPressed: () {
              ref.invalidate(examSetQuestionsProvider(id));
              ref.invalidate(examSetVariantsProvider(id));
            },
            child: Text(l.exportRetry),
          ),
        ],
      );
    }
    if (questions.value == null || variants.value == null) {
      return Column(children: [back, const CircularProgressIndicator()]);
    }
    final original = {for (final q in questions.value!) q.question.position: q};
    final stats = ExamStatistics.compute(
      original.keys.toSet(),
      variants.value!,
      widget.sheets.map((row) => row.submission),
    );
    Widget heading(String title) => Padding(
      padding: EdgeInsets.symmetric(vertical: s.sm),
      child: Text(title, style: theme.textTheme.titleMedium),
    );
    Widget row(QuestionStatistics q, {bool hardest = false}) {
      final item = original[q.position];
      if (item == null) return Text(l.resultsLoadFailed);
      final options = {
        for (final option in item.options) option.originalIndex: option,
      };
      final wrong = q.commonWrong;
      final title = l.statsRate(
        q.position + 1,
        (100 * q.correct / stats.count).round(),
      );
      return ListTile(
        key: Key('${hardest ? 'hardest' : 'original'}-${q.position}'),
        contentPadding: EdgeInsets.zero,
        title: Text(title),
        subtitle: wrong == null
            ? null
            : Text(
                l.statsWrong(
                  optionLetter(wrong),
                  options[wrong]?.content ??
                      l.statsMissingOption(optionLetter(wrong)),
                ),
              ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => showModalBottomSheet<void>(
          context: context,
          useSafeArea: true,
          isScrollControlled: true,
          showDragHandle: true,
          builder: (context) => ListView(
            shrinkWrap: true,
            padding: EdgeInsets.all(s.md),
            children: [
              heading(title),
              if (item.question.passage case final passage?) Text(passage),
              ..._content(item.question.content, item.question.imagePath, s),
              for (var i = 0; i < 4; i++) ...[
                const Divider(),
                Text(
                  l.statsChoice(
                    optionLetter(i),
                    (100 * q.choices[i] / stats.count).round(),
                  ),
                  style: theme.textTheme.titleSmall,
                ),
                if (options[i] case final option?)
                  ..._content(option.content, option.imagePath, s)
                else
                  Text(l.statsMissingOption(optionLetter(i))),
              ],
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: EdgeInsets.all(s.screenPaddingX),
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          children: [
            back,
            if (stats.count > 0)
              Builder(
                builder: (button) => TextButton.icon(
                  onPressed: () => _share(button),
                  icon: const Icon(Icons.share_outlined),
                  label: Text(l.exportShare),
                ),
              ),
          ],
        ),
        // Only aggregate numbers are shared. Question text and student data
        // are outside this boundary.
        RepaintBoundary(
          key: _summary,
          child: ColoredBox(
            color: theme.colorScheme.surface,
            child: Padding(
              padding: EdgeInsets.all(s.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (stats.review > 0)
                    Text(
                      l.statsReview(stats.review),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  if (stats.incomplete > 0)
                    Text(l.statsIncomplete(stats.incomplete)),
                  if (stats.count == 0)
                    Text(l.statsEmpty)
                  else ...[
                    heading(l.statsDistribution(stats.count)),
                    _Distribution(stats.distribution),
                    heading(l.statsAverage),
                    for (final e in stats.averages.entries)
                      Text(l.statsCode(e.key, formatAverage(e.value))),
                  ],
                ],
              ),
            ),
          ),
        ),
        if (stats.count > 0) ...[
          heading(l.statsHardest),
          for (final q in stats.hardest) row(q, hardest: true),
          heading(l.statsOriginal),
          for (final q in stats.questions) row(q),
        ],
      ],
    );
  }

  List<Widget> _content(String text, String? path, BodeSpacing s) => [
    if (text.isNotEmpty) Text(text),
    if (path != null)
      SizedBox(
        height: s.xxl * 3,
        child: StoredImage(path: path, fit: BoxFit.contain),
      ),
  ];
}

class _Distribution extends StatelessWidget {
  const _Distribution(this.scores);
  final Map<double, int> scores;
  @override
  Widget build(BuildContext context) {
    final s = BodeSpacing.of(context);
    final l = AppLocalizations.of(context)!;
    final max = scores.values.reduce((a, b) => a > b ? a : b);
    return Wrap(
      spacing: s.sm,
      runSpacing: s.xs,
      crossAxisAlignment: WrapCrossAlignment.end,
      children: [
        for (final e in scores.entries)
          Semantics(
            label: l.statsBar(formatScore(e.key), e.value),
            excludeSemantics: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${e.value}'),
                SizedBox(
                  width: s.lg,
                  height: s.xxl * 2 * e.value / max,
                  child: ColoredBox(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                Text(formatScore(e.key)),
              ],
            ),
          ),
      ],
    );
  }
}
