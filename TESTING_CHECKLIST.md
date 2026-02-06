# go_router 13.0.0 Breaking Changes - Quick Reference

## What You Need to Test

### ✅ Core Breaking Changes

1. **RouteMatchList Structure**
   - ❓ Can you access `routerDelegate.currentConfiguration`?
   - ❓ Does `configuration.last` work?
   - ❓ Is `configuration.uri` accessible?
   - ❓ Can you iterate through `configuration.matches`?

2. **Matching Logic**
   - ❓ Do routes resolve to the correct pages?
   - ❓ Are query parameters extracted correctly?
   - ❓ Do path parameters work?
   - ❓ Is the navigation stack maintained?

3. **Imperative APIs**
   - ❓ Does `context.push()` work?
   - ❓ Does `context.go()` work?
   - ❓ Does `context.pop()` work?
   - ❓ Is `ImperativeRouteMatch` handled correctly?

## Code Patterns That May Break

### ❌ Direct access to route internals
```dart
// Old (may not work)
final route = router.currentRoute;
```

### ✅ Use currentConfiguration
```dart
// New (correct)
final config = router.routerDelegate.currentConfiguration;
final lastMatch = config.last;
```

### ❌ Assuming all matches are RouteMatch
```dart
// Old (may fail with ImperativeRouteMatch)
for (final match in config.matches) {
  final uri = match.uri; // ImperativeRouteMatch doesn't have uri
}
```

### ✅ Check match type
```dart
// New (correct)
final RouteMatch lastMatch = config.last;
final RouteMatchList matchList = lastMatch is ImperativeRouteMatch
    ? lastMatch.matches
    : config;
final uri = matchList.uri;
```

## Testing Checklist

Use this checklist when testing your app after the go_router upgrade:

### Navigation Flow
- [ ] Navigate from home to different pages
- [ ] Use back button on each page
- [ ] Navigate using buttons/UI elements
- [ ] Navigate programmatically with `context.go()`
- [ ] Navigate programmatically with `context.push()`

### Route Parameters
- [ ] Pass query parameters (`?param=value`)
- [ ] Pass path parameters (`/user/:id`)
- [ ] Pass extra parameters (in navigation state)
- [ ] Receive parameters in target page
- [ ] Default parameter values work

### Deep Linking
- [ ] Open app with deep link URL
- [ ] Navigate to specific page on startup
- [ ] Handle invalid deep links gracefully

### Edge Cases
- [ ] Back from first page (should stay on first page)
- [ ] Navigate to non-existent route (error handling)
- [ ] Rapid navigation (multiple taps)
- [ ] Navigation during page transition

### Custom Navigation Logic
- [ ] `getCurrentLocation()` returns correct path
- [ ] `getRouteStack()` shows correct stack
- [ ] Custom navigation extensions work
- [ ] `safePop()` behaves correctly

## Quick Verification Commands

```bash
# Run all tests
flutter test

# Run only compatibility tests
flutter test test/go_router_compatibility_test.dart

# Run integration tests
flutter test integration_test/test.dart

# Verbose output
flutter test --reporter expanded

# Test specific test
flutter test --name "RouteMatchList"
```

## Signs of Breaking Changes

Watch out for these error patterns:

### 1. Type Errors
```
type 'ImperativeRouteMatch' is not a subtype of type 'RouteMatch'
```
**Fix:** Check for `ImperativeRouteMatch` type and extract `.matches`

### 2. Null Reference Errors
```
NoSuchMethodError: The getter 'uri' was called on null
```
**Fix:** Ensure you're accessing `matchList.uri` not `match.uri`

### 3. Navigation Errors
```
Could not find a route for the current location
```
**Fix:** Verify route definitions and matching logic

## Files to Review

Priority files that use RouteMatchList:

1. ⚠️ **`lib/flutter_flow/nav/nav.dart`**
   - Lines 270-278: `getCurrentLocation()` extension
   - Uses `currentConfiguration.last` and `ImperativeRouteMatch`

2. ⚠️ **`lib/main.dart`**
   - Lines 39-52: `getRoute()` and `getRouteStack()`
   - Iterates through `configuration.matches`

3. ✅ **`integration_test/test.dart`**
   - All navigation test cases
   - New tests for RouteMatchList structure

4. ✅ **`test/go_router_compatibility_test.dart`**
   - Unit tests for breaking changes
   - Direct testing of RouteMatchList APIs

## Success Criteria

Your upgrade is successful if:

1. ✅ All tests pass
2. ✅ No runtime errors during navigation
3. ✅ Navigation state is tracked correctly
4. ✅ Parameters are passed and received
5. ✅ Back navigation works as expected
6. ✅ Deep linking functions properly
7. ✅ Error routes are handled gracefully
8. ✅ Performance is not degraded

## Need Help?

If tests fail or you encounter issues:

1. Check the error message for type mismatches
2. Review the compatibility documentation
3. Verify your go_router version: `flutter pub deps | grep go_router`
4. Compare your code with the test examples
5. Check for deprecation warnings during compilation

---

**Last Updated:** February 6, 2026  
**go_router Version:** 17.1.0  
**Breaking Changes Since:** 13.0.0
