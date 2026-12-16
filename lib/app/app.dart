import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../features/pdf/sample_sheet_screen.dart';
import '../features/scan/opencv_check_screen.dart';
import '../features/scan/static_scan_screen.dart';
import '../features/sheet_layout_preview/sheet_layout_preview_screen.dart';
import '../l10n/app_localizations.dart';
import 'theme.dart';

class BodeApp extends StatelessWidget {
  const BodeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildBodeTheme(),
      locale: const Locale('vi'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      home: const _WelcomeScreen(),
    );
  }
}

class _WelcomeScreen extends StatelessWidget {
  const _WelcomeScreen();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          if (kDebugMode)
            PopupMenuButton<String>(
              tooltip: l10n.devMenuTooltip,
              icon: const Icon(Icons.developer_mode),
              onSelected: (value) {
                if (value == 'opencv_check') {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const OpenCvCheckScreen(),
                    ),
                  );
                } else if (value == 'sheet_layout') {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SheetLayoutPreviewScreen(),
                    ),
                  );
                } else if (value == 'sample_sheet') {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const SampleSheetScreen(),
                    ),
                  );
                } else if (value == 'static_scan') {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const StaticScanScreen(),
                    ),
                  );
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem<String>(
                  value: 'opencv_check',
                  child: Text(l10n.opencvCheckTitle),
                ),
                PopupMenuItem<String>(
                  value: 'sheet_layout',
                  child: Text(l10n.sheetLayoutPreviewTitle),
                ),
                PopupMenuItem<String>(
                  value: 'sample_sheet',
                  child: Text(l10n.sampleSheetTitle),
                ),
                PopupMenuItem<String>(
                  value: 'static_scan',
                  child: Text(l10n.staticScanTitle),
                ),
              ],
            ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.appTitle,
                  style: theme.textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  l10n.welcomeSubtitle,
                  style: theme.textTheme.bodyLarge,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
