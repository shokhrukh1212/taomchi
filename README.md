# MBP — Uzbek Recipe App

A mobile recipe app built for Uzbekistan. Browse traditional Uzbek recipes, search by name, or answer "Nima pishirsam?" (What should I cook?) by selecting ingredients you have on hand — the app finds recipes that match.

## What the App Does

- **Browse recipes** by category (main dishes, soups, salads, pastries, desserts, drinks, breakfast, other)
- **Search recipes** by name with typo-tolerant search
- **"Nima pishirsam?"** — select ingredients you have, get recipes ranked by how many ingredients match
- **Save favorites** locally for quick access
- All content in **Uzbek Latin**, designed for kitchen use with large text and generous touch targets

## What the MVP Includes

- 8 recipe categories
- 50 seed recipes with full ingredients and step-by-step instructions
- Ingredient-based recipe discovery with match percentage
- Local favorites (no account needed)
- Halal-filtered content
- 8 screens: Splash, Onboarding, Home, Search, Ingredient Selection, Ingredient Results, Recipe Detail, Favorites

## Tech Stack

- **Mobile:** Flutter (iOS + Android)
- **Backend:** Supabase (Postgres database, no auth)
- **State Management:** Riverpod (hand-written providers, no code generation)
- **Navigation:** GoRouter
- **Local Storage:** SharedPreferences

---

## Phase Changelog

### Phase 1 — Project Setup & Supabase Backend

**For non-developers:**
The foundation was built. The app was created, the database was set up with 50 Uzbek recipes across 8 categories, and the app successfully connects to the database. At this stage the app shows a test screen confirming everything is wired up — no visible features yet.

**For developers:**
- Flutter project created with feature-first architecture (`lib/core/`, `lib/features/`, `lib/shared/`)
- Supabase project initialized with full schema: `categories`, `recipes`, `ingredients`, `recipe_ingredients`, `recipe_instructions`
- Database includes: RLS with public read, GIN indexes for full-text + trigram search, `pg_trgm` extension enabled
- 50 seed recipes imported from JSON, 8 categories seeded via migration
- Dependencies added: `supabase_flutter`, `flutter_riverpod`, `go_router`, `shared_preferences`, `cached_network_image`, `flutter_dotenv`
- Supabase client configured with `.env` for URL + anon key
- Temporary connection test screen verifies Supabase connectivity

---

### Phase 2 — Data Layer & Design System

**For non-developers:**
The app now has its visual identity — warm cream background, terracotta orange buttons, and a consistent typography system designed for kitchen readability. Behind the scenes, all the data plumbing is in place: the app knows how to fetch recipes, search with typo tolerance, and find recipes by ingredients. No new screens yet, but the building blocks for every future screen are ready.

**For developers:**
- 6 strongly-typed Dart model classes: `Category`, `Recipe`, `Ingredient`, `RecipeIngredient`, `RecipeInstruction`, `MatchedRecipe` — no `dynamic` field types
- 3 repository classes encapsulating all Supabase queries: `CategoryRepository`, `RecipeRepository` (5 methods including RPC-based search and ingredient matching), `IngredientRepository`
- 3 Postgres RPC functions created in Supabase: `search_recipes` (trigram), `search_ingredients` (trigram autocomplete), `match_recipes_by_ingredients` (match % ranking)
- Complete design system with token files: `AppColors` (14 color tokens from spec), `AppTypography` (10-level type scale, 1.4x line height), `AppSpacing` (8-point grid), `AppDimensions` (radii, elevation, touch targets, component sizes), `AppAnimations` (all motion timing from design spec)
- `AppTheme` assembles all tokens into a single `ThemeData` — no hardcoded colors or sizes in widgets
- Riverpod wired: `ProviderScope` wraps app, repository providers (sync), data providers (`FutureProvider` + `.family` for categories, recipes by category, recipe detail)
- Test screen converted to `ConsumerWidget` using `AsyncValue.when()` — displays categories from Supabase via Riverpod with proper loading/error/data states
- `flutter analyze lib/` passes with 0 issues

---

### Phase 3 — Splash Screen & Onboarding

**For non-developers:**
The app now has its first real opening experience. When someone opens the app for the first time, they see a short animated MBP splash screen and then a 3-screen onboarding flow in Uzbek that explains the app's main features. After that first visit, the app remembers it and skips onboarding on the next launches, going straight to the home screen.

**For developers:**
- GoRouter configured through `MaterialApp.router` with routes for `/`, `/onboarding`, and `/home`
- Splash screen built as a `StatefulWidget` using `AnimationController`, `FadeTransition`, and `ScaleTransition`
- Splash flow reads `has_seen_onboarding` from `SharedPreferences` and uses `context.go()` so users cannot navigate back to splash
- Onboarding implemented as a 3-page `PageView` with `PageController`, Uzbek copy, skip action, next action, and final `Boshlash` CTA
- Onboarding completion writes `has_seen_onboarding = true` to `SharedPreferences` before routing to home
- Temporary home route keeps the Supabase category connection visible until the full navigation shell is built in Phase 4
- Widget tests now cover first launch, repeat launch, skip onboarding, and final onboarding completion
- `flutter analyze` passes with 0 issues
- `flutter test` passes with 4 tests

---

### Phase 4 — Navigation Shell & Home Screen

**For non-developers:**
The app now has its main navigation shell. A 4-tab bar at the bottom lets people move between Home, Search, "Nima pishirsam?", and Favorites, while keeping each tab's state intact. The Home tab now shows recipe categories as horizontal carousels with cards for each recipe, including image, title, cooking time, and difficulty.

**For developers:**
- GoRouter now uses `StatefulShellRoute.indexedStack` with 4 persistent branches and independent navigator keys
- Material 3 `NavigationBar` replaces the temporary single-screen home flow, with the ingredient tab visually emphasized
- New reusable shared widgets: `RecipeCard`, `SkeletonCard`, `CategoryCarousel`, plus `lib/shared/widgets/widgets.dart` barrel export
- Home screen implemented as a `ConsumerWidget` driven by `categoriesProvider` and `recipesByCategoryProvider`
- Loading states use shimmer skeletons, empty categories are hidden, and category sections render as horizontal carousels
- Pull-to-refresh invalidates category and recipe providers to trigger a full shell-safe reload
- Recipe cards push to a temporary recipe detail placeholder route via the root navigator, keeping detail off the tab bar
- Placeholder screens added for Search, Ingredient, and Favorites until Phases 6-8 are implemented
- `shimmer` added as a dependency for Phase 4 loading states
