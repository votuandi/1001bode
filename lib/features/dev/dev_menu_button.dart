import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import '../../app/router.dart';
import '../../core/diagnostics/crash_reporting.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/confirm_dialog.dart';
import 'dev_tools.dart';

const _createSampleData = 'action:create-sample-data';
const _deleteAllData = 'action:delete-all-data';
const _crashDart = 'action:crash-dart';
const _crashNative = 'action:crash-native';

/// Debug-only menu with developer screens and data actions. Renders nothing
/// in release builds.
class DevMenuButton extends ConsumerWidget {
  const DevMenuButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(devToolsEnabledProvider)) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final entries = <(String, String)>[
      (AppRoutes.devGallery, l10n.componentGalleryTitle),
      (AppRoutes.devOpenCvCheck, l10n.opencvCheckTitle),
      (AppRoutes.devSheetLayout, l10n.sheetLayoutPreviewTitle),
      (AppRoutes.devSampleSheet, l10n.sampleSheetTitle),
      (AppRoutes.devStaticScan, l10n.staticScanTitle),
      (_createSampleData, l10n.devCreateSampleData),
      (_deleteAllData, l10n.devDeleteAllData),
      (_crashDart, l10n.devCrashDart),
      (_crashNative, l10n.devCrashNative),
    ];
    return PopupMenuButton<String>(
      tooltip: l10n.devMenuTooltip,
      icon: const Icon(Icons.developer_mode),
      onSelected: (value) => switch (value) {
        _createSampleData => _createSamples(context, ref),
        _deleteAllData => _confirmDeleteAll(context, ref),
        _crashDart => _crashInDart(),
        _crashNative => _crashInNative(context, ref),
        _ => context.push(value),
      },
      itemBuilder: (context) => [
        for (final (value, title) in entries)
          PopupMenuItem<String>(value: value, child: Text(title)),
      ],
    );
  }

  Future<void> _createSamples(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    await ref.read(devDataRepositoryProvider).createSampleData();
    messenger.showSnackBar(SnackBar(content: Text(l10n.devSampleDataCreated)));
  }

  Future<void> _confirmDeleteAll(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(devDataRepositoryProvider);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.devDeleteAllTitle,
      message: l10n.devDeleteAllMessage,
      confirmLabel: l10n.devDeleteAllConfirm,
      icon: Icons.delete_forever_outlined,
      destructive: true,
    );
    if (!confirmed) return;
    await repository.deleteAllData();
    messenger.showSnackBar(SnackBar(content: Text(l10n.devAllDataDeleted)));
  }

  /// US-35 journey 1: an uncaught Dart error, as a bug in the app would
  /// throw. It reaches the local log and, with a DSN, crash reporting.
  void _crashInDart() {
    Future<void>.microtask(
      () => throw StateError('US-35 crash test from the dev menu'),
    );
  }

  /// US-35 journey 1: a native crash, as OpenCV could cause; the app quits
  /// and the report is sent on the next start.
  Future<void> _crashInNative(BuildContext context, WidgetRef ref) async {
    if (!ref.read(crashReporterProvider).available || !Sentry.isEnabled) {
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.devCrashUnavailable)));
      return;
    }
    await SentryFlutter.nativeCrash();
  }
}
