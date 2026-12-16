import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/app_top_bar.dart';
import '../../ui/empty_state.dart';

/// Root of the "Chấm bài" tab; placeholder until US-23.
class GradingHomeScreen extends StatelessWidget {
  const GradingHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: buildRootAppBar(context, title: l10n.tabGrading),
      body: SafeArea(
        child: EmptyState(
          icon: Icons.photo_camera_outlined,
          title: l10n.comingSoonTitle,
          message: l10n.gradingComingSoonMessage,
        ),
      ),
    );
  }
}
