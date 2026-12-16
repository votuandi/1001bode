import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../../ui/app_top_bar.dart';
import '../../ui/empty_state.dart';

/// Root of the "Cài đặt" tab; placeholder until US-34.
class SettingsHomeScreen extends StatelessWidget {
  const SettingsHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: buildRootAppBar(context, title: l10n.tabSettings),
      body: SafeArea(
        child: EmptyState(
          icon: Icons.settings_outlined,
          title: l10n.comingSoonTitle,
          message: l10n.settingsComingSoonMessage,
        ),
      ),
    );
  }
}
