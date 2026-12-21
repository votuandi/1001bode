import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../data/repositories/tag_repository.dart';
import '../../domain/exam_set.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_button.dart';
import '../../ui/tag_picker.dart';
import '../../ui/undo_snack_bar.dart';
import 'bank_tags.dart';

Future<bool> showSaveToBank(
  BuildContext context,
  WidgetRef ref,
  ExamSet set, {
  Set<String>? selection,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final repo = ref.read(questionBankRepositoryProvider);
  final exams = ref.read(examSetRepositoryProvider);
  final tags = ref.read(tagRepositoryProvider);
  try {
    final ids =
        selection ??
        {for (final row in await exams.getQuestions(set.id)) row.question.id};
    if (ids.isEmpty) {
      if (context.mounted) {
        showInfoSnackBar(context, l10n.questionListEmptyTitle);
      }
      return false;
    }
    final duplicates = await repo.countInBank(set.id, ids);
    final initial = await tags.watchExamSetTagIds(set.id).first;
    final groups = await tags.watchTagGroups().first;
    final allowed = {
      for (final g in groups)
        if (g.group.forQuestions)
          for (final t in g.tags) t.id,
    };
    if (!context.mounted) return false;
    final saved = await showModalBottomSheet<List<String>>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _SaveSheet(
        exam: set,
        ids: ids,
        duplicates: duplicates,
        initial: initial.intersection(allowed),
      ),
    );
    if (saved == null || !context.mounted) return false;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.saveBankDone(saved.length)),
          action: SnackBarAction(
            label: l10n.saveBankView,
            onPressed: () {
              if (context.mounted) {
                context.push(AppRoutes.bankSaved, extra: saved.toSet());
              }
            },
          ),
        ),
      );
    return true;
  } catch (_) {
    if (context.mounted) showInfoSnackBar(context, l10n.bankActionFailed);
    return false;
  }
}

class _SaveSheet extends ConsumerStatefulWidget {
  const _SaveSheet({
    required this.exam,
    required this.ids,
    required this.duplicates,
    required this.initial,
  });
  final ExamSet exam;
  final Set<String> ids;
  final int duplicates;
  final Set<String> initial;
  @override
  ConsumerState<_SaveSheet> createState() => _SaveSheetState();
}

class _SaveSheetState extends ConsumerState<_SaveSheet> {
  late var _tags = widget.initial;
  bool _again = false;
  bool _busy = false;
  bool _failed = false;

  Future<void> _pick() async {
    final result = await showTagPicker(
      context,
      target: TagTarget.bankQuestion,
      itemTagIds: [_tags],
    );
    if (mounted && result != null) {
      setState(() => _tags = result.applyTo(_tags));
    }
  }

  Future<void> _save() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final saved = await ref
          .read(questionBankRepositoryProvider)
          .saveFromExamSet(
            widget.exam.id,
            widget.ids,
            tagIds: _tags,
            includeDuplicates: _again,
          );
      if (mounted) Navigator.pop(context, saved);
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _failed = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final s = BodeSpacing.of(context);
    final colors = BodeColorTokens.of(context);
    final count = widget.ids.length;
    final fresh = count - widget.duplicates;
    final total = _again ? count : fresh;
    return PopScope(
      canPop: !_busy,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(s.screenPaddingX),
          child: AbsorbPointer(
            absorbing: _busy,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.saveBankTitle(count), style: theme.textTheme.titleLarge),
                Text(l.saveBankFrom(widget.exam.title)),
                SizedBox(height: s.lg),
                Text(l.saveBankTags(count), style: theme.textTheme.titleMedium),
                SizedBox(height: s.xs),
                BankTags(
                  tagIds: _tags,
                  onAdd: _pick,
                  onRemove: (id) => setState(() => _tags.remove(id)),
                ),
                Text(l.saveBankHint, style: theme.textTheme.bodySmall),
                if (widget.duplicates > 0) ...[
                  SizedBox(height: s.md),
                  Material(
                    color: colors.reviewTint,
                    borderRadius: BorderRadius.circular(s.radiusControl),
                    child: Padding(
                      padding: EdgeInsets.all(s.sm),
                      child: Text(
                        l.saveBankDuplicates(widget.duplicates),
                        style: theme.textTheme.bodyMedium!.copyWith(
                          color: colors.review,
                        ),
                      ),
                    ),
                  ),
                  RadioGroup<bool>(
                    groupValue: _again,
                    onChanged: (v) => setState(() => _again = v ?? false),
                    child: Column(
                      children: [
                        RadioListTile<bool>(
                          value: false,
                          title: Text(l.saveBankSkip),
                          subtitle: Text(l.saveBankOnly(fresh)),
                        ),
                        RadioListTile<bool>(
                          value: true,
                          title: Text(l.saveBankAgain),
                        ),
                      ],
                    ),
                  ),
                ],
                if (_failed)
                  Text(
                    l.bankActionFailed,
                    style: theme.textTheme.bodyMedium!.copyWith(
                      color: theme.colorScheme.error,
                    ),
                  ),
                SizedBox(height: s.md),
                AppButton(
                  label: l.saveBankButton(total),
                  loading: _busy,
                  onPressed: total == 0 ? null : _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
