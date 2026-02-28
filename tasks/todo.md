# Phase 2: Data Layer & Design System — Implementation Plan

## Overview
Build the foundation layer between Supabase and the Flutter UI: strongly-typed Dart models, repository classes for database queries, a complete design system/theme with every token from `designs_new.md`, and Riverpod state management wiring.

---

## Phase 0: Documentation Discovery — Consolidated Findings

### Allowed APIs (verified from project files)

**Supabase Dart Client** (`supabase_flutter: ^2.12.0`):
- `supabase.from('table').select('columns')` → `List<Map<String, dynamic>>`
- `.eq('column', value)`, `.neq()`, `.filter('col', 'is', 'null')`
- `.textSearch('column', 'query')` → full-text search (uses `to_tsvector`)
- `.ilike('column', '%query%')` → case-insensitive LIKE (uses trigram GIN index)
- `.order('column', ascending: true/false)`
- `.limit(n)`, `.single()` → returns single Map (throws if not exactly 1)
- `.rpc('function_name', params: {...})` → call Postgres functions
- Join syntax: `.select('col1, child_table(child_col1, child_col2)')`
- `.upsert(rows, onConflict: 'column')`, `.update(map).eq().select()`
- `.inFilter('column', [...])` → WHERE column IN (values)

**Riverpod** (`flutter_riverpod: ^2.6.1`, NO code generation):
- `ProviderScope(child: ...)` → must wrap entire app
- `Provider<T>((ref) => ...)` → for repositories (sync)
- `FutureProvider<T>((ref) async => ...)` → for read-only async data
- `FutureProvider.family<T, Arg>((ref, arg) async => ...)` → parameterized
- `AsyncNotifierProvider<N, T>(N.new)` → for async data with mutations
- `ConsumerWidget` → stateless widget with `ref`
- `ConsumerStatefulWidget` + `ConsumerState` → when local state + ref needed
- `ref.watch()` in build, `ref.read()` in callbacks

### Known Gaps / Decisions Needed
1. **Trigram search**: `.textSearch()` uses `to_tsvector` (exact word match), NOT `%` trigram operator (typo-tolerant). For true typo tolerance, need either:
   - **Option A**: Create Postgres RPC functions using `similarity()` / `%` operator
   - **Option B**: Use `.ilike()` for substring match (uses trigram GIN index, but not fuzzy)
   - **Decision**: Create 2 RPC functions in Supabase for search (recipe title + ingredient autocomplete) + 1 for ingredient matching. This keeps query logic server-side and uses the indexes properly.

2. **`DECIMAL` type mapping**: `recipe_ingredients.amount` is `DECIMAL` in Postgres → arrives as `num` in Dart. Use `double?` in the model (sufficient precision for recipe amounts like "1.5", "250").

3. **Design doc discrepancies** (found during extraction):
   - Card press scale: `0.96x` (line 9) vs `0.95x` (line 130) → use `0.96x` (matches CLAUDE.md)
   - Caption size: `13pt` vs `14pt` → use `13pt` (more conservative)
   - Card image ratio: `4:3` (global) vs `3:2` (home) → use `3:2` for recipe cards (home spec is more specific)
   - Difficulty pill color `#E07470` (line 42) differs from primary `#E07A5F` → keep both as separate tokens

### Anti-Patterns to Prevent
- Do NOT use `dynamic` or `Object?` in model fields — explicit Dart types only
- Do NOT hardcode colors/sizes in widgets — always reference theme tokens
- Do NOT create dark mode theme — single theme only
- Do NOT add Russian/Cyrillic fields to UI-facing models — Uzbek Latin only for MVP
- Do NOT use `@riverpod` annotations — project uses hand-written providers (no code gen)
- Do NOT use `.textSearch()` for typo-tolerant search — it's full-text, not trigram
- Do NOT calculate ingredient match % client-side — use Supabase RPC

---

## Sub-phase 2A: Data Models (5 Dart Classes)

### What to implement

