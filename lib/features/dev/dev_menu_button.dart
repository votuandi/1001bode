import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../ui/confirm_dialog.dart';

const _createSampleData = 'action:create-sample-data';
const _deleteAllData = 'action:delete-all-data';

/// Debug-only menu with developer screens and data actions. Renders nothing
/// in release builds.
class DevMenuButton extends ConsumerWidget {
  const DevMenuButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!kDebugMode) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final entries = <(String, String)>[
      (AppRoutes.devGallery, l10n.componentGalleryTitle),
      (AppRoutes.devOpenCvCheck, l10n.opencvCheckTitle),
      (AppRoutes.devSheetLayout, l10n.sheetLayoutPreviewTitle),
      (AppRoutes.devSampleSheet, l10n.sampleSheetTitle),
      (AppRoutes.devStaticScan, l10n.staticScanTitle),
      (_createSampleData, l10n.devCreateSampleData),
      (_deleteAllData, l10n.devDeleteAllData),
    ];
    return PopupMenuButton<String>(
      tooltip: l10n.devMenuTooltip,
      icon: const Icon(Icons.developer_mode),
      onSelected: (value) => switch (value) {
        _createSampleData => _createSamples(context, ref),
        _deleteAllData => _confirmDeleteAll(context, ref),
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
}
