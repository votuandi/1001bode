import 'classes_screen.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../data/providers.dart';
import '../../core/diagnostics/crash_reporting.dart';
import '../../core/links/external_links.dart';
import '../../core/pdf/exam_paper_pdf.dart';
import '../../domain/grading_feedback_settings.dart';
import '../../domain/new_exam_set_defaults.dart';
import '../../domain/scoring.dart';
import '../../domain/variant_plan.dart';
import '../exam_set/exam_set_form_logic.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_card.dart';
import '../../ui/app_top_bar.dart';
import '../../ui/confirm_dialog.dart';
import 'settings_dialogs.dart';

/// Root of the "Cài đặt" tab (T01, US-34): every setting in six groups,
/// each saved as soon as it changes.
class SettingsHomeScreen extends ConsumerWidget {
  const SettingsHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final spacing = BodeSpacing.of(context);
    return Scaffold(
      appBar: buildRootAppBar(context, title: l10n.tabSettings),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(spacing.screenPaddingX),
          children: [
            _SectionHeader(l10n.settingsSectionPrinting),
            _TileCard(
              children: [
                _LinkTile(
                  tileKey: 'settingsPrintHeader',
                  icon: Icons.description_outlined,
                  title: l10n.printHeaderTitle,
                  onTap: () => context.push(AppRoutes.printHeader),
                ),
                const _TagGroupsTile(),
                _LinkTile(
                  tileKey: "settingsClasses",
                  icon: Icons.groups_outlined,
                  title: l10n.classesTitle,
                  onTap: () => Navigator.of(context, rootNavigator: true).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ClassesScreen(),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: spacing.lg),
            _SectionHeader(l10n.settingsSectionDefaults),
            const _NewSetDefaultsCard(),
            SizedBox(height: spacing.lg),
            _SectionHeader(l10n.settingsSectionGrading),
            const _GradingFeedbackCard(),
            SizedBox(height: spacing.lg),
            _SectionHeader(l10n.settingsSectionData),
            const _BackupEntry(),
            SizedBox(height: spacing.lg),
            _SectionHeader(l10n.settingsSectionHelp),
            _TileCard(
              children: [
                _LinkTile(
                  tileKey: 'settingsViewGuide',
                  icon: Icons.help_outline,
                  title: l10n.settingsViewGuide,
                  onTap: () => context.push(AppRoutes.onboarding),
                ),
                _LinkTile(
                  tileKey: 'settingsSendFeedback',
                  icon: Icons.mail_outline,
                  title: l10n.settingsSendFeedback,
                  onTap: () => _sendFeedback(context, ref),
                ),
                _LinkTile(
                  tileKey: 'settingsRateApp',
                  icon: Icons.star_outline,
                  title: l10n.settingsRateApp,
                  onTap: () => _open(
                    context,
                    ref,
                    (links, info) => links.openExternal(
                      AppLinks.store(
                        packageName: info.packageName,
                        ios: info.ios,
                      ),
                    ),
                  ),
                ),
                const _CrashReportsTile(),
              ],
            ),
            SizedBox(height: spacing.lg),
            _SectionHeader(l10n.settingsSectionAbout),
            _TileCard(
              children: [
                _LinkTile(
                  tileKey: 'settingsPrivacyPolicy',
                  icon: Icons.shield_outlined,
                  title: l10n.settingsPrivacyPolicy,
                  onTap: () => _open(
                    context,
                    ref,
                    (links, _) => links.openPage(AppLinks.privacyPolicy),
                  ),
                ),
                _LinkTile(
                  tileKey: 'settingsTerms',
                  icon: Icons.gavel_outlined,
                  title: l10n.settingsTerms,
                  onTap: () => _open(
                    context,
                    ref,
                    (links, _) => links.openPage(AppLinks.terms),
                  ),
                ),
              ],
            ),
            SizedBox(height: spacing.md),
            const _VersionLine(),
          ],
        ),
      ),
    );
  }

  /// "Gửi góp ý" (US-34, US-35): asks whether to attach the technical log;
  /// yes shares `log.txt` for an email, no opens the plain email.
  static Future<void> _sendFeedback(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final attach = await showDialog<bool>(
      context: context,
      builder: (context) => ConfirmDialog(
        title: l10n.feedbackAttachLogTitle,
        message: l10n.feedbackAttachLogMessage,
        confirmLabel: l10n.feedbackAttachLogYes,
        cancelLabel: l10n.feedbackAttachLogNo,
        icon: Icons.description_outlined,
      ),
    );
    if (attach == null || !context.mounted) return;
    await _open(context, ref, (links, info) async {
      final subject = l10n.settingsFeedbackSubject(info.version);
      if (!attach) return links.openExternal(AppLinks.feedback(subject));
      final device = await ref.read(deviceDescriptionProvider.future);
      final file = await ref
          .read(techLogProvider)
          .export(
            header: [
              '1001 bode ${info.version} (${info.packageName})',
              'device: $device',
            ],
            directory: await ref.read(feedbackLogDirectoryProvider)(),
          );
      return ref.read(feedbackLogSharerProvider)(
        file.path,
        subject,
        l10n.feedbackLogBody(AppLinks.feedbackEmail),
      );
    });
  }

  /// Runs [launch]; says so when nothing could open it (no silent errors).
  static Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    Future<bool> Function(ExternalLinks links, AppInfo info) launch,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = AppLocalizations.of(context)!.settingsOpenFailed;
    var opened = false;
    try {
      final info = await ref.read(appInfoProvider.future);
      opened = await launch(ref.read(externalLinksProvider), info);
    } on Exception {
      opened = false;
    }
    if (!opened) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failed)));
    }
  }
}

