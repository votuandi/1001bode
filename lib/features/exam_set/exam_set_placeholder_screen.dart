import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/app_top_bar.dart';
import '../../ui/empty_state.dart';

/// Stand-in for the question list of a set, which US-11 and US-13 build.
class ExamSetPlaceholderScreen extends StatelessWidget {
  const ExamSetPlaceholderScreen.questions({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: buildAppBar(context, title: l10n.examSetQuestionsTitle),
      body: SafeArea(
        child: EmptyState(
          icon: Icons.construction_outlined,
          title: l10n.comingSoonTitle,
          message: l10n.examSetQuestionsComingSoon,
        ),
      ),
    );
  }
}
