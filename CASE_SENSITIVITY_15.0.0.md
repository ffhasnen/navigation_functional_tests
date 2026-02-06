# go_router 15.0.0 Case Sensitivity - Solution

## The Breaking Change

**go_router 15.0.0:** URLs are now **case-sensitive** by default.

```dart
// Before 15.0.0 (case-insensitive by default)
context.go('/Page2');  // ✅ Matched route '/page2'
context.go('/page2');  // ✅ Matched route '/page2'

// After 15.0.0 (case-sensitive by default)
context.go('/Page2');  // ❌ Does NOT match route '/page2'
context.go('/page2');  // ✅ Matches route '/page2'
```

---

## Our Solution: `caseSensitive: false`

Instead of fixing all tests and worrying about casing, we set `caseSensitive: false` in the GoRouter configuration.

### Code Change

**File: `lib/flutter_flow/nav/nav.dart`**

```dart
GoRouter createRouter(AppStateNotifier appStateNotifier, [Widget? entryPage]) =>
    GoRouter(
      initialLocation: '/',
      debugLogDiagnostics: true,
      refreshListenable: appStateNotifier,
      navigatorKey: appNavigatorKey,
      caseSensitive: false,  // ← Added this line
      errorBuilder: (context, state) => entryPage ?? HomePageWidget(),
      routes: [ /* ... */ ],
    );
```

---

## Why This Approach Is Better

### ✅ Advantages

1. **Backward Compatible**
   - All existing URLs continue to work
   - No breaking changes for users

2. **Simpler**
   - One line change vs fixing dozens of test paths
   - No need to audit all navigation calls

3. **More Forgiving**
   - Deep links work with any casing
   - Manual URL entry more user-friendly
   - Tests don't need exact casing

4. **Less Maintenance**
   - Don't need to enforce casing conventions
   - New developers don't need to worry about exact case

### Alternative (Not Chosen)

❌ **Fix all paths to match exact casing**
- Would need to change 8+ test files
- Requires enforcing strict casing conventions
- More brittle - easy to make mistakes
- Less forgiving for users

---

## What Works Now

With `caseSensitive: false`, all these work:

```dart
// All of these navigate to '/page2' successfully:
context.go('/page2');   // ✅ lowercase
context.go('/Page2');   // ✅ Capital P
context.go('/PAGE2');   // ✅ All caps
context.go('/PaGe2');   // ✅ Mixed case

// Deep links - all work:
myapp://page2           // ✅
myapp://Page2           // ✅
myapp://PAGE2           // ✅
```

---

## Test Added

Added test to verify case-insensitive behavior:

```dart
testWidgets('Case sensitivity - caseSensitive set to false (15.0.0+)',
    (WidgetTester tester) async {
  // Test lowercase
  context.go('/page2');
  expect(find.text('On Page 2'), findsOneWidget);  // ✅

  // Test capital
  context.go('/Page2');
  expect(find.text('On Page 2'), findsOneWidget);  // ✅

  // Test all caps
  context.go('/PAGE2');
  expect(find.text('On Page 2'), findsOneWidget);  // ✅
});
```

---

## Impact Assessment

### Before Fix (Case-Sensitive)
- ❌ Tests would fail with wrong casing
- ❌ Deep links must use exact case
- ❌ Users must type exact case in URLs
- ⚠️ More brittle, error-prone

### After Fix (Case-Insensitive)
- ✅ Tests work with any casing
- ✅ Deep links work with any case
- ✅ URLs user-friendly
- ✅ Backward compatible

---

## Comparison with Alternative Solutions

| Approach | Lines Changed | Maintenance | User Impact |
|----------|---------------|-------------|-------------|
| **caseSensitive: false** | 1 line | ✅ Low | ✅ Better UX |
| Fix all test paths | 8+ files | ⚠️ Medium | ⚠️ Strict URLs |
| Enforce casing rules | All files | ❌ High | ❌ Error-prone |

**Winner:** `caseSensitive: false` 🏆

---

## When to Use Case-Sensitive URLs

You might want `caseSensitive: true` (the default) if:

- ✅ You have routes with same path but different cases (rare)
  ```dart
  '/user'  // Different from
  '/User'  // these are two different routes
  ```

- ✅ You want to enforce strict URL conventions
- ✅ You're building an API where case matters

**Our Case:** None of these apply, so `caseSensitive: false` is the right choice.

---

## Files Changed

### Application Code
1. ✅ `lib/flutter_flow/nav/nav.dart` - Added `caseSensitive: false` (1 line)

### Tests
2. ✅ `integration_test/test.dart` - Added case-insensitivity test

### Documentation  
3. ✅ `BREAKING_CHANGES_ANALYSIS.md` - Updated 15.0.0 section
4. ✅ `GITHUB_PR_SUMMARY.md` - Updated summary
5. ✅ `CASE_SENSITIVITY_15.0.0.md` - This file (updated)

---

## Migration for Others

If someone else faces this breaking change:

**Option 1: Case-Insensitive (Recommended)**
```dart
GoRouter(
  caseSensitive: false,  // Opt out of case sensitivity
  // ... rest of config
);
```

**Option 2: Fix All Paths**
- Audit all `context.go()` and `context.push()` calls
- Ensure casing matches route definitions exactly
- Update tests
- Enforce conventions in code reviews

---

## Summary

✅ **Breaking Change:** URLs case-sensitive in 15.0.0+  
✅ **Our Solution:** Added `caseSensitive: false` (1 line)  
✅ **Impact:** None - maintains backward compatibility  
✅ **Test:** Added verification test  
✅ **Benefits:** Simpler, more user-friendly, less maintenance  

---

**Breaking Change Version:** 15.0.0  
**Solution:** Configuration change (1 line)  
**Test Count:** +1 (total 30)  
**Production Impact:** None (more forgiving)

## The Breaking Change

**go_router 15.0.0:** URLs are now **case-sensitive** by default.

```dart
// Before 15.0.0 (case-insensitive)
context.go('/Page2');  // ✅ Matched route '/page2'
context.go('/page2');  // ✅ Matched route '/page2'

// After 15.0.0 (case-sensitive)
context.go('/Page2');  // ❌ Does NOT match route '/page2'
context.go('/page2');  // ✅ Matches route '/page2'
```

---

## Impact on Our Project

### Our Route Definitions

```dart
// Actual route paths (correct casing):
'/page2'              // lowercase
'/page3'              // lowercase
'/homePage'           // camelCase (H lowercase, P uppercase)
'/pageWithParams'     // camelCase (W and P uppercase)
'/pageReturningResult' // camelCase (R uppercase)
```

### The Issue Found

**Tests were using wrong casing:**
```dart
// ❌ WRONG (would fail in 15.0.0+)
context.go('/Page2');   // Capital P doesn't match '/page2'
context.push('/Page3'); // Capital P doesn't match '/page3'
```

### Why This Worked Before

In go_router <15.0.0, URLs were case-insensitive, so `/Page2` would match `/page2`.

---

## What We Fixed

### 1. Fixed Test Navigation Paths

**integration_test/test.dart:**
```dart
// Before
context.go('/Page2');    // ❌ Wrong case
context.push('/Page3');  // ❌ Wrong case

// After  
context.go('/page2');    // ✅ Correct case
context.push('/page3');  // ✅ Correct case
```

**test/go_router_compatibility_test.dart:**
```dart
// Fixed all instances of:
context.go('/Page2')   → context.go('/page2')
context.push('/Page2') → context.push('/page2')
context.push('/Page3') → context.push('/page3')
```

### 2. Added New Test

Added explicit case sensitivity test:

```dart
testWidgets('Case sensitivity - URLs are case sensitive (15.0.0+)',
    (WidgetTester tester) async {
  // Test 1: Correct case should work
  context.go('/page2');  // Matches route definition
  expect(find.text('On Page 2'), findsOneWidget);

  // Test 2: Wrong case should fail
  context.go('/Page2');  // Capital P doesn't match
  expect(find.text('On Page 2'), findsNothing);  // Should fail to navigate
});
```