Create model classes in `lib/shared/models/` matching the database schema exactly. Each model includes only MVP-relevant fields (Uzbek Latin), plus `fromJson()` factory and `toJson()` method.

### Files to create

#### 1. `lib/shared/models/category.dart`

| Dart field | Type | DB column | DB type | Nullable |
|-----------|------|-----------|---------|----------|
| `id` | `String` | `id` | `UUID` | NOT NULL |
| `slug` | `String` | `slug` | `TEXT` | NOT NULL, UNIQUE |
| `nameUz` | `String` | `name_uz` | `TEXT` | NOT NULL |
| `sortOrder` | `int` | `sort_order` | `INT` | DEFAULT 0 |

```dart
class Category {
  final String id;
  final String slug;
  final String nameUz;
  final int sortOrder;

  const Category({
    required this.id,
    required this.slug,
    required this.nameUz,
    required this.sortOrder,
  });

  factory Category.fromJson(Map<String, dynamic> json) => Category(
    id: json['id'] as String,
    slug: json['slug'] as String,
    nameUz: json['name_uz'] as String,
    sortOrder: json['sort_order'] as int? ?? 0,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'slug': slug,
    'name_uz': nameUz,
    'sort_order': sortOrder,
  };
}
```

#### 2. `lib/shared/models/recipe.dart`

| Dart field | Type | DB column | DB type | Nullable | Notes |
|-----------|------|-----------|---------|----------|-------|
| `id` | `String` | `id` | `UUID` | NOT NULL | |
| `titleUz` | `String` | `title_uz` | `TEXT` | NOT NULL | |
| `slug` | `String` | `slug` | `TEXT` | NOT NULL, UNIQUE | |
| `categoryId` | `String?` | `category_id` | `UUID` | nullable | FK → categories |
| `cuisine` | `String` | `cuisine` | `TEXT` | DEFAULT 'Uzbek' | |
| `halalStatus` | `String` | `halal_status` | `TEXT` | DEFAULT 'halal' | CHECK: halal/haram/mushbooh/unknown |
| `imageUrl` | `String?` | `image_url` | `TEXT` | nullable | ~23 recipes have null |
| `prepTimeMin` | `int?` | `prep_time_min` | `INT` | nullable | mostly null in data |
| `cookTimeMin` | `int?` | `cook_time_min` | `INT` | nullable | mostly null in data |
| `totalTimeMin` | `int?` | `total_time_min` | `INT` | nullable | |
| `servings` | `int?` | `servings` | `INT` | nullable | |
| `difficulty` | `String` | `difficulty` | `TEXT` | DEFAULT 'oson' | CHECK: oson/o_rta/qiyin |
| `descriptionUz` | `String?` | `description_uz` | `TEXT` | nullable | all null in current data |
| `isPublished` | `bool` | `is_published` | `BOOLEAN` | DEFAULT true | |

Additional fields for join results (not in recipes table directly):
| Dart field | Type | Notes |
|-----------|------|-------|
| `ingredients` | `List<RecipeIngredient>?` | from join query, null when not loaded |
| `instructions` | `List<RecipeInstruction>?` | from join query, null when not loaded |

#### 3. `lib/shared/models/ingredient.dart`

| Dart field | Type | DB column | DB type | Nullable |
|-----------|------|-----------|---------|----------|
| `id` | `String` | `id` | `UUID` | NOT NULL |
| `nameUz` | `String` | `name_uz` | `TEXT` | NOT NULL, UNIQUE |
| `groupName` | `String?` | `group_name` | `TEXT` | nullable |

#### 4. `lib/shared/models/recipe_ingredient.dart`

