# go_router 13.0.0+ Compatibility Testing

## Overview

This document explains the breaking changes introduced in go_router 13.0.0 and how our tests ensure compatibility with the upgrade from version 12.1.3 to 17.1.0.

## Breaking Changes in go_router 13.0.0

### 1. RouteMatchList Structure Changed

**What Changed:**
- The internal structure of `RouteMatchList` was refactored
- The way routes are matched and stored in the list has been updated
- Access patterns to route information may have changed

**Impact on Our Code:**
- `lib/flutter_flow/nav/nav.dart` (lines 270-278): `getCurrentLocation()` extension method
- `lib/main.dart` (lines 39-52): `getRoute()` and `getRouteStack()` methods

### 2. Matching Logic Updated

**What Changed:**
- The algorithm for matching routes has been refined
- Parameter extraction and route resolution may behave differently
- Error handling for invalid routes may have changed

**Impact on Our Code:**
- Route parameter parsing in `FFParameters.getParam()`
- Route building in `FFRoute.toRoute()`
- Navigation state management

### 3. Imperative API Refactored

**What Changed:**
- `ImperativeRouteMatch` handling has been updated
- Methods like `context.push()`, `context.go()` may have different internal behavior
- The relationship between imperative and declarative routing has been clarified

**Impact on Our Code:**
- Navigation extensions in `nav.dart`
- Route stack tracking in `main.dart`

## Test Coverage

### Integration Tests (`integration_test/test.dart`)

#### Existing Tests (Preserved)
1. **Navigate back and forth** - Ensures basic navigation flow works
2. **Passing parameters** - Verifies parameter passing through routes
3. **Back from first page** - Tests edge case of backing from root

#### New Tests for go_router 13.0.0+

1. **RouteMatchList structure - getCurrentLocation works**
   - Tests: `getCurrentLocation()` extension method
   - Verifies: RouteMatchList can be accessed and parsed correctly
   - Validates: Navigation state is accessible at each route

2. **RouteMatchList - route stack tracking**
   - Tests: `getRouteStack()` method
   - Verifies: Stack grows and shrinks correctly during navigation
   - Validates: Each route in the stack is accessible

3. **ImperativeRouteMatch handling - imperative navigation**
   - Tests: `context.go()` and `context.push()` methods
   - Verifies: Imperative navigation works correctly
   - Validates: Location tracking with imperative APIs

4. **Route matching logic - parameterized routes**
   - Tests: Route with query parameters
   - Verifies: Parameters are correctly extracted
   - Validates: Route matching works with complex URLs

5. **RouteMatchList URI - correct URI structure**
   - Tests: `configuration.uri` access
   - Verifies: URI is accessible from RouteMatchList
   - Validates: URI structure is correct

6. **Deep linking and initial route matching**
   - Tests: Custom entry points
   - Verifies: Route matching works from any initial route
   - Validates: Deep linking compatibility

7. **Navigation state consistency across route changes**
   - Tests: Multiple sequential navigations
   - Verifies: State remains consistent
   - Validates: No corruption in route stack

8. **Error route handling with RouteMatchList**
   - Tests: Invalid route navigation
   - Verifies: Error builder handles unknown routes
   - Validates: App remains stable after errors

### Unit Tests (`test/go_router_compatibility_test.dart`)

#### RouteMatchList Structure Tests

1. **currentConfiguration is accessible**
   - Direct access to `routerDelegate.currentConfiguration`
   - Validates structure is not null and contains matches

2. **RouteMatchList.last returns valid RouteMatch**
   - Tests the `.last` property
   - Ensures it returns a valid RouteMatch object

3. **ImperativeRouteMatch is handled correctly**
   - Tests type checking for `ImperativeRouteMatch`
   - Validates the `matches` property exists

4. **RouteMatchList.uri is accessible and valid**
   - Tests URI extraction from RouteMatchList
   - Validates URI format and content

#### Matching Logic Tests

5. **Routes are matched correctly**
   - Tests multiple route patterns
   - Validates each route resolves correctly

6. **Route parameters are parsed correctly**
   - Tests query parameter extraction
   - Validates parameter values match expectations

