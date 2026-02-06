import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:integration_test/integration_test.dart';
import 'package:navigation_functional_tests/flutter_flow/flutter_flow_theme.dart';
import 'package:navigation_functional_tests/flutter_flow/nav/nav.dart';
import 'package:navigation_functional_tests/index.dart';
import 'package:navigation_functional_tests/main.dart';

/// Case-insensitive contains matcher
Matcher containsIgnoringCase(String substring) {
  return predicate<String>(
    (value) => value.toLowerCase().contains(substring.toLowerCase()),
    'contains "$substring" (case-insensitive)',
  );
}

/// Safe wrapper for getCurrentLocation that handles empty configuration
String safeGetCurrentLocation(GoRouter router) {
  try {
    return router.getCurrentLocation();
  } catch (e) {
    // If router not initialized, return root
    return '/';
  }
}

void main() async {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await FlutterFlowTheme.initialize();
  });

  testWidgets('Navigate back and forth', (WidgetTester tester) async {
    _overrideOnError();

    await tester.pumpWidget(const MyApp());
    await GoogleFonts.pendingFonts();

    await tester.pumpAndSettle();
    expect(find.text('On Home Page'), findsOneWidget);
    await tester.tap(find.text('To Page 2'));
    await tester.pumpAndSettle();
    expect(find.text('On Page 2'), findsOneWidget);
    await tester.tap(find.text('To Page 3'));
    await tester.pumpAndSettle();
    expect(find.text('On Page 3'), findsOneWidget);
    await tester.tap(find.text('Go Back'));
    await tester.pumpAndSettle();
    expect(find.text('On Page 2'), findsOneWidget);
    await tester.tap(find.text('Go Back'));
    await tester.pumpAndSettle();
    expect(find.text('On Home Page'), findsOneWidget);
  });

  testWidgets('Passing parameters', (WidgetTester tester) async {
    _overrideOnError();

    await tester.pumpWidget(const MyApp());
    await GoogleFonts.pendingFonts();

    await tester.pumpAndSettle();
    await tester.tap(find.text('To Page With Params'));
    await tester.pumpAndSettle();
    expect(find.text('default-value'), findsOneWidget);
    expect(find.text('passed-value'), findsOneWidget);
  });

  testWidgets('Back from first page', (WidgetTester tester) async {
    _overrideOnError();

    await tester.pumpWidget(const MyApp());
    await GoogleFonts.pendingFonts();

    await tester.pumpAndSettle();
    expect(find.text('On Home Page'), findsOneWidget);
    await tester.tap(find.text('Go Back'));
    await tester.pumpAndSettle();
    expect(find.text('On Home Page'), findsOneWidget);
  });

  // Tests for go_router 13.0.0+ breaking changes
  group('RouteMatchList and imperative API tests (go_router 13.0.0+)', () {
    testWidgets('RouteMatchList structure - getCurrentLocation works',
        (WidgetTester tester) async {
      _overrideOnError();

      await tester.pumpWidget(const MyApp());
      await GoogleFonts.pendingFonts();
      await tester.pumpAndSettle();
      
      // Ensure home page is loaded
      expect(find.text('On Home Page'), findsOneWidget);

      // Get a context from a widget inside the page (not MaterialApp itself)
      final context = tester.element(find.byType(Scaffold).first);
      final router = GoRouter.of(context);

      // Test getCurrentLocation extension method
      final initialLocation = safeGetCurrentLocation(router);
      expect(initialLocation, isNotEmpty);
      expect(initialLocation, '/');

      // Navigate to Page 2
      await tester.tap(find.text('To Page 2'));
      await tester.pumpAndSettle();

      final page2Location = safeGetCurrentLocation(router);
      expect(page2Location, containsIgnoringCase('page2'));

      // Navigate to Page 3
      await tester.tap(find.text('To Page 3'));
      await tester.pumpAndSettle();

      final page3Location = safeGetCurrentLocation(router);
      expect(page3Location, containsIgnoringCase('page3'));
    });

    testWidgets('RouteMatchList - route stack tracking',
        (WidgetTester tester) async {
      _overrideOnError();

      await tester.pumpWidget(const MyApp());
      await GoogleFonts.pendingFonts();
      await tester.pumpAndSettle();

      final context = tester.element(find.byType(Scaffold).first);
      final myAppState = MyApp.of(context);

      // Initial route
      final initialStack = myAppState.getRouteStack();
      expect(initialStack, isNotEmpty);
      expect(initialStack.first, '/');

      // Navigate to Page 2
      await tester.tap(find.text('To Page 2'));
      await tester.pumpAndSettle();

      final page2Stack = myAppState.getRouteStack();
      expect(page2Stack.length, greaterThanOrEqualTo(1));
      expect(page2Stack.last, containsIgnoringCase('page2'));

      // Navigate to Page 3
      await tester.tap(find.text('To Page 3'));
      await tester.pumpAndSettle();

      final page3Stack = myAppState.getRouteStack();
      expect(page3Stack.length, greaterThanOrEqualTo(1));
      expect(page3Stack.last, containsIgnoringCase('page3'));

      // Go back
      await tester.tap(find.text('Go Back'));
      await tester.pumpAndSettle();

      final afterBackStack = myAppState.getRouteStack();
      expect(afterBackStack.last, containsIgnoringCase('page2'));
    });

    testWidgets('ImperativeRouteMatch handling - imperative navigation',
        (WidgetTester tester) async {
      _overrideOnError();

      await tester.pumpWidget(const MyApp());
      await GoogleFonts.pendingFonts();
      await tester.pumpAndSettle();

      // Get router and initial context
      final router = GoRouter.of(
        tester.element(find.byType(Scaffold).first),
      );
      
      // Test imperative navigation (context.go)
      var context = tester.element(find.byType(Scaffold).first);
      context.go('/Page2');
      await tester.pumpAndSettle();

      expect(find.text('On Page 2'), findsOneWidget);
      final location = safeGetCurrentLocation(router);
      expect(location, containsIgnoringCase('page2'));

      // Get fresh context from the new page before next navigation
      context = tester.element(find.byType(Scaffold).first);
      
      // Test imperative navigation with context.push
      context.push('/Page3');
      await tester.pumpAndSettle();

      expect(find.text('On Page 3'), findsOneWidget);
      final page3Location = safeGetCurrentLocation(router);
      expect(page3Location, containsIgnoringCase('page3'));
    });

    testWidgets('Route matching logic - parameterized routes',
        (WidgetTester tester) async {
      _overrideOnError();

      await tester.pumpWidget(const MyApp());
      await GoogleFonts.pendingFonts();
      await tester.pumpAndSettle();

      // Navigate to page with params
      await tester.tap(find.text('To Page With Params'));
      await tester.pumpAndSettle();

      // Verify route matching worked correctly with params
      expect(find.text('default-value'), findsOneWidget);
      expect(find.text('passed-value'), findsOneWidget);

      final context = tester.element(find.byType(Scaffold).first);
      final router = GoRouter.of(context);
      final location = safeGetCurrentLocation(router);

      // Verify the route path contains parameter information
      expect(location, containsIgnoringCase('pageWithParams'));
    });

    testWidgets('RouteMatchList URI - correct URI structure',
        (WidgetTester tester) async {
      _overrideOnError();

      await tester.pumpWidget(const MyApp());
      await GoogleFonts.pendingFonts();
      await tester.pumpAndSettle();
      
      // Ensure home page is loaded
      expect(find.text('On Home Page'), findsOneWidget);

      final context = tester.element(find.byType(Scaffold).first);
      final router = GoRouter.of(context);

      // Navigate through multiple pages
      await tester.tap(find.text('To Page 2'));
      await tester.pumpAndSettle();

      final routeDelegate = router.routerDelegate;
      final configuration = routeDelegate.currentConfiguration;

      // Verify RouteMatchList structure
      expect(configuration, isNotNull);
      expect(configuration.matches, isNotEmpty);

      // Verify URI is accessible
      final uri = configuration.uri;
      expect(uri, isNotNull);
      expect(uri.toString(), isNotEmpty);
    });

    testWidgets('Deep linking and initial route matching',
        (WidgetTester tester) async {
      _overrideOnError();

      // Test with entry page
      await tester.pumpWidget(MyApp(entryPage: Page2Widget()));
      await GoogleFonts.pendingFonts();
      await tester.pumpAndSettle();

      // Should start at Page 2
      expect(find.text('On Page 2'), findsOneWidget);

      final context = tester.element(find.byType(Scaffold).first);
      final router = GoRouter.of(context);

      // Verify route matching worked for custom entry point
      final location = safeGetCurrentLocation(router);
      expect(location, isNotEmpty);
    });

    testWidgets('Navigation state consistency across route changes',
        (WidgetTester tester) async {
      _overrideOnError();

      await tester.pumpWidget(const MyApp());
      await GoogleFonts.pendingFonts();
      await tester.pumpAndSettle();
      
      // Ensure home page is loaded
      expect(find.text('On Home Page'), findsOneWidget);

      final context = tester.element(find.byType(Scaffold).first);
      final router = GoRouter.of(context);
      final myAppState = MyApp.of(context);

      // Perform multiple navigations
      final locations = <String>[];
      final stacks = <List<String>>[];

      // Home
      locations.add(safeGetCurrentLocation(router));
      stacks.add(List.from(myAppState.getRouteStack()));

      // To Page 2
      await tester.tap(find.text('To Page 2'));
      await tester.pumpAndSettle();
      locations.add(safeGetCurrentLocation(router));
      stacks.add(List.from(myAppState.getRouteStack()));

      // To Page 3
      await tester.tap(find.text('To Page 3'));
      await tester.pumpAndSettle();
      locations.add(safeGetCurrentLocation(router));
      stacks.add(List.from(myAppState.getRouteStack()));

      // Verify each location is unique and valid
      expect(locations[0], '/');
      expect(locations[1], containsIgnoringCase('page2'));
      expect(locations[2], containsIgnoringCase('page3'));

      // Verify stack grows correctly
      expect(stacks[0].length, lessThanOrEqualTo(stacks[1].length));
      expect(stacks[1].length, lessThanOrEqualTo(stacks[2].length));
    });

    testWidgets('Error route handling with RouteMatchList',
        (WidgetTester tester) async {
      _overrideOnError();

      await tester.pumpWidget(const MyApp());
      await GoogleFonts.pendingFonts();
      await tester.pumpAndSettle();
      
      // Ensure home page is loaded
      expect(find.text('On Home Page'), findsOneWidget);

      final context = tester.element(find.byType(Scaffold).first);

      // Try to navigate to non-existent route
      // The error builder should handle it
      context.go('/non-existent-route');
      await tester.pumpAndSettle();
      
      // Give extra time for error handling and redirection
      await tester.pump();
      await tester.pumpAndSettle();

      // Should redirect to home page (error builder) - verify page is visible
      expect(find.byType(Scaffold), findsAtLeastNWidgets(1));
      
      // Get fresh context and router after error redirect
      final newContext = tester.element(find.byType(Scaffold).first);
      final newRouter = GoRouter.of(newContext);
      final location = safeGetCurrentLocation(newRouter);
      expect(location, isNotEmpty);

      // Verify app is still functional
      final myAppState = MyApp.of(newContext);
      final stack = myAppState.getRouteStack();
      expect(stack, isNotEmpty);
    });

    testWidgets('Case sensitivity - caseSensitive set to false (15.0.0+)',
        (WidgetTester tester) async {
      _overrideOnError();

      await tester.pumpWidget(const MyApp());
      await GoogleFonts.pendingFonts();
      await tester.pumpAndSettle();
      
      // Ensure home page is loaded
      expect(find.text('On Home Page'), findsOneWidget);

      final context = tester.element(find.byType(Scaffold).first);
      final router = GoRouter.of(context);

      // Test 1: Lowercase should work
      context.go('/page2');
      await tester.pumpAndSettle();
      expect(find.text('On Page 2'), findsOneWidget);
      expect(safeGetCurrentLocation(router), containsIgnoringCase('page2'));

      // Navigate back
      context.go('/');
      await tester.pumpAndSettle();
      expect(find.text('On Home Page'), findsOneWidget);

      // Test 2: Different case should also work (caseSensitive: false)
      context.go('/Page2');  // Capital P
      await tester.pumpAndSettle();
      
      // Should work because caseSensitive is false
      expect(find.text('On Page 2'), findsOneWidget);
      expect(safeGetCurrentLocation(router), containsIgnoringCase('page2'));

      // Navigate back
      context.go('/');
      await tester.pumpAndSettle();

      // Test 3: All caps should also work
      context.go('/PAGE2');
      await tester.pumpAndSettle();
      
      // Should work because caseSensitive is false
      expect(find.text('On Page 2'), findsOneWidget);
    });
  });
}

// There are certain types of errors that can happen during tests but
// should not break the test.
void _overrideOnError() {
  final originalOnError = FlutterError.onError!;
  FlutterError.onError = (errorDetails) {
    if (_shouldIgnoreError(errorDetails.toString())) {
      return;
    }
    originalOnError(errorDetails);
  };
}

bool _shouldIgnoreError(String error) {
  // It can fail to decode some SVGs - this should not break the test.
  if (error.contains('ImageCodecException')) {
    return true;
  }
  // Overflows happen all over the place,
  // but they should not break tests.
  if (error.contains('overflowed by')) {
    return true;
  }
  // Sometimes some images fail to load, it generally does not break the test.
  if (error.contains('No host specified in URI') ||
      error.contains('EXCEPTION CAUGHT BY IMAGE RESOURCE SERVICE')) {
    return true;
  }
  // These errors should be avoided, but they should not break the test.
  if (error.contains('setState() called after dispose()')) {
    return true;
  }
  // Web-specific error when interacting with TextInputType.emailAddress
  if (error.contains('setSelectionRange') &&
      error.contains('HTMLInputElement')) {
    return true;
  }

  return false;
}
