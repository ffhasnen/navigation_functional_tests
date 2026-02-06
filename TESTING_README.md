# go_router Upgrade Testing Suite

This project contains comprehensive tests to ensure compatibility when upgrading go_router from version 12.1.3 to 17.1.0, specifically addressing breaking changes introduced in version 13.0.0.

## Overview

go_router 13.0.0 introduced significant breaking changes to:
- **RouteMatchList structure** - Internal data structure refactored
- **Matching logic** - Route resolution algorithm updated  
- **Imperative APIs** - Navigation methods behavior changed

## Test Files

### 1. Integration Tests
**File:** `integration_test/test.dart`

Contains end-to-end tests that simulate real user interactions:

#### Original Tests (3)
- ✅ Navigate back and forth
- ✅ Passing parameters
- ✅ Back from first page

#### New Tests for go_router 13.0.0+ (8)
- ✅ RouteMatchList structure - getCurrentLocation works
- ✅ RouteMatchList - route stack tracking  
- ✅ ImperativeRouteMatch handling - imperative navigation
- ✅ Route matching logic - parameterized routes
- ✅ RouteMatchList URI - correct URI structure
- ✅ Deep linking and initial route matching
- ✅ Navigation state consistency across route changes
- ✅ Error route handling with RouteMatchList

**Total: 11 integration tests**

### 2. Unit Tests
**File:** `test/go_router_compatibility_test.dart`

Direct tests of go_router API changes:

#### Test Groups
1. **go_router 13.0.0+ Compatibility Tests (14 tests)**
   - RouteMatchList structure validation
   - ImperativeRouteMatch handling
   - getCurrentLocation extension
   - URI accessibility
   - Route matching logic
   - Parameter parsing
   - Navigation stack management
   - Error handling

2. **NavigationExtensions compatibility (2 tests)**
   - safePop behavior
   - Edge case handling

3. **FFRoute conversion compatibility (2 tests)**
   - Route creation
   - Page builder validation

**Total: 18 unit tests**

## Documentation

### GO_ROUTER_COMPATIBILITY.md
Comprehensive guide covering:
- Detailed explanation of breaking changes
- Impact analysis on existing code
- Test coverage mapping
- Code examples
- Troubleshooting guide

### TESTING_CHECKLIST.md
Quick reference with:
- Testing checklist
- Common error patterns
- Code patterns to avoid
- Success criteria
- Quick verification commands

## Running Tests

### Run All Tests
```bash
flutter test
```

### Run Integration Tests Only
```bash
flutter test integration_test/test.dart
```

### Run Unit Tests Only  
```bash
flutter test test/go_router_compatibility_test.dart
```

### Run Specific Test Group
```bash
flutter test --name "RouteMatchList"
```

### Verbose Output
```bash
flutter test --reporter expanded
```

## Critical Code Protected by Tests

### 1. GoRouterLocationExtension (lib/flutter_flow/nav/nav.dart:270-278)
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

**Tested by:**
- 6 integration tests
- 4 unit tests

### 2. Route Stack Tracking (lib/main.dart:39-52)
```dart
String getRoute([RouteMatch? routeMatch]) { /* ... */ }
List<String> getRouteStack() { /* ... */ }
```

**Tested by:**
- 3 integration tests  
- 3 unit tests

## Test Strategy

### Integration Tests (E2E)
- Test through actual UI interactions
- Verify user-facing functionality
- Catch regression in real-world scenarios
- Ensure navigation flows work end-to-end

### Unit Tests (API Level)
- Test go_router APIs directly
- Verify RouteMatchList structure
- Test edge cases and error conditions
- Validate internal navigation state

## Success Criteria

All tests passing confirms:
1. ✅ RouteMatchList structure changes handled correctly
2. ✅ Route matching logic compatible  
3. ✅ Imperative navigation APIs functional
4. ✅ Parameter passing not broken
5. ✅ Navigation state tracking accurate
6. ✅ Error handling robust
7. ✅ Custom extensions compatible

## Migration Verification

After running tests, verify:
- [ ] All 29 tests pass
- [ ] No deprecation warnings
- [ ] Navigation works in debug mode
- [ ] Navigation works in release mode
- [ ] Deep links function correctly
- [ ] No runtime navigation errors

## Key Breaking Changes Covered

| Change | Test Coverage | Status |
|--------|---------------|--------|
| RouteMatchList.last | 3 tests | ✅ |
| RouteMatchList.uri | 4 tests | ✅ |
| RouteMatchList.matches | 5 tests | ✅ |
| ImperativeRouteMatch type | 4 tests | ✅ |
| getCurrentLocation() | 6 tests | ✅ |
| getRouteStack() | 3 tests | ✅ |
| Parameter extraction | 3 tests | ✅ |
| Error handling | 2 tests | ✅ |

## Troubleshooting

If tests fail:

1. **Check go_router version**
   ```bash
   flutter pub deps | grep go_router
   ```

2. **Clean and rebuild**
   ```bash
   flutter clean
   flutter pub get
   flutter test
   ```

3. **Check for type errors**
   - Look for `ImperativeRouteMatch` type issues
   - Verify `RouteMatchList` access patterns

4. **Review error messages**
   - Check stack traces for navigation code
   - Look for null reference errors
   - Verify route definitions

## Additional Resources

- [go_router Package](https://pub.dev/packages/go_router)
- [go_router Changelog](https://pub.dev/packages/go_router/changelog)  
- [Flutter Navigation Docs](https://docs.flutter.dev/development/ui/navigation)

## Support

For issues with:
- **Tests**: Review documentation files in this project
- **go_router**: Check official package documentation
- **Flutter Navigation**: Consult Flutter docs

---

**Project:** navigation_functional_tests  
**go_router Version:** 17.1.0 (upgraded from 12.1.3)  
**Breaking Changes Since:** 13.0.0  
**Test Count:** 29 tests (11 integration + 18 unit)  
**Last Updated:** February 6, 2026
