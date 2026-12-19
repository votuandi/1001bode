import 'package:bode1001/app/app.dart';
import 'package:bode1001/app/router.dart';
import 'package:bode1001/features/dev/component_gallery_screen.dart';
import 'package:bode1001/features/dev/dev_tools.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../support/layout_checks.dart';
import '../../support/test_database.dart';

/// US-36-AC2: a release build has no developer menu and no developer
/// screens. Tests run in debug mode, so release is simulated by turning
/// [devToolsEnabledProvider] off, which is what `kDebugMode == false` does.
void main() {
  Future<ProviderContainer> pumpApp(
    WidgetTester tester, {
    required bool devTools,
  }) async {
    final container = ProviderContainer(
      overrides: [
        ...testDatabaseOverrides(),
        devToolsEnabledProvider.overrideWithValue(devTools),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const BodeApp()),
    );
    await tester.pumpAndSettle();
    return container;
  }

  /// Every GoRoute path, nested ones included.
  Iterable<String> routePaths(List<RouteBase> routes) sync* {
    for (final route in routes) {
      if (route is GoRoute) yield route.path;
      yield* routePaths(route.routes);
    }
  }

  const devPaths = [
    'dev/gallery',
    'dev/opencv-check',
    'dev/sheet-layout',
    'dev/sample-sheet',
    'dev/static-scan',
  ];

  group('US-36-AC2 release build has no developer menu', () {
    testWidgets('the developer menu is not shown on Bộ đề', (tester) async {
      await pumpApp(tester, devTools: false);

      expect(find.text('Chưa có bộ đề nào'), findsOneWidget);
      expect(find.byTooltip('Menu dev'), findsNothing);
    });

    testWidgets('developer screens cannot be opened by address', (
      tester,
    ) async {
      final container = await pumpApp(tester, devTools: false);
      final router = container.read(appRouterProvider);

      expect(
        routePaths(router.configuration.routes),
        isNot(anyElement(startsWith('dev/'))),
      );
      router.go(AppRoutes.devGallery);
      await tester.pumpAndSettle();
      expect(find.byType(ComponentGalleryScreen), findsNothing);
    });

    testWidgets('debug builds keep the menu and its screens', (tester) async {
      final container = await pumpApp(tester, devTools: true);
      final router = container.read(appRouterProvider);

      expect(find.byTooltip('Menu dev'), findsOneWidget);
      expect(routePaths(router.configuration.routes), containsAll(devPaths));
      router.go(AppRoutes.devGallery);
      await settle(tester);
      expect(find.byType(ComponentGalleryScreen), findsOneWidget);
    });
  });
}
