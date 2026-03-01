# Phase 3: Splash Screen & Onboarding — Implementation Plan

## Overview
Build the first-launch experience: an animated splash screen that routes to either onboarding (first launch) or home (subsequent launches), plus a 3-page horizontal swipeable onboarding flow. Also sets up GoRouter navigation for the entire app.

---

## Phase 0: Documentation Discovery — Consolidated Findings

### Allowed APIs (verified from subagent research)

**Flutter Animation** (`package:flutter/material.dart`):
- `AnimationController({duration, vsync})` — drives animation, requires `SingleTickerProviderStateMixin`
- `CurvedAnimation({parent, curve})` — applies easing curve to controller
- `Tween<double>(begin, end).animate(curvedAnimation)` — creates value range
- `FadeTransition({opacity: Animation<double>, child})` — opacity animation widget
- `ScaleTransition({scale: Animation<double>, child})` — scale animation widget
- `AnimationStatus.completed` — status to listen for in `addStatusListener`
- `controller.forward()` — starts animation, `controller.dispose()` — MUST call before `super.dispose()`

**PageView** (`package:flutter/widgets.dart`):
- `PageView({controller, onPageChanged, children})` — use `children` for fixed 3 pages (not `.builder`)
- `PageController({initialPage})` — tracks current page, must `.dispose()`
- `onPageChanged: (int page) => void` — fires when centered page changes
- `pageController.nextPage({duration, curve})` — programmatic swipe

**SharedPreferences** (`shared_preferences: ^2.3.4` — already in pubspec.yaml):
- `SharedPreferences.getInstance()` — async, returns cached instance
- `prefs.getBool('key')` — returns `bool?` (null if not set)
- `prefs.setBool('key', true)` — async write
- Legacy API is fine for MVP (no imminent deprecation)

