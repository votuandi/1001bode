import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_top_bar.dart';
import '../../ui/empty_state.dart';
import '../dev/dev_menu_button.dart';

/// Root of the "Bộ đề" tab. Lists exam sets from the repository stream; the
/// designed list (S02) arrives with US-09.
class ExamSetsHomeScreen extends ConsumerWidget {
  const ExamSetsHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final examSets = ref.watch(examSetsProvider);
    return Scaffold(
      appBar: buildRootAppBar(
        context,
        title: l10n.tabExamSets,
        actions: const [DevMenuButton()],
      ),
      body: SafeArea(
        child: switch (examSets) {
          AsyncData(value: final sets) when sets.isNotEmpty => ListView(
            key: const Key('examSetList'),
            children: [
              for (final set in sets)
                ListTile(key: ValueKey(set.id), title: Text(set.title)),
            ],
          ),
          AsyncError() => EmptyState(
            icon: Icons.error_outline,
            title: l10n.examSetsLoadError,
            message: l10n.examSetsLoadErrorMessage,
          ),
          AsyncData() => EmptyState(
            icon: Icons.description_outlined,
            title: l10n.examSetsEmptyTitle,
            message: l10n.examSetsEmptyMessage,
          ),
          _ => const SizedBox.shrink(),
        },
      ),
    );
  }
}
