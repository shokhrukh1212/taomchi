# Phase 4: Navigation Shell & Home Screen — Implementation Plan

## Overview
Build the bottom navigation shell with 4 persistent tabs (Home, Search, Nima pishirsam?, Favorites) using GoRouter's StatefulShellRoute, and implement the Home screen with category carousels and reusable recipe cards.

---

## Phase 0: Documentation Discovery — Consolidated Findings

### Allowed APIs (verified from subagent research)

**GoRouter StatefulShellRoute** (`go_router: ^14.8.1` — already in pubspec.yaml):
- `StatefulShellRoute.indexedStack({required branches, builder})` — shell route with persistent tab state
- `StatefulShellBranch({required routes, navigatorKey, initialLocation})` — defines each tab
- `StatefulNavigationShell.goBranch(index, {initialLocation})` — switch tabs programmatically
- `context.push('/path')` — push detail screens within tab's Navigator
- `context.go('/path')` — replace navigation stack (for splash→shell transition)

**Flutter Navigation** (`package:flutter/material.dart`):
- `NavigationBar({destinations, selectedIndex, onDestinationSelected})` — Material 3 bottom nav
- `NavigationDestination({icon, selectedIcon, label})` — individual tab destination
- `GlobalKey<NavigatorState>()` — unique key per branch Navigator

**Riverpod Providers** (already in codebase):
- `categoriesProvider` — `FutureProvider<List<Category>>` returns all categories sorted
- `recipesByCategoryProvider` — `FutureProvider.family<List<Recipe>, String>` returns recipes per category
- `categoryRepositoryProvider` — singleton `Provider<CategoryRepository>`
- `recipeRepositoryProvider` — singleton `Provider<RecipeRepository>`

**Image Caching** (`cached_network_image: ^3.4.1` — already in pubspec.yaml):
- `CachedNetworkImage({imageUrl, placeholder, errorWidget, fit, width, height})`
- Use `BoxFit.cover` for card images

