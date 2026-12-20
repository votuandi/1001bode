import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import 'theme.dart';

/// Bottom navigation with the four tabs (DS-05): Bộ đề, Kho câu hỏi (US-48),
/// Chấm bài, Cài đặt.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final spacing = BodeSpacing.of(context);
    final labelStyle = theme.textTheme.labelMedium!;
    final labelHeight = MediaQuery.textScalerOf(context)
        .scale((labelStyle.fontSize ?? 13) * (labelStyle.height ?? 1));
    // Indicator (32) + gap + label + vertical padding; grows with text size.
    final barHeight = math.max(
      spacing.bottomNav,
      32 + spacing.xxs + labelHeight + spacing.lg,
    );

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        height: barHeight,
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.description_outlined),
            selectedIcon: const Icon(Icons.description),
            label: l10n.tabExamSets,
          ),
          NavigationDestination(
            icon: const Icon(Icons.inventory_2_outlined),
            selectedIcon: const Icon(Icons.inventory_2),
            label: l10n.tabQuestionBank,
          ),
          NavigationDestination(
            icon: const Icon(Icons.photo_camera_outlined),
            selectedIcon: const Icon(Icons.photo_camera),
            label: l10n.tabGrading,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: l10n.tabSettings,
          ),
        ],
      ),
    );
  }
}
