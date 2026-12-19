import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme.dart';
import '../../data/backup.dart';
import '../../data/providers.dart';
import '../../domain/backup.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/app_button.dart';
import '../../ui/app_card.dart';
import '../../ui/app_top_bar.dart';
import '../../ui/confirm_dialog.dart';
import '../../ui/empty_state.dart';
import '../../ui/undo_snack_bar.dart';
import '../pdf/export/export_screen.dart' show fileSizeLabel;
import 'backup_platform.dart';

/// What the screen is busy with; one thing at a time.
enum _Busy { none, backingUp, reading, restoring }

/// "Sao lưu và khôi phục" (T03, US-32).
class BackupScreen extends ConsumerStatefulWidget {
  const BackupScreen({super.key});

  @override
  ConsumerState<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends ConsumerState<BackupScreen> {
  BackupPreferences? _preferences;
  var _sheetsSinceBackup = 0;
  var _loadFailed = false;
  var _busy = _Busy.none;

  /// The checked backup waiting for "Khôi phục".
  PreparedRestore? _picked;
  String? _pickedName;

  /// Why the last chosen file cannot be restored.
  String? _restoreError;

  /// Kept for [dispose], where `ref` can no longer be read.
  late final BackupService _service;

  @override
  void initState() {
    super.initState();
    _service = ref.read(backupServiceProvider);
    _service.deleteStaleBackups().then((_) {}, onError: (Object _) {});
    _load();
  }

  @override
  void dispose() {
    final picked = _picked;
    if (picked != null) _service.discard(picked);
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final preferences = await ref.read(backupPreferencesStoreProvider).load();
      final sheets = await ref
          .read(backupServiceProvider)
          .sheetsGradedSince(preferences.last?.createdAt);
      if (!mounted) return;
      setState(() {
        _preferences = preferences;
        _sheetsSinceBackup = sheets;
        _loadFailed = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadFailed = true);
    }
  }

  Future<void> _backUp(Rect? origin) async {
    final l10n = AppLocalizations.of(context)!;
    final service = ref.read(backupServiceProvider);
    final store = ref.read(backupPreferencesStoreProvider);
    final share = ref.read(backupSharerProvider);
    setState(() => _busy = _Busy.backingUp);
    try {
      final backup = await service.createBackup();
      // Counted as a backup only once the teacher sent it somewhere.
      if (!await share(backup.path, backup.fileName, origin)) return;
      final preferences = (_preferences ?? const BackupPreferences()).copyWith(
        last: backup.record,
      );
      await store.save(preferences);
      ref.invalidate(backupPreferencesProvider);
      if (!mounted) return;
      setState(() {
        _preferences = preferences;
        _sheetsSinceBackup = 0;
      });
      if (backup.missingImages > 0) {
        showInfoSnackBar(
          context,
          l10n.backupMissingImages(backup.missingImages),
        );
      }
    } catch (_) {
      if (mounted) showInfoSnackBar(context, l10n.backupFailed);
    } finally {
      // The zip stays: the chosen app may still be reading it. The next
      // backup or [BackupService.deleteStaleBackups] removes it.
      if (mounted) setState(() => _busy = _Busy.none);
    }
  }

  Future<void> _pick() async {
    final l10n = AppLocalizations.of(context)!;
    final service = ref.read(backupServiceProvider);
    final path = await ref.read(backupFilePickerProvider)();
    if (path == null || !mounted) return;
    final old = _picked;
    setState(() {
      _busy = _Busy.reading;
      _picked = null;
      _pickedName = null;
      _restoreError = null;
    });
    if (old != null) await service.discard(old);
    try {
      final prepared = await service.prepareRestore(path);
      if (!mounted) {
        await service.discard(prepared);
        return;
      }
      setState(() {
        _picked = prepared;
        _pickedName = Uri.file(path).pathSegments.last;
      });
    } on BackupTooNewException {
      if (mounted) setState(() => _restoreError = l10n.restoreTooNew);
    } catch (_) {
      if (mounted) setState(() => _restoreError = l10n.restoreInvalid);
    } finally {
      if (mounted) setState(() => _busy = _Busy.none);
    }
  }

  Future<void> _restore() async {
    final picked = _picked;
    if (picked == null) return;
    final l10n = AppLocalizations.of(context)!;
    final service = ref.read(backupServiceProvider);
    final BackupSummary current;
    try {
      current = await service.currentSummary();
    } catch (_) {
      if (mounted) setState(() => _restoreError = l10n.restoreFailed);
      return;
    }
    if (!mounted) return;
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.restoreConfirmTitle,
      message: l10n.restoreConfirmMessage(
        current.examSetCount,
        current.submissionCount,
        picked.createdAt,
      ),
      confirmLabel: l10n.restoreAction,
      icon: Icons.settings_backup_restore,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() {
      _busy = _Busy.restoring;
      _restoreError = null;
    });
    try {
      await service.restore(picked);
      if (!mounted) return;
      setState(() {
        _picked = null;
        _pickedName = null;
      });
      showInfoSnackBar(context, l10n.restoreDone);
      context.go(AppRoutes.examSets);
    } catch (_) {
      // The checked copy is gone; the teacher picks the file again.
      if (!mounted) return;
      setState(() {
        _picked = null;
        _pickedName = null;
        _restoreError = l10n.restoreFailed;
      });
    } finally {
      if (mounted) setState(() => _busy = _Busy.none);
    }
  }