**Theme Tokens** (all verified from codebase):
- `AppColors.primary` (#E07A5F), `.background` (#FDF5E6), `.onSurface` (#333333)
- `AppTypography.h2` (24pt bold), `.bodySemibold` (16pt w600), `.caption` (13pt)
- `AppSpacing.screenEdge` (16dp), `.sectionGap` (24dp), `.cardGap` (8dp)
- `AppDimensions.recipeCardWidth` (160dp), `.recipeCardHeight` (200dp), `.bottomNavHeight` (56dp), `.radiusCard` (8dp)
- `AppAnimations.microPress` (100ms), `.scalePress` (0.96), `.pageTransition` (300ms), `.shimmerCycle` (900ms)

### Anti-Patterns to Prevent

- Do NOT use `BottomNavigationBar` (deprecated) — use `NavigationBar` (Material 3)
- Do NOT use `ShellRoute` — use `StatefulShellRoute.indexedStack` for persistent tab state
- Do NOT hardcode colors/sizes — use `AppColors`, `AppTypography`, `AppSpacing`, `AppDimensions`
- Do NOT load all recipes at once — use `recipesByCategoryProvider(categoryId)` per carousel
- Do NOT use a floating action button for "Nima pishirsam?" — it's a tab destination
- Do NOT use spinners for loading — use skeleton shimmer placeholders
- Do NOT use scrollable tabs in bottom nav (Material Design anti-pattern)
- Do NOT add `setState()` for tab switching — use `navigationShell.goBranch(index)`

---

## Sub-phase 4A: Add Shimmer Package & Create Shared Widgets Directory

### What to implement

Add shimmer package for skeleton loading animations (not currently in pubspec.yaml).

### Files to modify

#### 1. `mbp/pubspec.yaml`

Add under dependencies:
```yaml
dependencies:
  # ... existing deps
  shimmer: ^3.0.0
```

Then run `flutter pub get`.

### Files to create

#### 2. `lib/shared/widgets/widgets.dart` (barrel export)

```dart
export 'recipe_card.dart';
export 'skeleton_card.dart';
export 'category_carousel.dart';
```

### Verification
- [ ] `flutter pub get` completes successfully
- [ ] `shimmer` package appears in pubspec.lock
- [ ] `lib/shared/widgets/widgets.dart` exists

---

## Sub-phase 4B: Recipe Card Component

### What to implement

Create a reusable recipe card widget used across Home, Search, Favorites, and Ingredient Results screens.

Reference: `designs_new.md` line 9 (card style), `CLAUDE.md` lines 316-325

### Files to create

#### 1. `lib/shared/widgets/recipe_card.dart`

**Widget type**: `StatefulWidget` (needs animation state for press feedback)

**Props**:
- `Recipe recipe` — the recipe data to display
- `VoidCallback? onTap` — callback when card is tapped
- `double? width` — override default width (160dp)
- `double? height` — override default height (200dp)

**Layout structure**:
```
Card (8dp radius, 2dp elevation)
  Column
    ClipRRect (top corners 8dp)
      CachedNetworkImage (3:2 aspect, BoxFit.cover)
        - placeholder: Shimmer container
        - errorWidget: Container with recipe initial or icon
    Padding (12dp internal)
      Column
        Text (title, bodySemibold, max 2 lines, ellipsis)
        SizedBox (4dp)
        Row
          Icon (clock) + Text (cook time, caption)
          Spacer
          DifficultyBadge (pill, 8dp radius)
```

**Press feedback animation**:
- `GestureDetector` wrapping `AnimatedScale`
- Scale to 0.96x on tap down, 1.0x on tap up/cancel
- Duration: `AppAnimations.microPress` (100ms)
- Curve: `AppAnimations.curveIntro` (easeOut)

**Difficulty badge mapping**:
- `oson` → "Oson" (green tint)
- `o_rta` → "O'rta" (yellow tint)
- `qiyin` → "Qiyin" (orange tint)

### Design values used
| Token | Value | Source |
|-------|-------|--------|
| `AppDimensions.recipeCardWidth` | 160dp | `app_dimensions.dart` |
| `AppDimensions.recipeCardHeight` | 200dp | `app_dimensions.dart` |
| `AppDimensions.radiusCard` | 8dp | `app_dimensions.dart` |
| `AppDimensions.elevationCard` | 2dp | `app_dimensions.dart` |
| `AppSpacing.cardPadding` | 12dp | `app_spacing.dart` |
| `AppTypography.bodySemibold` | 16pt w600 | `app_typography.dart` |
| `AppTypography.caption` | 13pt | `app_typography.dart` |
| `AppAnimations.microPress` | 100ms | `app_animations.dart` |
| `AppAnimations.scalePress` | 0.96 | `app_animations.dart` |

### Verification
- [ ] RecipeCard renders with image, title, cook time, difficulty badge
- [ ] Press feedback scales card to 0.96x
- [ ] Placeholder shows when `imageUrl` is null
- [ ] Title truncates with ellipsis after 2 lines
- [ ] Card dimensions are 160x200dp

---

## Sub-phase 4C: Skeleton Card Component

### What to implement

Create a skeleton loading placeholder that matches recipe card dimensions for shimmer loading states.

### Files to create

#### 1. `lib/shared/widgets/skeleton_card.dart`

**Widget type**: `StatelessWidget`

**Layout structure** (matches RecipeCard):
```
Container (160x200dp, 8dp radius, surface color)
  Shimmer.fromColors
    Column
      Container (image placeholder, 3:2 aspect, gray)
      Padding (12dp)
        Column
          Container (title line 1, 80% width, 16dp height, gray)
          SizedBox (4dp)
          Container (title line 2, 60% width, 16dp height, gray)
          SizedBox (8dp)
          Row
            Container (cook time, 50dp width, 12dp height)
            Spacer
            Container (badge, 40dp width, 20dp height, pill radius)
```

**Shimmer configuration**:
- `baseColor`: `AppColors.disabled.withOpacity(0.3)`
- `highlightColor`: `AppColors.background`
- `period`: `AppAnimations.shimmerCycle` (900ms)

### Verification
- [ ] SkeletonCard matches RecipeCard dimensions (160x200dp)
- [ ] Shimmer animation cycles left-to-right in 900ms
- [ ] Multiple SkeletonCards animate in sync (LinkedIn-style)

---

## Sub-phase 4D: Category Carousel Component

### What to implement

Create a horizontal scrolling carousel widget for a single category section.

### Files to create

#### 1. `lib/shared/widgets/category_carousel.dart`

**Widget type**: `ConsumerWidget` (needs Riverpod for recipe data)

**Props**:
- `Category category` — the category to display
- `void Function(Recipe recipe)? onRecipeTap` — callback when a recipe card is tapped

**Layout structure**:
```
Column
  Padding (screenEdge horizontal, sectionGap/2 vertical)
    Text (category.nameUz, AppTypography.h2)
  SizedBox
    height: recipeCardHeight (200dp)
    child: recipesByCategoryProvider(category.id).when(
      loading: () => ListView.builder(horizontal, 3 skeleton cards)
      error: (e, _) => Center(Text("Yuklash xatosi"))
      data: (recipes) => recipes.isEmpty
        ? SizedBox.shrink() // Hide empty categories
        : ListView.builder(horizontal, recipe cards)
    )
```

**ListView.builder configuration**:
- `scrollDirection: Axis.horizontal`
- `padding: EdgeInsets.symmetric(horizontal: AppSpacing.screenEdge)`
- `itemCount: recipes.length` (or 3 for skeleton)
- Card separator: `SizedBox(width: AppSpacing.cardGap)` (8dp)

### Design values used
| Token | Value | Usage |
|-------|-------|-------|
| `AppTypography.h2` | 24pt bold | Category title |
| `AppSpacing.screenEdge` | 16dp | Left/right padding |
| `AppSpacing.cardGap` | 8dp | Between cards |
| `AppDimensions.recipeCardHeight` | 200dp | Carousel height |

### Verification
- [ ] Category title displays in h2 style
- [ ] Horizontal scroll works smoothly
- [ ] Loading state shows 3 skeleton cards
- [ ] Error state shows "Yuklash xatosi" message
- [ ] Empty categories return `SizedBox.shrink()` (hidden)
- [ ] Cards have 8dp gap between them

---

## Sub-phase 4E: Navigation Shell with Bottom Nav

### What to implement

Create the navigation shell with Material 3 NavigationBar containing 4 tabs. This replaces the temporary `/home` route.

Reference: `designs_new.md` line 15, `CLAUDE.md` lines 294-301

### Files to create

#### 1. `lib/features/navigation/presentation/navigation_shell.dart`

**Widget type**: `StatelessWidget`

**Props**:
- `StatefulNavigationShell navigationShell` — from GoRouter builder

**Layout structure**:
```
Scaffold
  body: navigationShell (renders current branch)
  bottomNavigationBar: NavigationBar
    height: bottomNavHeight (56dp)
    backgroundColor: AppColors.surface
    indicatorColor: AppColors.primary.withOpacity(0.15)
    selectedIndex: navigationShell.currentIndex
    onDestinationSelected: (index) => _onTabSelected(index)
    destinations: [
      NavigationDestination(icon: home_outlined, selectedIcon: home, label: "Bosh sahifa")
      NavigationDestination(icon: search_outlined, selectedIcon: search, label: "Qidiruv")
      NavigationDestination(icon: kitchen_outlined, selectedIcon: kitchen, label: "Nima pishirsam?")
      NavigationDestination(icon: favorite_outline, selectedIcon: favorite, label: "Sevimlilar")
    ]
```

**Tab selection logic**:
```dart
void _onTabSelected(int index) {
  navigationShell.goBranch(
    index,
    initialLocation: index == navigationShell.currentIndex, // Pop to root if same tab
  );
}
```

**"Nima pishirsam?" emphasis** (tab index 2):
- Custom icon container with accent background
- Or use `Icon` with `color: AppColors.primary` when not selected
- Implementation detail: Wrap icon in `Container` with pill background

### Design values used
| Token | Value | Usage |
|-------|-------|-------|
| `AppDimensions.bottomNavHeight` | 56dp | Nav bar height |
| `AppDimensions.iconMd` | 24dp | Tab icons |
| `AppColors.primary` | #E07A5F | Selected state |
| `AppColors.onSurfaceVariant` | #666666 | Unselected state |
| `AppTypography.tabLabel` | 11pt w500 | Tab labels |

### Verification
- [ ] Bottom nav shows 4 tabs with correct icons
- [ ] Selected tab has filled icon + label + indicator
- [ ] Unselected tabs show outline icon only (no label with 4+ tabs)
- [ ] Tapping tab switches content
- [ ] Tapping active tab pops to root of that branch
- [ ] "Nima pishirsam?" tab is visually distinct (centered, accent color)

---

## Sub-phase 4F: Update Router Configuration

### What to implement

Replace the temporary `/home` route with `StatefulShellRoute.indexedStack` containing 4 branches. Keep splash and onboarding routes outside the shell.

### Files to modify

#### 1. `lib/core/config/router.dart`

**Navigator keys** (add at file top):
```dart
final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _homeNavigatorKey = GlobalKey<NavigatorState>();
final _searchNavigatorKey = GlobalKey<NavigatorState>();
final _ingredientNavigatorKey = GlobalKey<NavigatorState>();
final _favoritesNavigatorKey = GlobalKey<NavigatorState>();
```

**Route structure**:
```dart
final appRouter = GoRouter(
  initialLocation: '/',
  navigatorKey: _rootNavigatorKey,
  routes: [
    // Pre-shell routes (splash, onboarding)
    GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
    GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),

    // Main shell with bottom navigation
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return NavigationShell(navigationShell: navigationShell);
      },
      branches: [
        // Tab 0: Home
        StatefulShellBranch(
          navigatorKey: _homeNavigatorKey,
          routes: [
            GoRoute(
              path: '/home',
              builder: (_, __) => const HomeScreen(),
              routes: [
                GoRoute(
                  path: 'recipe/:recipeId',
                  builder: (_, state) => RecipeDetailScreen(
                    recipeId: state.pathParameters['recipeId']!,
                  ),
                ),
              ],
            ),
          ],
        ),
        // Tab 1: Search (placeholder for Phase 6)
        StatefulShellBranch(
          navigatorKey: _searchNavigatorKey,
          routes: [
            GoRoute(
              path: '/search',
              builder: (_, __) => const _PlaceholderScreen(title: 'Qidiruv'),
            ),
          ],
        ),
        // Tab 2: Ingredient Selection (placeholder for Phase 7)
        StatefulShellBranch(
          navigatorKey: _ingredientNavigatorKey,
          routes: [
            GoRoute(
              path: '/ingredient',
              builder: (_, __) => const _PlaceholderScreen(title: 'Nima pishirsam?'),
            ),
          ],
        ),
        // Tab 3: Favorites (placeholder for Phase 8)
        StatefulShellBranch(
          navigatorKey: _favoritesNavigatorKey,
          routes: [
            GoRoute(
              path: '/favorites',
              builder: (_, __) => const _PlaceholderScreen(title: 'Sevimlilar'),
            ),
          ],
        ),
      ],
    ),
  ],
);
```

**Placeholder screen** (temporary for tabs 1-3):
```dart
class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Text('$title — Phase X', style: AppTypography.h2),
      ),
    );
  }
}
```

**Remove**: Delete `_TempHomeScreen` class (no longer needed).

### Verification
- [ ] Splash → Onboarding (first launch) → Home tab works
- [ ] Splash → Home tab (subsequent launch) works
- [ ] Bottom nav appears on home screen
- [ ] All 4 tabs are tappable and switch content
- [ ] Tab state persists when switching (scroll position preserved)
- [ ] Back button does NOT exit app from Home (first tab)
- [ ] `flutter analyze lib/` passes with 0 issues

---

## Sub-phase 4G: Home Screen Implementation

### What to implement

Create the main Home screen with vertical scroll of category carousels.

Reference: `designs_new.md` lines 38-48, `CLAUDE.md` lines 305-339

### Files to create

#### 1. `lib/features/home/presentation/home_screen.dart`

**Widget type**: `ConsumerWidget` (needs Riverpod for category data)

**Layout structure**:
```
Scaffold
  backgroundColor: AppColors.background
  appBar: AppBar
    title: Text("MBP", style: h1.copyWith(fontSize: 28))
    centerTitle: false
    backgroundColor: AppColors.background
    elevation: 0
  body: RefreshIndicator
    onRefresh: () async {
      ref.invalidate(categoriesProvider);
      // Wait for reload
    }
    child: categoriesProvider.when(
      loading: () => _buildSkeletonHome()
      error: (e, _) => _buildErrorState(e, ref)
      data: (categories) => _buildCategoryList(categories)
    )
```

**Category list builder**:
```dart
Widget _buildCategoryList(List<Category> categories) {
  // Filter out empty categories happens in CategoryCarousel
  return ListView.separated(
    padding: EdgeInsets.only(
      top: AppSpacing.lg,
      bottom: AppSpacing.xxl, // Extra space for bottom nav
    ),
    itemCount: categories.length,
    separatorBuilder: (_, __) => SizedBox(height: AppSpacing.sectionGap),
    itemBuilder: (context, index) => CategoryCarousel(
      category: categories[index],
      onRecipeTap: (recipe) => context.push('/home/recipe/${recipe.id}'),
    ),
  );
}
```

**Skeleton loading state**:
```dart
Widget _buildSkeletonHome() {
  return ListView.builder(
    itemCount: 4, // Show 4 skeleton categories
    itemBuilder: (_, __) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Skeleton category title
        Padding(
          padding: EdgeInsets.all(AppSpacing.screenEdge),
          child: Shimmer.fromColors(
            child: Container(width: 120, height: 24, color: Colors.white),
          ),
        ),
        // Skeleton carousel
        SizedBox(
          height: AppDimensions.recipeCardHeight,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 3,
            itemBuilder: (_, __) => Padding(
              padding: EdgeInsets.only(left: AppSpacing.screenEdge),
              child: SkeletonCard(),
            ),
          ),
        ),
        SizedBox(height: AppSpacing.sectionGap),
      ],
    ),
  );
}
```

**Error state**:
```dart
Widget _buildErrorState(Object error, WidgetRef ref) {
  return Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.error_outline, size: 48, color: AppColors.error),
        SizedBox(height: AppSpacing.lg),
        Text("Ma'lumotlarni yuklashda xatolik", style: AppTypography.body),
        SizedBox(height: AppSpacing.lg),
        ElevatedButton(
          onPressed: () => ref.invalidate(categoriesProvider),
          child: Text("Qayta urinish"),
        ),
      ],
    ),
  );
}
```

### Design values used
| Token | Value | Usage |
|-------|-------|-------|
| `AppColors.background` | #FDF5E6 | Screen background |
| `AppTypography.h1` | 34pt bold | App title (scaled to 28pt) |
| `AppSpacing.sectionGap` | 24dp | Between category sections |
| `AppSpacing.screenEdge` | 16dp | Horizontal padding |
| `AppSpacing.xxl` | 32dp | Bottom padding for nav clearance |

### Verification
- [ ] Home screen loads categories from Supabase
- [ ] Each category displays as horizontal carousel
- [ ] Empty categories are hidden (not shown)
- [ ] Pull-to-refresh triggers skeleton reload
- [ ] Error state shows retry button
- [ ] Tapping recipe card navigates to detail (Phase 5 placeholder)
- [ ] Vertical scroll works smoothly
- [ ] App bar shows "MBP" title
- [ ] All text in Uzbek Latin

---

## Sub-phase 4H: Flow Verification

### What to verify

Complete end-to-end testing of the navigation flow:

1. **First launch flow**:
   - App starts → Splash (1.5s) → Onboarding (3 pages) → Home tab
   - `has_seen_onboarding` flag saved

2. **Subsequent launch flow**:
   - App starts → Splash (1.5s) → Home tab (skip onboarding)

3. **Navigation shell behavior**:
   - All 4 tabs switch correctly
   - Tab state persists (scroll position, form input if any)
   - Tapping active tab pops to root
   - Back button does not exit app from Home

4. **Home screen functionality**:
   - Categories load from Supabase
   - Horizontal carousels scroll smoothly
   - Recipe cards display: image, title, cook time, difficulty
   - Pull-to-refresh triggers reload
   - Error state shows retry option
   - Empty categories are hidden

5. **Recipe card interactions**:
   - Press scales to 0.96x
   - Tap navigates to detail (placeholder for now)

### Edge cases to test:
- [ ] Network error on category load → Error state → Retry works
- [ ] Empty database → Shows empty state or "Hali retseptlar yo'q"
- [ ] Image load failure → Placeholder icon shown
- [ ] Very long recipe title → Truncates with ellipsis after 2 lines
- [ ] Rotating device (if portrait lock not set)

### Verification
- [ ] First launch: Splash → Onboarding → Home (complete flow)
- [ ] Second launch: Splash → Home (onboarding skipped)
- [ ] All 4 bottom nav tabs work
- [ ] Home screen shows category carousels with recipe cards
- [ ] Recipe card press feedback works (0.96x scale)
- [ ] Pull-to-refresh shows skeleton shimmer (not spinner)
- [ ] Back button behavior correct (stays in app)
- [ ] All animations use design system tokens (no hardcoded values)
- [ ] All text in Uzbek Latin (no English leaked)
- [ ] `flutter analyze lib/` passes with 0 issues

---

## Sub-phase 4I: Update README.md

### What to add

Append Phase 4 changelog to README.md following the existing format.

**For non-developers:**
The app now has its main navigation structure. A bottom bar with 4 tabs lets you switch between Home (recipe browsing), Search, "Nima pishirsam?" (ingredient-based discovery), and Favorites. The Home tab displays recipe categories as horizontal scrollable carousels — each category shows recipe cards with images, titles, cooking times, and difficulty badges. The app remembers which tab you were on and your scroll position when switching between tabs.

**For developers:**
- GoRouter `StatefulShellRoute.indexedStack` provides persistent tab navigation with 4 branches
- Each branch has its own `GlobalKey<NavigatorState>` for independent navigation stacks
- `NavigationBar` (Material 3) replaces deprecated `BottomNavigationBar`
- Home screen uses `ConsumerWidget` with `categoriesProvider` and `recipesByCategoryProvider`
- `RefreshIndicator` with provider invalidation triggers skeleton shimmer reload
- Reusable components created: `RecipeCard`, `SkeletonCard`, `CategoryCarousel`
- Shimmer package added for loading animations (900ms cycle)
- Press feedback via `AnimatedScale` (0.96x, 100ms, easeOut)
- Empty categories hidden via `SizedBox.shrink()`
- Placeholder screens for Search, Ingredient, Favorites (Phases 6-8)
- `flutter analyze lib/` passes with 0 issues

---

## Execution Order

| Step | Sub-phase | Depends on | Deliverable |
|------|-----------|------------|-------------|
| 1 | 4A | Phase 3 (done) | Shimmer package + widgets directory |
| 2 | 4B | 4A | RecipeCard component |
| 3 | 4C | 4A | SkeletonCard component |
| 4 | 4D | 4B, 4C | CategoryCarousel component |
| 5 | 4E | — | NavigationShell widget |
| 6 | 4F | 4D, 4E | Updated router with StatefulShellRoute |
| 7 | 4G | 4D, 4F | HomeScreen implementation |
| 8 | 4H | 4G | Full flow verification |
| 9 | 4I | 4H | README.md updated |

**Parallelization notes:**
- 4B, 4C can be done in parallel (both depend only on 4A)
- 4E can be done in parallel with 4B, 4C, 4D
- 4D needs 4B, 4C (uses both components)
- 4F needs 4D, 4E (integrates carousel and shell)
- 4G, 4H, 4I are sequential

---

## Files Created/Modified Summary

### New files (7):
```
lib/shared/widgets/widgets.dart           — Barrel export
lib/shared/widgets/recipe_card.dart       — Reusable recipe card
lib/shared/widgets/skeleton_card.dart     — Shimmer loading placeholder
lib/shared/widgets/category_carousel.dart — Horizontal carousel per category
lib/features/navigation/presentation/navigation_shell.dart — Bottom nav shell
lib/features/home/presentation/home_screen.dart — Home screen with carousels
```

### Modified files (3):
```
mbp/pubspec.yaml           — Add shimmer package
lib/core/config/router.dart — StatefulShellRoute + branches
README.md                   — Phase 4 changelog
```

### New dependencies:
```yaml
shimmer: ^3.0.0
```

---

## Quick Reference: Theme Tokens for Phase 4

### Colors
- `AppColors.background` (#FDF5E6) — screen backgrounds
- `AppColors.primary` (#E07A5F) — selected tab, buttons
- `AppColors.surface` (#FFFFFF) — cards, nav bar
- `AppColors.onSurface` (#333333) — primary text
- `AppColors.onSurfaceVariant` (#666666) — secondary text
- `AppColors.disabled` (#CCCCCC) — skeleton base color

### Typography
- `AppTypography.h1` (34pt bold) — "MBP" app title
- `AppTypography.h2` (24pt bold) — category headers
- `AppTypography.bodySemibold` (16pt w600) — recipe card titles
- `AppTypography.caption` (13pt) — cook time, metadata
- `AppTypography.tabLabel` (11pt w500) — bottom nav labels

### Spacing
- `AppSpacing.screenEdge` (16dp) — horizontal margins
- `AppSpacing.sectionGap` (24dp) — between categories
- `AppSpacing.cardGap` (8dp) — between cards
- `AppSpacing.cardPadding` (12dp) — inside cards

### Dimensions
- `AppDimensions.recipeCardWidth` (160dp)
- `AppDimensions.recipeCardHeight` (200dp)
- `AppDimensions.bottomNavHeight` (56dp)
- `AppDimensions.radiusCard` (8dp)
- `AppDimensions.elevationCard` (2dp)

### Animations
- `AppAnimations.microPress` (100ms) — card press
- `AppAnimations.scalePress` (0.96) — press scale factor
- `AppAnimations.shimmerCycle` (900ms) — skeleton animation
- `AppAnimations.pageTransition` (300ms) — screen transitions
- `AppAnimations.curveIntro` (easeOut) — animation curve
