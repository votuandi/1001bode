import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/app_top_bar.dart';
import '../../ui/empty_state.dart';
import '../dev/dev_menu_button.dart';

/// Root of the "Bộ đề" tab. The exam set list arrives with US-09; until then
/// it shows the empty state.
class ExamSetsHomeScreen extends StatelessWidget {
  const ExamSetsHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: buildRootAppBar(
        context,
        title: l10n.tabExamSets,
        actions: const [DevMenuButton()],
      ),
      body: SafeArea(
        child: EmptyState(
          icon: Icons.description_outlined,
          title: l10n.examSetsEmptyTitle,
          message: l10n.examSetsEmptyMessage,
        ),
      ),
    );
  }
}
