import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:navigation_functional_tests/flutter_flow/nav/nav.dart';

/// Unit tests specifically for go_router 13.0.0+ compatibility
/// Testing RouteMatchList structure changes and matching logic
void main() {
  group('go_router 13.0.0+ Compatibility Tests', () {
    late AppStateNotifier appStateNotifier;
    late GoRouter router;

    setUp(() {
      appStateNotifier = AppStateNotifier.instance;
      router = createRouter(appStateNotifier);
    });

    test('GoRouter configuration is valid', () {
      expect(router, isNotNull);
      expect(router.configuration.routes, isNotEmpty);
    });

    testWidgets('RouteMatchList structure - currentConfiguration is accessible',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      // Access RouteMatchList through routerDelegate.currentConfiguration
      final currentConfiguration = router.routerDelegate.currentConfiguration;

      expect(currentConfiguration, isNotNull);
      expect(currentConfiguration.matches, isNotEmpty);
      expect(currentConfiguration.uri, isNotNull);
    });

    testWidgets('RouteMatchList.last returns valid RouteMatch',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      final currentConfiguration = router.routerDelegate.currentConfiguration;
      final lastMatch = currentConfiguration.last;

      expect(lastMatch, isNotNull);
      expect(lastMatch, isA<RouteMatch>());
    });

    testWidgets('ImperativeRouteMatch is handled correctly',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(MaterialApp));

      // Perform imperative navigation
      context.push('/Page2');
      await tester.pumpAndSettle();

      final currentConfiguration = router.routerDelegate.currentConfiguration;
      final lastMatch = currentConfiguration.last;

      // Check if it's an ImperativeRouteMatch
      if (lastMatch is ImperativeRouteMatch) {
        expect(lastMatch.matches, isNotNull);
        expect(lastMatch.matches, isA<RouteMatchList>());
        expect(lastMatch.matches.uri, isNotNull);
      } else {
        // If not ImperativeRouteMatch, it should be a regular RouteMatch
        expect(lastMatch, isA<RouteMatch>());
      }
    });

    testWidgets('getCurrentLocation extension works with new RouteMatchList',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      // Test the extension method
      final location = router.getCurrentLocation();

      expect(location, isNotNull);
      expect(location, isA<String>());
      expect(location, isNotEmpty);
    });

    testWidgets('getCurrentLocation handles ImperativeRouteMatch',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(MaterialApp));

      // Navigate imperatively
      context.push('/Page2');
      await tester.pumpAndSettle();

      // This should work regardless of ImperativeRouteMatch
      final location = router.getCurrentLocation();

      expect(location, isNotNull);
      expect(location, contains('Page2'));
    });

    testWidgets('RouteMatchList.uri is accessible and valid',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(MaterialApp));

      // Navigate to different routes
      context.go('/Page2');
      await tester.pumpAndSettle();

      final currentConfiguration = router.routerDelegate.currentConfiguration;
      final uri = currentConfiguration.uri;

      expect(uri, isNotNull);
      expect(uri.toString(), contains('Page2'));
    });

    testWidgets('Matching logic - routes are matched correctly',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(MaterialApp));

      // Test various routes
      final testRoutes = [
        '/Page2',
        '/Page3',
        '/PageWithParams?paramWithDefault=test&paramWithoutDefault=value',
      ];

      for (final route in testRoutes) {
        context.go(route);
        await tester.pumpAndSettle();

        final currentConfiguration =
            router.routerDelegate.currentConfiguration;
        final uri = currentConfiguration.uri;

        expect(uri.toString(), isNotEmpty);
        expect(currentConfiguration.matches, isNotEmpty);
      }
    });

    testWidgets('Route parameters are parsed correctly with new matching logic',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(MaterialApp));

      // Navigate with query parameters
      context.go(
          '/PageWithParams?paramWithDefault=custom&paramWithoutDefault=test');
      await tester.pumpAndSettle();

      final currentConfiguration = router.routerDelegate.currentConfiguration;
      final uri = currentConfiguration.uri;

      expect(uri.queryParameters, isNotEmpty);
      expect(uri.queryParameters['paramWithDefault'], equals('custom'));
      expect(uri.queryParameters['paramWithoutDefault'], equals('test'));
    });

    testWidgets('Navigation stack is maintained correctly',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(MaterialApp));

      // Build up navigation stack
      context.push('/Page2');
      await tester.pumpAndSettle();

      context.push('/Page3');
      await tester.pumpAndSettle();

      final currentConfiguration = router.routerDelegate.currentConfiguration;

      expect(currentConfiguration.matches.length, greaterThanOrEqualTo(1));

      // Verify we can iterate through matches
      for (final match in currentConfiguration.matches) {
        expect(match, isNotNull);
      }
    });

    testWidgets('Error handling with invalid routes',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(MaterialApp));

      // Navigate to non-existent route
      context.go('/invalid-route-12345');
      await tester.pumpAndSettle();

      // Should handle gracefully via error builder
      final currentConfiguration = router.routerDelegate.currentConfiguration;

      expect(currentConfiguration, isNotNull);
      expect(currentConfiguration.matches, isNotEmpty);
    });

    testWidgets('RouteMatch type checking works correctly',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(MaterialApp));

      // Declarative navigation
      context.go('/Page2');
      await tester.pumpAndSettle();

      var lastMatch = router.routerDelegate.currentConfiguration.last;

      // Imperative navigation
      context.push('/Page3');
      await tester.pumpAndSettle();

      lastMatch = router.routerDelegate.currentConfiguration.last;

      // Both should work without errors
      expect(lastMatch, isNotNull);
    });

    testWidgets('getRouteStack method works with new RouteMatchList structure',
        (WidgetTester tester) async {
      Widget testApp = MaterialApp.router(
        routerConfig: router,
      );

      await tester.pumpWidget(testApp);
      await tester.pumpAndSettle();

      // Verify currentConfiguration.matches can be filtered
      final configuration = router.routerDelegate.currentConfiguration;
      final routeMatches = configuration.matches.whereType<RouteMatch>();

      expect(routeMatches, isNotEmpty);

      // Each match should be processable
      for (final match in routeMatches) {
        expect(match, isNotNull);
        // The match should be usable for getting route info
        if (match is ImperativeRouteMatch) {
          expect(match.matches, isNotNull);
        }
      }
    });
  });

  group('NavigationExtensions compatibility', () {
    late GoRouter router;

    setUp(() {
      router = createRouter(AppStateNotifier.instance);
    });

    testWidgets('safePop works correctly', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(MaterialApp));

      // Navigate forward
      context.push('/Page2');
      await tester.pumpAndSettle();

      // Safe pop should work
      expect(context.canPop(), isTrue);
      context.safePop();
      await tester.pumpAndSettle();

      // Should be back at root
      final location = router.getCurrentLocation();
      expect(location, '/');
    });

    testWidgets('safePop from root goes to initial route',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(MaterialApp));

      // At root, safePop should stay at root
      expect(context.canPop(), isFalse);
      context.safePop();
      await tester.pumpAndSettle();

      final location = router.getCurrentLocation();
      expect(location, '/');
    });
  });

  group('FFRoute conversion compatibility', () {
    test('FFRoute.toRoute creates valid GoRoute', () {
      final appStateNotifier = AppStateNotifier.instance;
      final ffRoute = FFRoute(
        name: 'TestRoute',
        path: '/test',
        builder: (context, params) => const Scaffold(),
      );

      final goRoute = ffRoute.toRoute(appStateNotifier);

      expect(goRoute, isNotNull);
      expect(goRoute.path, equals('/test'));
    });

    testWidgets('FFRoute pageBuilder returns valid Page',
        (WidgetTester tester) async {
      final appStateNotifier = AppStateNotifier.instance;
      final router = createRouter(appStateNotifier);

      await tester.pumpWidget(
        MaterialApp.router(
          routerConfig: router,
        ),
      );
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(MaterialApp));

      // Navigate to trigger pageBuilder
      context.go('/Page2');
      await tester.pumpAndSettle();

      // If we got here without errors, pageBuilder works correctly
      final configuration = router.routerDelegate.currentConfiguration;
      expect(configuration.matches, isNotEmpty);
    });
  });
}