| Dart field | Type | DB column | DB type | Nullable |
|-----------|------|-----------|---------|----------|
| `id` | `String` | `id` | `UUID` | NOT NULL |
| `recipeId` | `String` | `recipe_id` | `UUID` | NOT NULL, FK |
| `ingredientId` | `String` | `ingredient_id` | `UUID` | NOT NULL, FK |
| `groupKey` | `String?` | `group_key` | `TEXT` | nullable |
| `amount` | `double?` | `amount` | `DECIMAL` | nullable |
| `unit` | `String?` | `unit` | `TEXT` | nullable, CHECK |
| `displayNameUz` | `String?` | `display_name_uz` | `TEXT` | nullable |
| `noteUz` | `String?` | `note_uz` | `TEXT` | nullable |
| `sortOrder` | `int` | `sort_order` | `INT` | DEFAULT 0 |
| `isOptional` | `bool` | `is_optional` | `BOOLEAN` | DEFAULT false |

Note: `amount` is `DECIMAL` in Postgres. In Supabase Dart client, it arrives as `num`. Cast with `(json['amount'] as num?)?.toDouble()`.

#### 5. `lib/shared/models/recipe_instruction.dart`

| Dart field | Type | DB column | DB type | Nullable |
|-----------|------|-----------|---------|----------|
| `id` | `String` | `id` | `UUID` | NOT NULL |
| `recipeId` | `String` | `recipe_id` | `UUID` | NOT NULL, FK |
| `stepNumber` | `int` | `step_number` | `INT` | NOT NULL |
| `textUz` | `String` | `text_uz` | `TEXT` | NOT NULL |
| `imageUrl` | `String?` | `image_url` | `TEXT` | nullable |
| `timerSeconds` | `int?` | `timer_seconds` | `INT` | nullable |

#### 6. `lib/shared/models/matched_recipe.dart` — For ingredient match results

| Dart field | Type | Source |
|-----------|------|--------|
| `id` | `String` | RPC result |
| `titleUz` | `String` | RPC result |
| `slug` | `String` | RPC result |
| `categoryId` | `String?` | RPC result |
| `imageUrl` | `String?` | RPC result |
| `totalTimeMin` | `int?` | RPC result |
| `difficulty` | `String` | RPC result |
| `totalIngredients` | `int` | RPC result |
| `matchedCount` | `int` | RPC result |
| `matchPercent` | `int` | RPC result (NUMERIC → round to int) |

#### 7. `lib/shared/models/models.dart` (barrel export)

```dart
export 'category.dart';
export 'recipe.dart';
export 'ingredient.dart';
export 'recipe_ingredient.dart';
export 'recipe_instruction.dart';
export 'matched_recipe.dart';
```

### Verification
- [ ] All 6 model files + barrel export compile without errors
- [ ] No `dynamic` type used in model fields (grep for `dynamic`)
- [ ] Every `fromJson` handles null DB columns with `as Type?` safely
- [ ] `amount` field uses `(json['amount'] as num?)?.toDouble()` for DECIMAL mapping
- [ ] JSON key names use snake_case matching DB columns exactly
- [ ] Recipe `fromJson` handles nested `recipe_ingredients` and `recipe_instructions` lists from join queries

---

## Sub-phase 2B: Supabase RPC Functions for Search

### What to implement

Create 3 Postgres functions in Supabase SQL Editor that use the trigram indexes properly. These will be called via `supabase.rpc()` from the repository layer.

### SQL to execute in Supabase SQL Editor

#### 1. Recipe trigram search function

Reference: `supabase_migration_v2.sql` lines 255-261 (trigram search example)

```sql
CREATE OR REPLACE FUNCTION search_recipes(search_query TEXT, result_limit INT DEFAULT 20)
RETURNS TABLE (
  id UUID,
  title_uz TEXT,
  slug TEXT,
  category_id UUID,
  cuisine TEXT,
  halal_status TEXT,
  image_url TEXT,
  prep_time_min INT,
  cook_time_min INT,
  total_time_min INT,
  servings INT,
  difficulty TEXT,
  description_uz TEXT,
  is_published BOOLEAN,
  similarity_score REAL
)
LANGUAGE sql STABLE
AS $$
  SELECT
    r.id, r.title_uz, r.slug, r.category_id, r.cuisine,
    r.halal_status, r.image_url, r.prep_time_min, r.cook_time_min,
    r.total_time_min, r.servings, r.difficulty, r.description_uz,
    r.is_published,
    similarity(r.title_uz, search_query) AS similarity_score
  FROM recipes r
  WHERE r.title_uz % search_query AND r.is_published = true
  ORDER BY similarity_score DESC
  LIMIT result_limit;
$$;
```

