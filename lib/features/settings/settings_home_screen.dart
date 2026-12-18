import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_card.dart';
import '../../ui/app_top_bar.dart';

/// Root of the "Cài đặt" tab (T01). Only the entries built so far are listed;
/// the rest of T01 comes with US-34.
class SettingsHomeScreen extends StatelessWidget {
  const SettingsHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    return Scaffold(
      appBar: buildRootAppBar(context, title: l10n.tabSettings),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(spacing.screenPaddingX),
          children: [
            Padding(
              padding: EdgeInsets.only(left: spacing.xxs, bottom: spacing.xs),
              child: Semantics(
                header: true,
                child: Text(
                  l10n.settingsSectionPrinting,
                  style: theme.textTheme.labelSmall!.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            AppCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                key: const Key('settingsPrintHeader'),
                leading: Icon(
                  Icons.description_outlined,
                  color: tokens.primary,
                ),
                title: Text(l10n.printHeaderTitle),
                trailing: Icon(Icons.chevron_right, color: tokens.textMuted),
                onTap: () => context.push(AppRoutes.printHeader),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