  Future<void> _setRemind(bool on) async {
    final preferences = (_preferences ?? const BackupPreferences()).copyWith(
      remind: on,
    );
    setState(() => _preferences = preferences);
    try {
      await ref.read(backupPreferencesStoreProvider).save(preferences);
      ref.invalidate(backupPreferencesProvider);
    } catch (_) {
      // Kept for this visit; saved again with the next backup.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final preferences = _preferences;
    return Scaffold(
      appBar: buildAppBar(context, title: l10n.backupTitle),
      body: SafeArea(
        child: _loadFailed
            ? EmptyState(
                icon: Icons.error_outline,
                title: l10n.backupLoadFailed,
                message: '',
                action: AppButton(
                  label: l10n.backupRetry,
                  variant: AppButtonVariant.secondary,
                  onPressed: () {
                    setState(() => _loadFailed = false);
                    _load();
                  },
                ),
              )
            : preferences == null
            ? const Center(child: CircularProgressIndicator())
            : _content(context, l10n, preferences),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    AppLocalizations l10n,
    BackupPreferences preferences,
  ) {
    final spacing = BodeSpacing.of(context);
    final reminder = backupReminder(
      preferences: preferences,
      sheetsSinceLastBackup: _sheetsSinceBackup,
      now: ref.read(clockProvider)(),
    );
    return ListView(
      padding: EdgeInsets.all(spacing.screenPaddingX),
      children: [
        _BackupCard(
          last: preferences.last,
          busy: _busy == _Busy.backingUp,
          onBackUp: _busy == _Busy.none ? _backUp : null,
        ),
        if (reminder != null) ...[
          SizedBox(height: spacing.sm),
          _ReminderBanner(reminder),
        ],
        SizedBox(height: spacing.sm),
        _RestoreCard(
          picked: _picked,
          pickedName: _pickedName,
          error: _restoreError,
          busy: _busy,
          onPick: _busy == _Busy.none ? _pick : null,
          onRestore: _busy == _Busy.none ? _restore : null,
        ),
        SizedBox(height: spacing.sm),
        AppCard(
          padding: EdgeInsets.zero,
          child: SwitchListTile(
            key: const Key('backupRemind'),
            title: Text(l10n.backupRemind),
            subtitle: Text(l10n.backupRemindHint),
            value: preferences.remind,
            onChanged: _setRemind,
          ),
        ),
      ],
    );
  }
}

/// "Lần sao lưu gần nhất" with the "Sao lưu ngay" button.
class _BackupCard extends StatelessWidget {
  const _BackupCard({
    required this.last,
    required this.busy,
    required this.onBackUp,
  });

  final BackupRecord? last;
  final bool busy;
  final void Function(Rect? origin)? onBackUp;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final record = last;
    final onBackUp = this.onBackUp;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: spacing.xxl,
                height: spacing.xxl,
                decoration: BoxDecoration(
                  color: tokens.primaryTint,
                  borderRadius: BorderRadius.circular(spacing.radiusControl),
                ),
                child: Icon(Icons.cloud_upload_outlined, color: tokens.primary),
              ),
              SizedBox(width: spacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.backupLastTitle,
                      style: theme.textTheme.titleSmall,
                    ),
                    Text(
                      key: const Key('backupLastDetail'),
                      record == null
                          ? l10n.backupLastNone
                          : l10n.backupLastDetail(
                              record.createdAt,
                              fileSizeLabel(l10n, record.sizeBytes),
                              record.summary.examSetCount,
                              record.summary.submissionCount,
                            ),
                      style: theme.textTheme.bodyMedium!.copyWith(
                        color: tokens.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: spacing.sm),
          Builder(
            builder: (context) => AppButton(
              key: const Key('backupNow'),
              label: l10n.backupNow,
              icon: Icons.download_outlined,
              loading: busy,
              expand: true,
              onPressed: onBackUp == null
                  ? null
                  : () {
                      final box = context.findRenderObject() as RenderBox?;
                      onBackUp(
                        box == null
                            ? null
                            : box.localToGlobal(Offset.zero) & box.size,
                      );
                    },
            ),
          ),
        ],
      ),
    );
  }
}

class _ReminderBanner extends StatelessWidget {
  const _ReminderBanner(this.reminder);