#### 2. Ingredient autocomplete function

Reference: `supabase_migration_v2.sql` lines 249-253 (ingredient autocomplete example)

```sql
CREATE OR REPLACE FUNCTION search_ingredients(search_query TEXT, result_limit INT DEFAULT 10)
RETURNS TABLE (
  id UUID,
  name_uz TEXT,
  group_name TEXT,
  similarity_score REAL
)
LANGUAGE sql STABLE
AS $$
  SELECT
    i.id, i.name_uz, i.group_name,
    similarity(i.name_uz, search_query) AS similarity_score
  FROM ingredients i
  WHERE i.name_uz % search_query
  ORDER BY similarity_score DESC
  LIMIT result_limit;
$$;
```

#### 3. Ingredient match function

Reference: `supabase_migration_v2.sql` lines 218-241 (match query example)

```sql
CREATE OR REPLACE FUNCTION match_recipes_by_ingredients(ingredient_ids UUID[])
RETURNS TABLE (
  id UUID,
  title_uz TEXT,
  slug TEXT,
  category_id UUID,
  image_url TEXT,
  total_time_min INT,
  difficulty TEXT,
  total_ingredients BIGINT,
  matched_count BIGINT,
  match_percent NUMERIC
)
LANGUAGE sql STABLE
AS $$
  SELECT
    r.id, r.title_uz, r.slug, r.category_id,
    r.image_url, r.total_time_min, r.difficulty,
    COUNT(DISTINCT ri.ingredient_id) AS total_ingredients,
    COUNT(DISTINCT ri.ingredient_id) FILTER (
      WHERE ri.ingredient_id = ANY(ingredient_ids)
    ) AS matched_count,
    ROUND(
      100.0 * COUNT(DISTINCT ri.ingredient_id) FILTER (
        WHERE ri.ingredient_id = ANY(ingredient_ids)
      ) / COUNT(DISTINCT ri.ingredient_id)
    ) AS match_percent
  FROM recipes r
  JOIN recipe_ingredients ri ON ri.recipe_id = r.id
  WHERE r.is_published = true
  GROUP BY r.id
  HAVING COUNT(DISTINCT ri.ingredient_id) FILTER (
    WHERE ri.ingredient_id = ANY(ingredient_ids)
  ) > 0
  ORDER BY match_percent DESC, matched_count DESC;
$$;
```

### Verification
- [ ] Run each `CREATE FUNCTION` in Supabase SQL Editor without errors
- [ ] Test recipe search: `SELECT * FROM search_recipes('palov');` returns results
- [ ] Test ingredient search: `SELECT * FROM search_ingredients('pioz');` returns results (trigram handles typo "pioz" → "piyoz")
- [ ] Test match: `SELECT * FROM match_recipes_by_ingredients(ARRAY['<any-ingredient-uuid>']::UUID[]);` returns recipes
- [ ] Verify from Dart: `supabase.rpc('search_recipes', params: {'search_query': 'palov'})` returns data

### Anti-pattern guards
- Do NOT use `SECURITY DEFINER` — these functions run with caller's permissions (RLS applies)
- Do NOT forget `STABLE` marker — these are read-only functions, Postgres can optimize them
- Do NOT use `ILIKE` as fallback — the `%` operator with `similarity()` is what the trigram indexes are built for

---

## Sub-phase 2C: Repository Layer

### What to implement

Create repository classes in `lib/shared/repositories/` that encapsulate all Supabase queries. Each repository takes the `SupabaseClient` as a constructor parameter (injected via Riverpod).

### Files to create

#### 1. `lib/shared/repositories/category_repository.dart`

