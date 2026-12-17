import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/app_top_bar.dart';
import '../../ui/empty_state.dart';

/// Stand-in for screens later stories build: the new-set form (US-10) and
/// the question list of a set (US-13).
class ExamSetPlaceholderScreen extends StatelessWidget {
  const ExamSetPlaceholderScreen.newSet({super.key}) : _questions = false;

  const ExamSetPlaceholderScreen.questions({super.key}) : _questions = true;

  final bool _questions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: buildAppBar(
        context,
        title: _questions ? l10n.examSetQuestionsTitle : l10n.examSetNew,
      ),
      body: SafeArea(
        child: EmptyState(
          icon: Icons.construction_outlined,
          title: l10n.comingSoonTitle,
          message: _questions
              ? l10n.examSetQuestionsComingSoon
              : l10n.examSetFormComingSoon,
        ),
      ),
    );
  }
}
