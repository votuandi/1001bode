import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../l10n/app_localizations.dart';

/// Debug-only menu with developer screens. Renders nothing in release builds.
class DevMenuButton extends StatelessWidget {
  const DevMenuButton({super.key});

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final entries = <(String, String)>[
      (AppRoutes.devGallery, l10n.componentGalleryTitle),
      (AppRoutes.devOpenCvCheck, l10n.opencvCheckTitle),
      (AppRoutes.devSheetLayout, l10n.sheetLayoutPreviewTitle),
      (AppRoutes.devSampleSheet, l10n.sampleSheetTitle),
      (AppRoutes.devStaticScan, l10n.staticScanTitle),
    ];
    return PopupMenuButton<String>(
      tooltip: l10n.devMenuTooltip,
      icon: const Icon(Icons.developer_mode),
      onSelected: (path) => context.push(path),
      itemBuilder: (context) => [
        for (final (path, title) in entries)
          PopupMenuItem<String>(value: path, child: Text(title)),
      ],
    );
  }
}