```dart
class CategoryRepository {
  CategoryRepository(this._client);
  final SupabaseClient _client;

  /// Fetches all categories sorted by sort_order.
  Future<List<Category>> getAll() async {
    final data = await _client
        .from('categories')
        .select()
        .order('sort_order', ascending: true);
    return data.map((json) => Category.fromJson(json)).toList();
  }
}
```

#### 2. `lib/shared/repositories/recipe_repository.dart`

Methods:
| Method | Supabase query pattern | Returns |
|--------|----------------------|---------|
| `getByCategory(String categoryId, {int limit = 10})` | `.from('recipes').select().eq('category_id', categoryId).eq('is_published', true).order('created_at', ascending: false).limit(limit)` | `List<Recipe>` |
| `search(String query, {int limit = 20})` | `.rpc('search_recipes', params: {'search_query': query, 'result_limit': limit})` | `List<Recipe>` |
| `getById(String id)` | `.from('recipes').select('*, recipe_ingredients(*), recipe_instructions(*)').eq('id', id).single()` | `Recipe` with nested ingredients + instructions |
| `getByIngredients(List<String> ingredientIds)` | `.rpc('match_recipes_by_ingredients', params: {'ingredient_ids': ingredientIds})` | `List<MatchedRecipe>` |
| `getByIds(List<String> ids)` | `.from('recipes').select().inFilter('id', ids)` | `List<Recipe>` (for favorites) |

**Important for `getById`**: The join query returns nested data. `Recipe.fromJson` must handle nested `recipe_ingredients` and `recipe_instructions` lists.

#### 3. `lib/shared/repositories/ingredient_repository.dart`

Methods:
| Method | Supabase query pattern | Returns |
|--------|----------------------|---------|
| `search(String query, {int limit = 10})` | `.rpc('search_ingredients', params: {'search_query': query, 'result_limit': limit})` | `List<Ingredient>` |
| `getAll()` | `.from('ingredients').select().order('name_uz')` | `List<Ingredient>` |

#### 4. `lib/shared/repositories/repositories.dart` (barrel export)

```dart
export 'category_repository.dart';
export 'recipe_repository.dart';
export 'ingredient_repository.dart';
```

### Verification
- [ ] `CategoryRepository.getAll()` returns 8 categories sorted by sort_order
- [ ] `RecipeRepository.getByCategory(categoryId)` returns recipes for a given category
- [ ] `RecipeRepository.search('palov')` returns results via RPC (typo-tolerant)
- [ ] `RecipeRepository.getById(id)` returns recipe with populated ingredients + instructions lists
- [ ] `RecipeRepository.getByIngredients([id1, id2])` returns matched recipes with match %
- [ ] `RecipeRepository.getByIds([id1, id2])` returns multiple recipes by ID list
- [ ] `IngredientRepository.search('pioz')` handles typos and returns results
- [ ] All methods return typed model instances, never `Map<String, dynamic>`

### Anti-pattern guards
- Do NOT put Supabase query logic in widgets — always go through repositories
- Do NOT use `.textSearch()` for search methods — use `.rpc()` with the trigram functions
- Do NOT return `List<Map<String, dynamic>>` — always map to typed models
- Do NOT forget `is_published = true` filter in recipe list queries

---

## Sub-phase 2D: Design System & Theme

### What to implement

Create a comprehensive Flutter `ThemeData` and supporting token files. All visual values from `designs_new.md` — nothing invented.

### Files to create

#### 1. `lib/core/theme/app_colors.dart` — Color palette

Source: `designs_new.md` line 3