/// White card of rows split by thin lines (T01).
class _TileCard extends StatelessWidget {
  const _TileCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.zero,
    child: Column(
      children: [
        for (final (i, child) in children.indexed) ...[
          if (i > 0) const Divider(height: 1),
          child,
        ],
      ],
    ),
  );
}

/// "Nhóm tag và tag" with the number of groups (T01, US-46).
class _TagGroupsTile extends ConsumerWidget {
  const _TagGroupsTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final count = ref.watch(tagGroupsProvider).value?.length;
    return _LinkTile(
      tileKey: 'settingsTagGroups',
      icon: Icons.sell_outlined,
      title: l10n.settingsTagGroups,
      value: count == null ? null : l10n.settingsTagGroupCount(count),
      onTap: () => context.push(AppRoutes.tagGroups),
    );
  }
}

/// A row that opens something: icon, title, optional value, chevron.
class _LinkTile extends StatelessWidget {
  const _LinkTile({
    required this.tileKey,
    required this.icon,
    required this.title,
    required this.onTap,
    this.value,
  });

  final String tileKey;
  final IconData icon;
  final String title;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final value = this.value;
    final valueText = value == null
        ? null
        : Text(
            value,
            key: Key('$tileKey-value'),
            style: theme.textTheme.bodyMedium!.copyWith(
              color: tokens.textMuted,
            ),
          );
    // Very large system text, or a value that leaves the title less room
    // than its longest word: the value moves under the title so neither is
    // cut.
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked =
            _narrow(context) ||
            (value != null &&
                !_titleFitsBeside(context, value, constraints.maxWidth));
        return ListTile(
          key: Key(tileKey),
          leading: Icon(icon, color: tokens.primary),
          title: Text(title),
          subtitle: stacked ? valueText : null,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!stacked && valueText != null) ...[
                valueText,
                SizedBox(width: spacing.xxs),
              ],
              Icon(Icons.chevron_right, color: tokens.textMuted),
            ],
          ),
          onTap: onTap,
        );
      },
    );
  }

  /// Whether the title's longest word fits next to [value]: tile padding,
  /// leading icon and gap, value, gap and chevron taken from [width].
  bool _titleFitsBeside(BuildContext context, String value, double width) {
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    final textScaler = MediaQuery.textScalerOf(context);
    double measure(String text, TextStyle style, {bool longestWord = false}) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: textScaler,
      )..layout();
      final result = longestWord ? painter.minIntrinsicWidth : painter.width;
      painter.dispose();
      return result;
    }

    final iconSize = IconTheme.of(context).size ?? 24;
    final reserved =
        2 * spacing.md + // ListTile content padding
        2 * iconSize + // leading icon, chevron
        2 * spacing.md + // gaps around the title
        spacing.xxs;
    final valueWidth = measure(value, theme.textTheme.bodyMedium!);
    final titleWord = measure(
      title,
      theme.textTheme.bodyLarge!,
      longestWord: true,
    );
    return titleWord + valueWidth + reserved <= width;
  }

  /// Under 150 dp of width per unit of text scale (320 dp at 3×).
  static bool _narrow(BuildContext context) =>
      MediaQuery.sizeOf(context).width /
          MediaQuery.textScalerOf(context).scale(1) <
      150;
}