7. **Navigation stack is maintained correctly**
   - Tests stack building with push operations
   - Validates all matches are accessible

#### Error Handling Tests

8. **Error handling with invalid routes**
   - Tests navigation to non-existent routes
   - Validates graceful degradation

#### Extension Method Tests

9. **getCurrentLocation extension works**
   - Tests the custom extension on GoRouter
   - Validates it works with new RouteMatchList structure

10. **safePop works correctly**
    - Tests the NavigationExtensions
    - Validates safe navigation back

## Critical Code Sections

### 1. GoRouterLocationExtension (nav.dart:270-278)

```dart
extension GoRouterLocationExtension on GoRouter {
  String getCurrentLocation() {
    final RouteMatch lastMatch = routerDelegate.currentConfiguration.last;
    final RouteMatchList matchList = lastMatch is ImperativeRouteMatch
        ? lastMatch.matches
        : routerDelegate.currentConfiguration;
    return matchList.uri.toString();
  }
}
```

**Why This Matters:**
- Directly accesses `RouteMatchList` structure
- Handles both `ImperativeRouteMatch` and regular `RouteMatch`
- Relies on `.uri` property of RouteMatchList

**Tests Covering This:**
- `getCurrentLocation extension works with new RouteMatchList`
- `getCurrentLocation handles ImperativeRouteMatch`
- All integration tests that verify location

### 2. Route Stack Tracking (main.dart:39-52)

```dart
String getRoute([RouteMatch? routeMatch]) {
  final RouteMatch lastMatch =
      routeMatch ?? _router.routerDelegate.currentConfiguration.last;
  final RouteMatchList matchList = lastMatch is ImperativeRouteMatch
      ? lastMatch.matches
      : _router.routerDelegate.currentConfiguration;
  return matchList.uri.toString();
}

List<String> getRouteStack() =>
    _router.routerDelegate.currentConfiguration.matches
        .whereType<RouteMatch>()
        .map((e) => getRoute(e))
        .toList();
```

**Why This Matters:**
- Iterates through `matches` collection
- Filters by RouteMatch type
- Processes each match individually

**Tests Covering This:**
- `RouteMatchList - route stack tracking`
- `getRouteStack method works with new RouteMatchList structure`
- `Navigation state consistency across route changes`

## Running the Tests

### Integration Tests

```bash
# Run all integration tests
flutter test integration_test/test.dart

# Run specific test group
flutter test integration_test/test.dart --name "RouteMatchList and imperative API"
```

### Unit Tests

```bash
# Run compatibility unit tests
flutter test test/go_router_compatibility_test.dart

# Run all tests
flutter test
```

## Expected Behavior

All tests should pass, indicating that:

1. ✅ RouteMatchList structure changes are handled correctly
2. ✅ Route matching logic works with new algorithm
3. ✅ Imperative navigation APIs function properly
4. ✅ Parameter passing is not broken
5. ✅ Navigation state tracking is accurate
6. ✅ Error handling is robust
7. ✅ Extensions work with new structure

## Troubleshooting

If tests fail, check:

1. **RouteMatchList access**: Ensure `currentConfiguration` is used correctly
2. **ImperativeRouteMatch**: Verify type checking with `is ImperativeRouteMatch`
3. **URI access**: Confirm `matchList.uri` is available
4. **Matches iteration**: Check that `matches.whereType<RouteMatch>()` works
5. **Parameter extraction**: Validate query parameter parsing still works

## Migration Notes

### From go_router 12.x to 13.x+

If you're maintaining similar code:

1. **Always use `currentConfiguration.last`** instead of direct route access
2. **Check for `ImperativeRouteMatch`** when processing routes
3. **Use `matchList.uri`** for location information
4. **Filter matches with `whereType<RouteMatch>()`** to exclude non-route matches
5. **Test all navigation flows** after upgrading

## Additional Resources

- [go_router Changelog](https://pub.dev/packages/go_router/changelog)
- [go_router 13.0.0 Release Notes](https://github.com/flutter/packages/blob/main/packages/go_router/CHANGELOG.md)
- [Flutter Navigation Documentation](https://docs.flutter.dev/development/ui/navigation)