```dart
abstract final class AppColors {
  // Primary palette
  static const background = Color(0xFFFDF5E6);       // cream/off-white
  static const primary = Color(0xFFE07A5F);           // terracotta/orange (CTA, emphasized tab)
  static const secondary = Color(0xFFF2CC8F);         // saffron yellow
  static const accent = Color(0xFF42A67F);            // soft green/teal (match highlights, chips)
  static const highlight = Color(0xFF40E0D0);         // turquoise

  // Text colors
  static const onSurface = Color(0xFF333333);         // primary text (dark gray)
  static const onSurfaceVariant = Color(0xFF666666);  // secondary text (mid-gray)

  // Semantic colors
  static const error = Color(0xFFE63946);             // danger/alerts (also heart filled)
  static const errorAlt = Color(0xFFFF9500);          // alternate error/warning orange
  static const success = Color(0xFF4CAF50);           // ingredient available, match highlights

  // Component-specific
  static const disabled = Color(0xFFCCCCCC);          // disabled button background
  static const difficultyPill = Color(0xFFE07470);    // difficulty badge text on pale bg
  static const ingredientChipBg = Color(0xFFE7F4E4);  // ingredient chip background

  // Surface (for cards, modals)
  static const surface = Color(0xFFFFFFFF);           // white card/panel backgrounds
}
```

#### 2. `lib/core/theme/app_typography.dart` — Type scale

Source: `designs_new.md` line 4

Uses system fonts (SF Pro Text iOS / Roboto Android) — no custom font files.

| Token name | Size | Weight | Purpose |
|-----------|------|--------|---------|
| `h1` | 34 | bold | Page titles |
| `h2` | 24 | bold | Section headers (categories on home) |
| `h3` | 20 | w600 | Subsection headers |
| `sectionHeader` | 18 | w600 | Recipe detail sections ("Masalliqlar") |
| `body` | 17 | normal | Primary text, kitchen-readable |
| `bodyMedium` | 17 | w500 | Button labels |
| `bodySemibold` | 16 | w600 | Card recipe name |
| `bodySecondary` | 15 | normal | Secondary text |
| `caption` | 13 | normal | Captions |
| `tabLabel` | 11 | w500 | Bottom nav tab labels |

All styles: `height: 1.4` (line height ratio from designs_new.md), `color: AppColors.onSurface` or `onSurfaceVariant`.

#### 3. `lib/core/theme/app_spacing.dart` — 8-point grid

Source: `designs_new.md` line 5

```dart
abstract final class AppSpacing {
  static const unit = 8.0;
  static const xs = 4.0;     // chip-to-chip margin
  static const sm = 8.0;     // small gaps, card-to-card, inside cards
  static const md = 12.0;    // card internal padding
  static const lg = 16.0;    // screen edge, list items, sections
  static const xl = 24.0;    // major section gaps
  static const xxl = 32.0;   // large padding

  // Named aliases
  static const screenEdge = 16.0;
  static const cardGap = 8.0;
  static const sectionGap = 24.0;
  static const listItemGap = 16.0;
  static const cardPadding = 12.0;
  static const chipMargin = 4.0;
  static const chipPaddingH = 16.0;
  static const chipPaddingV = 8.0;
}
```

#### 4. `lib/core/theme/app_dimensions.dart` — Component sizes

Source: `designs_new.md` lines 6-15

Includes: border radii (card 8dp, chip 16dp, pill 24dp, badge 8dp), elevation (card 2dp, button 1dp, float 8dp), touch targets (min 44dp, button 48dp, favorite 56dp), component heights (nav 56dp, appbar 56dp, search 56dp, button 48dp, input 48dp, suggestion 40dp), icon sizes (16/24/56dp), card dimensions (160x200dp), aspect ratios (3:2 card, 16:9 hero, 40% screen height).

#### 5. `lib/core/theme/app_animations.dart` — Motion timing

Source: `designs_new.md` lines 127-139

Includes all Duration constants:
- Micro: 100ms (card/button press, chip), 150ms (ingredient check, step complete, search fade, button enable)
- Screen: 300ms (page transition, onboarding swipe), 250ms (content fade-in)
- Special: 200ms (heart toggle, card fade-in), 150ms (category title fade), 900ms (shimmer cycle), 1500ms (splash), 4s (snackbar undo)
- Curves: `Curves.easeOut` (intro), `Curves.easeIn` (exit)
- Scales: 0.96 (card/button press), 1.2 (heart expand), 0.8 (splash logo start)