  final BackupReminder reminder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final days = reminder.daysSinceBackup;
    return Semantics(
      liveRegion: true,
      child: Container(
        key: const Key('backupReminder'),
        padding: EdgeInsets.symmetric(
          horizontal: spacing.sm,
          vertical: spacing.sm,
        ),
        decoration: BoxDecoration(
          color: tokens.accentTint,
          borderRadius: BorderRadius.circular(spacing.radiusControl),
        ),
        child: Row(
          children: [
            Icon(Icons.warning_amber_outlined, color: tokens.onAccentTint),
            SizedBox(width: spacing.xs),
            Expanded(
              child: Text(
                days == null
                    ? l10n.backupReminderNever(reminder.newSheets)
                    : l10n.backupReminderDays(days, reminder.newSheets),
                style: theme.textTheme.bodyMedium!.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A file name that wraps after `_`, `-` and `.` instead of overflowing
/// with large text; read out as one name.
class _FileName extends StatelessWidget {
  const _FileName(this.name, {required this.style});

  final String name;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final parts = RegExp(r'[^_.\-]*[_.\-]?')
        .allMatches(name)
        .map((m) => m[0]!)
        .where((p) => p.isNotEmpty);
    return Semantics(
      key: const Key('restoreFileName'),
      label: name,
      excludeSemantics: true,
      child: Wrap(
        children: [for (final part in parts) Text(part, style: style)],
      ),
    );
  }
}

/// Narrowest card width (at 1× text) that fits both restore buttons in a row.
const _sideBySideMinWidth = 280.0;

/// "Khôi phục từ file": choose a zip, see what it holds, then restore.
class _RestoreCard extends StatelessWidget {
  const _RestoreCard({
    required this.picked,
    required this.pickedName,
    required this.error,
    required this.busy,
    required this.onPick,
    required this.onRestore,
  });

  final PreparedRestore? picked;
  final String? pickedName;
  final String? error;
  final _Busy busy;
  final VoidCallback? onPick;
  final VoidCallback? onRestore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final tokens = BodeColorTokens.of(context);
    final spacing = BodeSpacing.of(context);
    final picked = this.picked;
    final error = this.error;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.restoreTitle, style: theme.textTheme.titleSmall),
          SizedBox(height: spacing.xs),
          Text(
            l10n.restoreHint,
            style: theme.textTheme.bodyMedium!.copyWith(
              color: tokens.textMuted,
            ),
          ),
          if (busy == _Busy.reading) ...[
            SizedBox(height: spacing.sm),
            Row(
              children: [
                SizedBox.square(
                  dimension: spacing.md,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: spacing.xs),
                Text(l10n.restoreReading),
              ],
            ),
          ],
          if (picked != null) ...[
            SizedBox(height: spacing.sm),
            Container(
              key: const Key('restoreFile'),
              padding: EdgeInsets.all(spacing.sm),
              decoration: BoxDecoration(
                color: tokens.background,
                borderRadius: BorderRadius.circular(spacing.radiusControl),
              ),
              child: Row(
                children: [
                  Icon(Icons.description_outlined, color: tokens.primary),
                  SizedBox(width: spacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _FileName(
                          pickedName ?? '',
                          style: theme.textTheme.bodyMedium!.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          l10n.restoreFileDetail(
                            picked.summary.examSetCount,
                            picked.summary.variantCount,
                            picked.summary.submissionCount,
                            picked.createdAt,
                          ),
                          style: theme.textTheme.bodySmall!.copyWith(
                            color: tokens.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (error != null) ...[
            SizedBox(height: spacing.sm),
            Semantics(
              liveRegion: true,
              child: Row(
                key: const Key('restoreError'),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.error_outline, color: tokens.wrong),
                  SizedBox(width: spacing.xs),
                  Expanded(
                    child: Text(
                      error,
                      style: theme.textTheme.bodyMedium!.copyWith(
                        color: tokens.wrong,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          SizedBox(height: spacing.sm),
          if (picked == null)
            AppButton(
              key: const Key('restorePick'),
              label: l10n.restorePick,
              icon: Icons.folder_open_outlined,
              variant: AppButtonVariant.secondary,
              expand: true,
              onPressed: onPick,
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final pickOther = AppButton(
                  key: const Key('restorePickOther'),
                  label: l10n.restorePickOther,
                  variant: AppButtonVariant.secondary,
                  expand: true,
                  onPressed: onPick,
                );
                final restore = AppButton(
                  key: const Key('restoreAction'),
                  label: l10n.restoreAction,
                  variant: AppButtonVariant.danger,
                  expand: true,
                  loading: busy == _Busy.restoring,
                  onPressed: onRestore,
                );
                // Side by side as in T03 unless large text needs the width.
                final scaled = MediaQuery.textScalerOf(context).scale(1);
                if (constraints.maxWidth / scaled < _sideBySideMinWidth) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      restore,
                      SizedBox(height: spacing.xs),
                      pickOther,
                    ],
                  );
                }
                return Row(
                  children: [
                    Expanded(child: pickOther),
                    SizedBox(width: spacing.xs),
                    Expanded(child: restore),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}