**GoRouter** (`go_router: ^14.8.1` — already in pubspec.yaml):
- `GoRouter({initialLocation, routes})` — router configuration
- `GoRoute({path, builder})` — single route definition
- `StatefulShellRoute.indexedStack({builder, branches})` — for bottom nav (Phase 4, but routing skeleton set up now)
- `context.go('/path')` — replaces stack (for splash→onboarding/home, user can't go back)
- `context.push('/path')` — pushes on stack (for recipe detail, back button works)
- `state.pathParameters['id']` — extract path params
- `state.extra` — pass arbitrary data (e.g., matched ingredient IDs)

### Anti-Patterns to Prevent
- Do NOT use `TickerProviderStateMixin` — use `SingleTickerProviderStateMixin` (only 1 controller per screen)
- Do NOT call `super.dispose()` before `_controller.dispose()` — will trigger assertion error
- Do NOT use `context.push()` from splash — use `context.go()` to replace stack (no back to splash)
- Do NOT use `Navigator.pushReplacement` — use GoRouter's `context.go()` instead
- Do NOT use `redirect` in GoRouter for splash flow — animated splash needs to render first, redirect fires before build
- Do NOT read `_pageController.page` directly — it returns `null` before first build; track page index via `onPageChanged` instead
- Do NOT nest GoRouter config inside widgets — define it as a top-level `final` or in a dedicated file
- Do NOT hardcode colors/sizes — use `AppColors`, `AppTypography`, `AppSpacing`, `AppAnimations`, `AppDimensions` from `core/theme/theme.dart`
- Do NOT use `MaterialApp` — switch to `MaterialApp.router` when integrating GoRouter

---

## Sub-phase 3A: GoRouter Setup & App Shell

### What to implement

Create the GoRouter configuration file and convert `MaterialApp` to `MaterialApp.router`. This sets up the routing skeleton for the entire app — splash, onboarding, and placeholder home. Phase 4 will add the `StatefulShellRoute` for bottom navigation.

### Files to create

#### 1. `lib/core/config/router.dart`

```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// Import screens (will be created in 3B and 3C)
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const SplashScreen(),
    ),
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const _TempHomeScreen(), // Temp — replaced in Phase 4
    ),
  ],
);
```

- Splash at `/` (initial location)
- `/onboarding` and `/home` as top-level routes
- `_TempHomeScreen` is a simple placeholder showing "Home — Phase 4" with the categories list from the existing connection test screen
- Phase 4 replaces `/home` route with `StatefulShellRoute.indexedStack` for bottom navigation

#### 2. Update `lib/main.dart`

- Replace `MaterialApp` with `MaterialApp.router`
- Add `routerConfig: appRouter`
- Remove `home:` parameter (GoRouter handles initial screen)
- Remove `_ConnectionTestScreen` class (replaced by temp home in router file)

```dart
class MbpApp extends StatelessWidget {
  const MbpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'MBP',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: appRouter,
    );
  }
}
```

### Verification
- [ ] App compiles and launches — shows splash screen at `/`
- [ ] `MaterialApp.router` configured with `routerConfig: appRouter`
- [ ] No `home:` parameter in MaterialApp
- [ ] `flutter analyze lib/` passes with 0 issues

---

## Sub-phase 3B: Splash Screen

### What to implement

Reference: `designs_new.md` lines 20-26 (Splash Screen spec)

An animated splash screen that shows on every app launch. Logo fades in and scales from 0.8→1.0 over 1.5s, then auto-navigates to onboarding (first launch) or home (subsequent launches).

### Files to create

#### 1. `lib/features/splash/presentation/splash_screen.dart`

**Widget type**: `StatefulWidget` with `SingleTickerProviderStateMixin` (needs `AnimationController`)

**Animation setup** (in `initState`):
- `AnimationController(duration: AppAnimations.splashDuration, vsync: this)` — 1500ms
- `CurvedAnimation(parent: controller, curve: AppAnimations.curveIntro)` — `Curves.easeOut`
- `_fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(curved)`
- `_scaleAnimation = Tween<double>(begin: AppAnimations.scaleSplashStart, end: 1.0).animate(curved)` — 0.8→1.0
- `controller.forward()` — starts immediately
- `controller.addStatusListener` — when `AnimationStatus.completed`, call `_navigateAway()`

**Navigation logic** (`_navigateAway()`):
```dart
final prefs = await SharedPreferences.getInstance();
final hasSeenOnboarding = prefs.getBool('has_seen_onboarding') ?? false;
if (!mounted) return;
if (hasSeenOnboarding) {
  context.go('/home');
} else {
  context.go('/onboarding');
}
```
- Uses `context.go()` (replaces stack, no back button to splash)
- Checks `mounted` after async gap

**Layout**:
- `Scaffold(backgroundColor: AppColors.background)` — cream `#FDF5E6`
- `Center` → `FadeTransition` → `ScaleTransition` → logo content
- Logo: `Text('MBP', style: AppTypography.h1.copyWith(fontSize: 48, color: AppColors.primary))` — terracotta on cream

**Dispose**:
- `_controller.dispose()` BEFORE `super.dispose()`

### Design values used
| Token | Value | Source |
|-------|-------|--------|
| `AppAnimations.splashDuration` | 1500ms | `app_animations.dart` |
| `AppAnimations.curveIntro` | `Curves.easeOut` | `app_animations.dart` |
| `AppAnimations.scaleSplashStart` | 0.8 | `app_animations.dart` |
| `AppColors.background` | `#FDF5E6` | `app_colors.dart` |
| `AppColors.primary` | `#E07A5F` | `app_colors.dart` |

### Verification
- [ ] Splash screen shows "MBP" text fading in + scaling from 0.8→1.0 over 1.5s
- [ ] After animation completes, navigates to `/onboarding` (first launch — no SharedPreferences flag)
- [ ] Background is cream `#FDF5E6`, text is terracotta `#E07A5F`
- [ ] Back button does NOT return to splash (stack replaced via `context.go`)
- [ ] No jank or dropped frames during animation
- [ ] `_controller.dispose()` called in `dispose()` before `super.dispose()`

---

## Sub-phase 3C: Onboarding Screen

### What to implement

Reference: `designs_new.md` lines 28-36 (Onboarding spec)

A 3-page horizontal swipeable onboarding shown only on first launch. Each page has a placeholder illustration area (~40-50% height), title, and description. Dot indicators at bottom. Skip button on pages 1-2, "Boshlash" (Start) button on page 3.

### Files to create

#### 1. `lib/features/onboarding/presentation/onboarding_screen.dart`

**Widget type**: `StatefulWidget` (needs `PageController` + local state for current page)

**State**:
- `PageController _pageController`
- `int _currentPage = 0`

**Page content** (3 pages, all Uzbek Latin):

| Page | Title | Description |
|------|-------|-------------|
| 1 | "MBP ga xush kelibsiz!" | "Eng mazali o'zbek retseptlarini kashf eting" |
| 2 | "Nima pishirsam?" | "Uyingizdagi masalliqlar bilan nima tayyorlash mumkinligini bilib oling" |
| 3 | "Sevimlilaringizni saqlang" | "Yoqqan retseptlarni bir joyga yig'ing" |

**Layout structure**:
```
SafeArea
  Column
    Row (top-right): skip button "O'tkazib yuborish" (hidden on last page)
    Expanded: PageView (3 pages)
    DotIndicators row
    Bottom button: "Keyingisi" (Next) on pages 1-2, "Boshlash" (Start) on page 3
```

**Each onboarding page layout**:
```
Column (centered)
  Spacer(flex: 2)
  Placeholder container (~200x200, secondary color tint, rounded, icon)
  Spacer(flex: 1)
  Title text (AppTypography.h2, AppColors.onSurface, center)
  SizedBox(height: AppSpacing.lg)  — 16dp
  Description text (AppTypography.body, AppColors.onSurfaceVariant, center)
  Spacer(flex: 2)
```

**Dot indicators**:
- Custom widget using `AnimatedContainer`
- Active: width 24dp, `AppColors.primary`
- Inactive: width 8dp, `AppColors.disabled`
- Height: 8dp, borderRadius: 4dp
- Transition: 200ms (use `AppAnimations.heartToggle` — 200ms)
- Horizontal margin: 4dp between dots

**Skip button**:
- Top-right, `TextButton`, text: "O'tkazib yuborish"
- Touch target: min 44x44dp
- Calls `_completeOnboarding()`

**"Boshlash" / "Keyingisi" buttons**:
- Full-width, 48dp height, pill radius
- "Boshlash" uses `ElevatedButton` (terracotta primary, white text) — on last page
- "Keyingisi" uses `OutlinedButton` — on pages 1-2, calls `_pageController.nextPage(duration: AppAnimations.onboardingSwipe, curve: AppAnimations.curveIntro)` — 300ms easeOut

**Complete onboarding** (`_completeOnboarding()`):
```dart
final prefs = await SharedPreferences.getInstance();
await prefs.setBool('has_seen_onboarding', true);
if (!mounted) return;
context.go('/home');
```

**Dispose**: `_pageController.dispose()`

### Design values used
| Token | Value | Source |
|-------|-------|--------|
| `AppAnimations.onboardingSwipe` | 300ms | `app_animations.dart` |
| `AppAnimations.contentFadeIn` | 250ms | `app_animations.dart` |
| `AppAnimations.curveIntro` | `Curves.easeOut` | `app_animations.dart` |
| `AppColors.primary` | `#E07A5F` | `app_colors.dart` — active dot, start button |
| `AppColors.disabled` | `#CCCCCC` | `app_colors.dart` — inactive dots |
| `AppColors.background` | `#FDF5E6` | `app_colors.dart` — screen bg |
| `AppColors.secondary` | `#F2CC8F` | `app_colors.dart` — placeholder tint |
| `AppTypography.h2` | 24pt bold | `app_typography.dart` — page titles |
| `AppTypography.body` | 17pt normal | `app_typography.dart` — descriptions |
| `AppSpacing.lg` | 16dp | `app_spacing.dart` — screen edge, gaps |
| `AppSpacing.xl` | 24dp | `app_spacing.dart` — section gaps |
| `AppDimensions.buttonHeight` | 48dp | `app_dimensions.dart` — button height |
| `AppDimensions.touchTargetMin` | 44dp | `app_dimensions.dart` — skip button |

### Verification
- [ ] Onboarding shows 3 swipeable pages
- [ ] Each page shows placeholder illustration + title + description in Uzbek Latin
- [ ] Swipe transitions are smooth (300ms easeOut)
- [ ] Dot indicators update on page change (active = terracotta wide, inactive = gray narrow)
- [ ] Skip button visible on pages 1-2, hidden on page 3
- [ ] "Boshlash" button on page 3 navigates to `/home`
- [ ] Skip button on pages 1-2 also navigates to `/home`
- [ ] `has_seen_onboarding` flag written to SharedPreferences
- [ ] `_pageController.dispose()` called in `dispose()`

---

## Sub-phase 3D: First-Launch Detection & Flow Verification

### What to verify

The complete splash → onboarding → home flow:

1. **First launch** (no SharedPreferences flag):
   - App starts → Splash screen shows with fade+scale animation (1.5s)
   - Animation completes → navigates to Onboarding
   - User swipes through 3 pages or taps skip
   - Completes onboarding → `has_seen_onboarding = true` saved → navigates to Home

2. **Subsequent launch** (flag exists):
   - App starts → Splash screen shows with fade+scale animation (1.5s)
   - Animation completes → navigates directly to Home (skips onboarding)

3. **Edge cases**:
   - Back button on onboarding does NOT return to splash
   - Back button on home does NOT return to splash or onboarding
   - Skip button works from any onboarding page
   - "Boshlash" button only on last page

### How to test the first-launch flow again
- Clear SharedPreferences: either uninstall/reinstall the app on simulator, or add a temporary debug button

### Verification
- [ ] First launch: Splash → Onboarding → Home (complete flow)
- [ ] Second launch: Splash → Home (onboarding skipped)
- [ ] Back button never returns to splash or onboarding
- [ ] All animations use design system tokens (no hardcoded values)
- [ ] All text in Uzbek Latin (no English leaked)
- [ ] `flutter analyze lib/` passes with 0 issues

---

## Sub-phase 3E: Update README.md

### What to add

Append Phase 3 changelog to README.md following the existing format (developer + non-developer sections).

**For non-developers:**
The app now has its first real user experience. When you open the app for the first time, you see a brief animated logo, then a 3-screen welcome tour introducing the app's main features — all in Uzbek. On your second visit, the app skips the welcome and goes straight to the main screen. Navigation between screens is now handled by a proper routing system.

**For developers:**
- GoRouter configured with `MaterialApp.router` — replaces direct `home:` widget
- Routes: `/` (splash), `/onboarding`, `/home` (temp placeholder for Phase 4 shell)
- Splash screen: `StatefulWidget` + `SingleTickerProviderStateMixin`, `FadeTransition` + `ScaleTransition` (0.8→1.0 scale, 1.5s, easeOut)
- Onboarding: 3-page `PageView` with `PageController`, custom dot indicators via `AnimatedContainer`
- First-launch detection: `SharedPreferences.getBool('has_seen_onboarding')` — splash reads, onboarding writes
- Navigation: `context.go()` for splash→onboarding/home (replaces stack, no back to splash)
- All visual values from design system tokens (`AppColors`, `AppTypography`, `AppSpacing`, `AppAnimations`)
- `flutter analyze lib/` passes with 0 issues

---

## Execution Order

| Step | Sub-phase | Depends on | Deliverable |
|------|-----------|-----------|-------------|
| 1 | 3A | Phase 2 (done) | GoRouter config + `MaterialApp.router` |
| 2 | 3B | 3A | Splash screen with animation + navigation logic |
| 3 | 3C | 3A | Onboarding screen with PageView + SharedPreferences |
| 4 | 3D | 3B + 3C | Full flow verification (first launch + subsequent) |
| 5 | 3E | 3D | README.md updated with Phase 3 changelog |

**Not parallelizable**: Each step depends on the previous. 3B and 3C both need the router from 3A. 3D needs both screens. 3E needs verified results.

---

## Files Created/Modified Summary

### New files (3):
```
lib/core/config/router.dart
lib/features/splash/presentation/splash_screen.dart
lib/features/onboarding/presentation/onboarding_screen.dart
```

### Modified files (2):
```
lib/main.dart  — MaterialApp → MaterialApp.router + routerConfig
README.md      — Phase 3 changelog appended
```

### No new dependencies needed
- `go_router`, `shared_preferences` already in pubspec.yaml
- `AnimationController`, `FadeTransition`, `ScaleTransition`, `PageView` all from Flutter SDK