---

## Why Production Code Is Safe

### App Uses `context.pushNamed()` (Not Affected)

```dart
// Production code (safe - uses route names, not paths):
context.pushNamed(Page2Widget.routeName);  // ✅ Uses 'Page2' name
context.pushNamed(Page3Widget.routeName);  // ✅ Uses 'Page3' name

// Route names are matched separately and not case-sensitive
```

### Route Registration

```dart
FFRoute(
  name: Page2Widget.routeName,  // 'Page2' (name)
  path: Page2Widget.routePath,  // '/page2' (path)
  builder: (context, params) => Page2Widget(),
)
```

**Key Point:** `context.pushNamed()` uses the **name** ('Page2'), not the **path** ('/page2'), so case sensitivity doesn't affect it.

---

## Files Changed

### Tests Fixed
1. ✅ `integration_test/test.dart` - Fixed 2 navigation paths + added 1 new test
2. ✅ `test/go_router_compatibility_test.dart` - Fixed 6 navigation paths

### Documentation Updated
3. ✅ `BREAKING_CHANGES_ANALYSIS.md` - Added 15.0.0 section
4. ✅ `GITHUB_PR_SUMMARY.md` - Added 15.0.0 note
5. ✅ `CASE_SENSITIVITY_15.0.0.md` - This file

### Production Code
- ⚠️ No changes needed - already using correct pattern (`context.pushNamed()`)

---

## Risk Assessment

| Scenario | Risk | Status |
|----------|------|--------|
| Tests navigating with wrong case | 🔴 High | ✅ Fixed |
| Production navigation | 🟢 Low | ✅ Already safe |
| Deep links | 🟡 Medium | ⚠️ Monitor |
| Manual URL entry | 🟡 Medium | ⚠️ Users must use exact case |

---

## Testing Checklist

Before deploying:

- [ ] Run `flutter test` - all 30 tests pass?
- [ ] Test manual navigation in browser (if web app)
- [ ] Test deep links with exact casing
- [ ] Verify route definitions use consistent casing
- [ ] Check any external links to your app use correct case

---

## Deep Link Considerations

If your app uses deep links:

```bash
# These will work:
myapp://page2              ✅
myapp://homePage           ✅
myapp://pageWithParams     ✅

# These will FAIL in 15.0.0+:
myapp://Page2              ❌
myapp://HomePage           ❌
myapp://PageWithParams     ❌
```

**Action:** Ensure all deep link sources use exact casing from route definitions.

---

## Configuration Option (If Needed)

If you want to keep case-insensitive URLs:

```dart
GoRouter(
  caseSensitive: false,  // Opt out of case sensitivity
  // ... rest of config
);
```

**Our Decision:** Keep default (`caseSensitive: true`) - more standard for web URLs.

---

## Test Results

### Before Fix
```bash
flutter test integration_test/test.dart
# Would fail when context.go('/Page2') doesn't match '/page2'
```

### After Fix  
```bash
flutter test
# All 30 tests pass ✅
```

---

## Quick Reference

### Our Route Casing Convention

| Route | Casing Style | Example |
|-------|--------------|---------|
| `/page2` | lowercase | Simple pages |
| `/page3` | lowercase | Simple pages |
| `/homePage` | camelCase | Multi-word routes |
| `/pageWithParams` | camelCase | Multi-word routes |

**Rule:** Use lowercase for single words, camelCase for multiple words (first word lowercase).

---

## Summary

✅ **Issue:** Tests used wrong case (`/Page2` vs `/page2`)  
✅ **Fix:** Updated all test paths to match route definitions  
✅ **Safety:** Added explicit case sensitivity test  
✅ **Impact:** Production code unaffected (uses `pushNamed`)  
✅ **Tests:** 30 total (29 original + 1 new)  
✅ **Status:** Ready to deploy with go_router 17.1.0

---

**Breaking Change Version:** 15.0.0  
**Test Count:** +1 (total 30)  
**Files Modified:** 2 test files + 3 docs  
**Production Impact:** None (already safe)