#### 6. `lib/core/theme/app_theme.dart` — ThemeData assembly

Combines all tokens into `ThemeData` with:
- `scaffoldBackgroundColor: AppColors.background`
- `colorScheme` from our hex values
- `textTheme` mapped to Material text roles
- `cardTheme` with 8dp radius, 2dp elevation
- `elevatedButtonTheme` with 48dp height, pill radius, terracotta bg
- `appBarTheme` cream bg, no elevation, 56dp height
- `bottomNavigationBarTheme` with primary selected color

#### 7. `lib/core/theme/theme.dart` (barrel export)

### Verification
- [ ] `AppTheme.light` compiles and can be passed to `MaterialApp(theme:)`
- [ ] App background is cream `#FDF5E6`
- [ ] Primary color renders as terracotta `#E07A5F` on buttons
- [ ] Text uses system fonts — no custom font files
- [ ] All hex values match `designs_new.md`
- [ ] `grep -r "Color(0x" lib/ --include="*.dart"` only returns hits in `app_colors.dart`
- [ ] No hardcoded colors or sizes in any widget files

### Anti-pattern guards
- Do NOT add dark mode theme — single theme for MVP
- Do NOT use Material 3 auto-generated color scheme — we have explicit hex values
- Do NOT create custom fonts — system fonts only
- Do NOT put animation durations in individual widgets — always reference `AppAnimations`

---

## Sub-phase 2E: Riverpod State Management Setup

### What to implement

Wire up Riverpod `ProviderScope`, create providers for all repositories, and set up `FutureProvider`s for the main data fetching operations.

### Files to create/modify

#### 1. Update `lib/main.dart`

- Wrap app with `ProviderScope`
- Apply `AppTheme.light` to `MaterialApp`
- Convert `_ConnectionTestScreen` to `ConsumerWidget`

```dart
runApp(const ProviderScope(child: MbpApp()));
// ...
MaterialApp(theme: AppTheme.light, ...)
```

#### 2. Create `lib/core/providers/repository_providers.dart`

Three `Provider<T>` declarations for CategoryRepository, RecipeRepository, IngredientRepository. Each constructed with the global `supabase` client accessor.

```dart
final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(supabase);
});
// ... same pattern for recipe and ingredient
```

#### 3. Create `lib/core/providers/data_providers.dart`

```dart
/// All categories, sorted by sort_order.
final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  return ref.watch(categoryRepositoryProvider).getAll();
});

/// Recipes for a specific category. Parameterized by category ID.
final recipesByCategoryProvider = FutureProvider.family<List<Recipe>, String>((ref, categoryId) async {
  return ref.watch(recipeRepositoryProvider).getByCategory(categoryId);
});

/// Single recipe with full detail (ingredients + instructions).
final recipeDetailProvider = FutureProvider.family<Recipe, String>((ref, recipeId) async {
  return ref.watch(recipeRepositoryProvider).getById(recipeId);
});
```

Note: Search and ingredient-match providers added in Phases 6-7 (need user input state).

#### 4. Create `lib/core/providers/providers.dart` (barrel export)

#### 5. Convert `_ConnectionTestScreen` to `ConsumerWidget`

Uses `ref.watch(categoriesProvider)` with `AsyncValue.when()` to display loading/error/data states. Verifies entire stack works.

### Verification
- [ ] App launches without errors (`ProviderScope` wired)
- [ ] Test screen shows "Connected! 8 categories loaded." via Riverpod
- [ ] Theme colors visible: cream background, dark text
- [ ] `categoriesProvider` fetches and caches categories
- [ ] `recipesByCategoryProvider` works with a test category ID
- [ ] `recipeDetailProvider` returns recipe with ingredients + instructions
- [ ] No `ref.watch()` calls outside `build()` (grep check)

### Anti-pattern guards
- Do NOT use `@riverpod` annotations — hand-written providers only
- Do NOT create AsyncNotifier yet — FutureProvider for read-only data; AsyncNotifier added for Favorites in Phase 8
- Do NOT create search/ingredient-match providers yet — Phases 6-7
- Do NOT use `ref.read()` inside `build()` — always `ref.watch()`

