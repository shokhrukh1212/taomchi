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
