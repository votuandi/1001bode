import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/question.dart';
import '../../l10n/app_localizations.dart';

typedef GroupInput = ({String passage, int count, bool shuffle});

class QuestionGroupDialog extends StatefulWidget {
  const QuestionGroupDialog({super.key, required this.limit, this.group});
  final int limit;
  final Question? group;
  @override
  State<QuestionGroupDialog> createState() => _QuestionGroupDialogState();
}

class _QuestionGroupDialogState extends State<QuestionGroupDialog> {
  late String passage = widget.group?.passage ?? '';
  late bool shuffle = widget.group?.shuffleWithinGroup ?? false;
  late int count = widget.group != null ? 0 : 4.clamp(2, widget.limit);
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = BodeSpacing.of(context);
    final editing = widget.group != null;
    final valid =
        passage.trim().isNotEmpty &&
        (editing || count >= 2 && count <= widget.limit);
    return AlertDialog(
      scrollable: true,
      title: Text(editing ? l10n.questionPassage : l10n.addQuestionGroup),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextFormField(
            initialValue: passage,
            minLines: 3,
            maxLines: 6,
            decoration: InputDecoration(labelText: l10n.questionPassage),
            onChanged: (v) => setState(() => passage = v),
          ),
          if (!editing) ...[
            SizedBox(height: spacing.sm),
            TextFormField(
              initialValue: count.toString(),
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.groupCount,
                helperText: l10n.groupCountHint(widget.limit),
              ),
              onChanged: (v) => setState(() => count = int.tryParse(v) ?? 0),
            ),
          ],
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.shuffleWithinGroup),
            value: shuffle,
            onChanged: (v) => setState(() => shuffle = v),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          onPressed: valid
              ? () => Navigator.pop(context, (
                  passage: passage,
                  count: count,
                  shuffle: shuffle,
                ))
              : null,
          child: Text(editing ? l10n.actionSave : l10n.createQuestionGroup),
        ),
      ],
    );
  }
}