---

## Sub-phase 2F: Verification — Full Stack Test

### Full checklist

#### Models
- [ ] All 6 model files + barrel export compile
- [ ] `grep -r "dynamic" lib/shared/models/ --include="*.dart"` — only in `fromJson` parameter
- [ ] `amount` uses `(json['amount'] as num?)?.toDouble()`
- [ ] Recipe `fromJson` handles nested join data

#### Repositories
- [ ] `CategoryRepository.getAll()` → 8 categories
- [ ] `RecipeRepository.getByCategory(id)` → recipes for category
- [ ] `RecipeRepository.search('palov')` → results via RPC
- [ ] `RecipeRepository.getById(id)` → recipe with ingredients + instructions
- [ ] `RecipeRepository.getByIngredients([id])` → matched recipes with %
- [ ] `IngredientRepository.search('pioz')` → handles typo

#### Theme
- [ ] Background cream `#FDF5E6`
- [ ] Text dark gray `#333333`
- [ ] Button terracotta `#E07A5F` with white text
- [ ] Card elevation 2dp

#### Riverpod
- [ ] `ProviderScope` wraps app
- [ ] Repository providers resolve
- [ ] FutureProviders load data
- [ ] `AsyncValue.when()` handles all states

#### RPC Functions
- [ ] `search_recipes` exists in Supabase
- [ ] `search_ingredients` exists in Supabase
- [ ] `match_recipes_by_ingredients` exists in Supabase
- [ ] All 3 callable from Dart via `.rpc()`

#### Anti-pattern final check
- [ ] No `dynamic` in model fields
- [ ] No hardcoded colors in widgets
- [ ] No `.textSearch()` in repositories
- [ ] No `ref.read()` inside `build()`
- [ ] No `@riverpod` annotations
- [ ] No Cyrillic/Russian fields in UI model properties

---

## Execution Order Summary

| Step | Sub-phase | Depends on | Deliverable |
|------|-----------|-----------|-------------|
| 1 | 2A | Phase 1 (done) | 6 model classes + barrel export |
| 2 | 2B | Supabase project (done) | 3 RPC functions in database |
| 3 | 2C | 2A + 2B | 3 repository classes |
| 4 | 2D | None (parallel with 2A-2C) | Theme files (colors, typography, spacing, dimensions, animations) |
| 5 | 2E | 2A + 2C + 2D | Riverpod setup, providers, updated main.dart |
| 6 | 2F | All above | Full stack verification |

**Parallelizable**: 2A (models) + 2D (theme) can be built simultaneously. 2B (RPC functions) is independent of Flutter code.

---

## Files Created/Modified Summary

### New files (21):
```
lib/shared/models/category.dart
lib/shared/models/recipe.dart
lib/shared/models/ingredient.dart
lib/shared/models/recipe_ingredient.dart
lib/shared/models/recipe_instruction.dart
lib/shared/models/matched_recipe.dart
lib/shared/models/models.dart
lib/shared/repositories/category_repository.dart
lib/shared/repositories/recipe_repository.dart
lib/shared/repositories/ingredient_repository.dart
lib/shared/repositories/repositories.dart
lib/core/theme/app_colors.dart
lib/core/theme/app_typography.dart
lib/core/theme/app_spacing.dart
lib/core/theme/app_dimensions.dart
lib/core/theme/app_animations.dart
lib/core/theme/app_theme.dart
lib/core/theme/theme.dart
lib/core/providers/repository_providers.dart
lib/core/providers/data_providers.dart
lib/core/providers/providers.dart
```

### Modified files (1):
```
lib/main.dart  — add ProviderScope, theme, ConsumerWidget test screen
```

### SQL to execute in Supabase SQL Editor (not files):
```
3 CREATE FUNCTION statements (search_recipes, search_ingredients, match_recipes_by_ingredients)
```