/// "Mặc định cho bộ đề mới" (US-34): copied into each set made afterwards,
/// so sets already made keep theirs (US-34-AC2).
class _NewSetDefaultsCard extends ConsumerWidget {
  const _NewSetDefaultsCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final defaults = ref.watch(newExamSetDefaultsProvider).value;
    void save(NewExamSetDefaults next) =>
        ref.read(settingsRepositoryProvider).saveNewExamSetDefaults(next);
    String rounding(ScoreRounding r) => switch (r) {
      ScoreRounding.quarter => l10n.examSetRoundingQuarter,
      ScoreRounding.tenth => l10n.examSetRoundingTenth,
      ScoreRounding.none => l10n.examSetRoundingNone,
    };
    String fontSize(double size) => l10n.examPdfFontSizeValue(size.round());
    final hint = l10n.settingsDefaultsHint;

    return _TileCard(
      children: [
        _LinkTile(
          tileKey: 'settingsDefaultMaxScore',
          icon: Icons.star_border,
          title: l10n.settingsDefaultMaxScore,
          value: defaults == null ? null : formatScore(defaults.maxScore),
          onTap: () async {
            if (defaults == null) return;
            final picked = await showSettingsNumberDialog<double>(
              context,
              title: l10n.settingsDefaultMaxScore,
              hint: hint,
              initial: formatScore(defaults.maxScore),
              decimal: true,
              fieldKey: 'settingsDefaultMaxScoreField',
              parse: (text) => switch (validateMaxScore(text)) {
                null => (value: parseDecimal(text), error: null),
                MaxScoreError.missing => (
                  value: null,
                  error: l10n.examSetMaxScoreRequired,
                ),
                MaxScoreError.outOfRange => (
                  value: null,
                  error: l10n.examSetMaxScoreRange,
                ),
              },
            );
            if (picked != null) save(defaults.copyWith(maxScore: picked));
          },
        ),
        _LinkTile(
          tileKey: 'settingsDefaultRounding',
          icon: Icons.autorenew,
          title: l10n.settingsDefaultRounding,
          value: defaults == null ? null : rounding(defaults.rounding),
          onTap: () async {
            if (defaults == null) return;
            final picked = await showSettingsChoiceDialog<ScoreRounding>(
              context,
              title: l10n.settingsDefaultRounding,
              hint: hint,
              selected: defaults.rounding,
              keyPrefix: 'settingsDefaultRoundingOption',
              options: [for (final r in ScoreRounding.values) (r, rounding(r))],
            );
            if (picked != null) save(defaults.copyWith(rounding: picked));
          },
        ),
        _LinkTile(
          tileKey: 'settingsDefaultVariantCount',
          icon: Icons.shuffle,
          title: l10n.settingsDefaultVariantCount,
          value: defaults == null ? null : '${defaults.variantCount}',
          onTap: () async {
            if (defaults == null) return;
            final picked = await showSettingsNumberDialog<int>(
              context,
              title: l10n.settingsDefaultVariantCount,
              hint: hint,
              initial: '${defaults.variantCount}',
              decimal: false,
              fieldKey: 'settingsDefaultVariantCountField',
              parse: (text) => switch (parseWhole(text)) {
                final n? when n >= 1 && n <= maxVariantCount => (
                  value: n,
                  error: null,
                ),
                _ => (
                  value: null,
                  error: l10n.settingsVariantCountRange(maxVariantCount),
                ),
              },
            );
            if (picked != null) save(defaults.copyWith(variantCount: picked));
          },
        ),
        _LinkTile(
          tileKey: 'settingsDefaultFontSize',
          icon: Icons.edit_outlined,
          title: l10n.settingsDefaultFontSize,
          value: defaults == null ? null : fontSize(defaults.pdfFontSize),
          onTap: () async {
            if (defaults == null) return;
            final picked = await showSettingsChoiceDialog<double>(
              context,
              title: l10n.settingsDefaultFontSize,
              hint: hint,
              selected: defaults.pdfFontSize,
              keyPrefix: 'settingsDefaultFontSizeOption',
              options: [
                for (final size in examPaperFontSizes) (size, fontSize(size)),
              ],
            );
            if (picked != null) save(defaults.copyWith(pdfFontSize: picked));
          },
        ),
      ],
    );
  }
}

