import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../domain/grading_feedback_settings.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_card.dart';
import '../../ui/app_top_bar.dart';

/// Root of the "Cài đặt" tab (T01). Only the entries built so far are listed;
/// the rest of T01 comes with US-34.
class SettingsHomeScreen extends ConsumerWidget {
  const SettingsHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    return Scaffold(
      appBar: buildRootAppBar(context, title: l10n.tabSettings),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(spacing.screenPaddingX),
          children: [
            _SectionHeader(l10n.settingsSectionPrinting),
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
            SizedBox(height: spacing.lg),
            _SectionHeader(l10n.settingsSectionGrading),
            const _GradingFeedbackCard(),
            SizedBox(height: spacing.lg),
            _SectionHeader(l10n.settingsSectionData),
            const _BackupEntry(),
            SizedBox(height: spacing.lg),
            _SectionHeader(l10n.settingsSectionHelp),
            AppCard(
              padding: EdgeInsets.zero,
              child: ListTile(
                key: const Key('settingsViewGuide'),
                leading: Icon(Icons.help_outline, color: tokens.primary),
                title: Text(l10n.settingsViewGuide),
                trailing: Icon(Icons.chevron_right, color: tokens.textMuted),
                onTap: () => context.push(AppRoutes.onboarding),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    return Padding(
      padding: EdgeInsets.only(left: spacing.xxs, bottom: spacing.xs),
      child: Semantics(
        header: true,
        child: Text(
          text,
          style: theme.textTheme.labelSmall!.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// "Âm báo khi chấm xong" and "Rung" (US-25-AC4), saved on every change.
class _GradingFeedbackCard extends ConsumerWidget {
  const _GradingFeedbackCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(gradingFeedbackSettingsProvider).value;
    void save(GradingFeedbackSettings next) =>
        ref.read(settingsRepositoryProvider).saveGradingFeedback(next);
    return AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          SwitchListTile(
            key: const Key('settingsGradingSound'),
            title: Text(l10n.settingsGradingSound),
            value: settings?.sound ?? true,
            onChanged: settings == null
                ? null
                : (on) => save(settings.copyWith(sound: on)),
          ),
          const Divider(height: 1),
          SwitchListTile(
            key: const Key('settingsGradingVibration'),
            title: Text(l10n.settingsGradingVibration),
            value: settings?.vibration ?? true,
            onChanged: settings == null
                ? null
                : (on) => save(settings.copyWith(vibration: on)),
          ),
        ],
      ),
    );
  }
}

/// "Sao lưu và khôi phục" with the date of the last backup (T01, US-32).
class _BackupEntry extends ConsumerWidget {
  const _BackupEntry();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final last = ref.watch(backupPreferencesProvider).value?.last;
    return AppCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        key: const Key('settingsBackup'),
        leading: Icon(Icons.cloud_upload_outlined, color: tokens.primary),
        title: Text(l10n.backupTitle),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (last != null)
              Text(
                MaterialLocalizations.of(context)
                    .formatCompactDate(last.createdAt),
                style: theme.textTheme.bodyMedium!.copyWith(
                  color: tokens.textMuted,
                ),
              ),
            SizedBox(width: spacing.xxs),
            Icon(Icons.chevron_right, color: tokens.textMuted),
          ],
        ),
        onTap: () => context.push(AppRoutes.backup),
      ),
    );
  }
}