/// "1001 bộ đề · phiên bản 1.0.0", read from the build (US-34-AC3).
class _VersionLine extends ConsumerWidget {
  const _VersionLine();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final version = ref.watch(appInfoProvider).value?.version;
    if (version == null) return const SizedBox.shrink();
    return Text(
      AppLocalizations.of(context)!.settingsVersion(version),
      key: const Key('settingsVersion'),
      textAlign: TextAlign.center,
      style: theme.textTheme.bodySmall!.copyWith(color: tokens.textMuted),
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

/// "Âm báo khi chấm xong", "Rung" (US-25-AC4) and "Tự chuyển phiếu tiếp
/// sau 2 giây" (US-34), saved on every change.
class _GradingFeedbackCard extends ConsumerWidget {
  const _GradingFeedbackCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(gradingFeedbackSettingsProvider).value;
    void save(GradingFeedbackSettings next) =>
        ref.read(settingsRepositoryProvider).saveGradingFeedback(next);
    return _TileCard(
      children: [
        SwitchListTile(
          key: const Key('settingsGradingSound'),
          title: Text(l10n.settingsGradingSound),
          value: settings?.sound ?? true,
          onChanged: settings == null
              ? null
              : (on) => save(settings.copyWith(sound: on)),
        ),
        SwitchListTile(
          key: const Key('settingsGradingVibration'),
          title: Text(l10n.settingsGradingVibration),
          value: settings?.vibration ?? true,
          onChanged: settings == null
              ? null
              : (on) => save(settings.copyWith(vibration: on)),
        ),
        SwitchListTile(
          key: const Key('settingsGradingAutoAdvance'),
          title: Text(l10n.settingsGradingAutoAdvance),
          value: settings?.autoAdvance ?? true,
          onChanged: settings == null
              ? null
              : (on) => save(settings.copyWith(autoAdvance: on)),
        ),
      ],
    );
  }
}

/// "Gửi báo lỗi tự động" (US-35), on by default. Turning it off stops
/// crash reporting at once; nothing is sent while it is off.
class _CrashReportsTile extends ConsumerWidget {
  const _CrashReportsTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final enabled = ref.watch(crashReportsEnabledProvider).value;
    return SwitchListTile(
      key: const Key('settingsCrashReports'),
      title: Text(l10n.settingsCrashReports),
      subtitle: Text(l10n.settingsCrashReportsHint),
      value: enabled ?? true,
      onChanged: enabled == null
          ? null
          : (on) async {
              await ref
                  .read(settingsRepositoryProvider)
                  .saveCrashReportsEnabled(on);
              await ref.read(crashReporterProvider).setEnabled(on);
            },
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
