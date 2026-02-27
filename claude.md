# MBP - Uzbek Recipe App: MVP Implementation Plan

## Project Overview

**App Name:** MBP (Mobile recipe app for Uzbekistan)
**Tech Stack:** Flutter (mobile) + Supabase (Postgres backend)
**Core Feature:** "Nima pishirsam?" — ingredient-based recipe discovery
**Language:** Uzbek Latin UI only (MVP)
**Database:** 50 seed recipes, 5 tables (categories, recipes, ingredients, recipe_ingredients, recipe_instructions)

### Screens (6 total)
1. Home — Browse recipes by category (horizontal carousels)
2. Search — Find recipes by name (live local results)
3. Ingredient Selection — "Nima pishirsam?" typeahead + chips
4. Ingredient Results — Recipes ranked by match %
5. Recipe Detail — Full recipe view (pushed screen, not a tab)
6. Favorites — Locally saved recipes

### Navigation
- Bottom nav: 4 tabs (Home, Search, Nima pishirsam?, Favorites)
- "Nima pishirsam?" tab visually emphasized (accent color/pill)
- Recipe Detail is a pushed screen (back returns to origin)

### Key Constraints
- No accounts, login, cloud sync, AI, meal planner, shopping list
- Halal-filtered content (subtle badge)
- Kitchen-friendly: large text, generous spacing, large touch targets (44pt/48dp)
- All text in Uzbek Latin

---

## Document References

| Document | Purpose | Key Sections |
|----------|---------|-------------|
| `mvp-planning-document-final.md` | Full MVP spec: user flows, screens, features, exclusions | Entire document |
| `mvp-features.md` | Feature list with scope boundaries | 7 MVP features defined |
| `designs.md` | UI/UX patterns, motion specs, accessibility, per-screen playbook | Lines 114-405 (screen-by-screen) |
| `supabase_migration_v2.sql` | Complete database schema with RLS, indexes, triggers | All tables + indexes |
| `mvp_50_database/` | 50 seed recipes in JSON format (recipes, ingredients, instructions) | JSON files for import |
| `mvp_50_database/README.md` | Data status notes, known quality issues | Import guidance |

---

## Phase 1: Project Setup & Supabase Backend

### What to implement
1. **Create Flutter project** with proper structure
   - Use `flutter create` with org name
   - Set up folder structure: `lib/core/`, `lib/features/`, `lib/shared/`
   - Feature-first architecture: each feature gets its own folder with `data/`, `domain/`, `presentation/` layers

2. **Set up Supabase project**
   - Create Supabase project via dashboard
   - Run the migration from `supabase_migration_v2.sql`
   - This creates: `categories`, `recipes`, `ingredients`, `recipe_ingredients`, `recipe_instructions`
   - Enables: `pg_trgm` extension, RLS with public read, GIN indexes for full-text + trigram search
   - Verify all 8 categories are seeded (asosiy_taomlar, sho_rvalar, salatlar, pishiriqlar, shirinliklar, ichimliklar, nonushta, boshqa)

3. **Import seed data**
   - Import the 50 recipes from `mvp_50_database/` JSON files into Supabase
   - Order: categories (already in migration) -> ingredients -> recipes -> recipe_ingredients -> recipe_instructions
   - Note: `category_slug` in recipes JSON must be mapped to `category_id` via the `categories` table
   - Note: recipes are `is_published: false` by default — need to set to `true` after review

4. **Add Flutter dependencies**
   - `supabase_flutter` — Supabase client
   - `flutter_riverpod` (or `riverpod`) — State management
   - `go_router` — Navigation/routing
   - `shared_preferences` or `hive` — Local storage for favorites
   - `cached_network_image` — Image caching
   - `flutter_svg` — SVG support if needed

5. **Configure Supabase client in Flutter**
   - Initialize Supabase with project URL + anon key
   - Create a `supabase_client.dart` configuration file
   - No auth setup needed (public read-only access)

### Documentation references
- Schema: `supabase_migration_v2.sql` (all tables, RLS policies, indexes)
- Seed data: `mvp_50_database/README.md` + JSON files
- Flutter Supabase docs: https://supabase.com/docs/reference/dart

### Verification checklist
- [ ] Flutter project compiles and runs on iOS/Android simulator
- [ ] Supabase tables created with correct schema (verify via Supabase dashboard)
- [ ] 50 recipes imported and queryable
- [ ] Supabase client connects from Flutter app (test a simple `select` query)
- [ ] RLS allows public read access (no auth token needed for reads)

### Anti-pattern guards
- Do NOT set up Supabase Auth — MVP has no user accounts
- Do NOT use `supabase_flutter` realtime features — not needed for MVP
- Do NOT create custom API endpoints — use direct table queries via Supabase client

---

## Phase 2: Data Layer & Design System

### What to implement

#### A. Data Models (Dart classes)
Create model classes matching the database schema:

1. **`Category`** — id, slug, nameUz, sortOrder
2. **`Recipe`** — id, titleUz, slug, categoryId, cuisine, halalStatus, imageUrl, prepTimeMin, cookTimeMin, totalTimeMin, servings, difficulty, descriptionUz, isPublished
3. **`Ingredient`** — id, nameUz, groupName
4. **`RecipeIngredient`** — id, recipeId, ingredientId, groupKey, amount, unit, displayNameUz, noteUz, sortOrder, isOptional
5. **`RecipeInstruction`** — id, recipeId, stepNumber, textUz, imageUrl, timerSeconds

Each model needs: `fromJson()` factory, `toJson()` method. Use strong typing (no `dynamic` or `Object?` abuse).

#### B. Repository Layer
Create repositories for Supabase queries:

1. **`CategoryRepository`** — `getAll()` (sorted by sort_order)
2. **`RecipeRepository`**:
   - `getByCategory(categoryId)` — filtered by is_published
   - `search(query)` — uses trigram similarity on title_uz
   - `getById(id)` — single recipe with joined ingredients + instructions
   - `getByIngredients(ingredientIds)` — ingredient matching query
3. **`IngredientRepository`**:
   - `search(query)` — autocomplete using trigram on name_uz
   - `getAll()` — full ingredient list (for selection screen)

#### C. Design System / Theme

Reference: `designs.md` lines 32-112 (Visual system section)

1. **Color tokens** (semantic roles, not hard-coded):
   - `primary`: Terracotta/honey accent (for CTA buttons, emphasized tab)
   - `secondary`: Soft green (ingredient match highlights, chips)
   - `background` / `surface` / `surfaceVariant`: Warm earth tones
   - `onSurface`: Dark text on warm backgrounds
   - `success`: Soft green (match indicator)
   - `error`: Standard red
   - Minimum 4.5:1 contrast ratio for text (WCAG)

2. **Typography scale**:
   - Page title: 24-28sp, semibold
   - Section header: 18-20sp, semibold
   - Body: 16-18sp, regular (prefer 18 for kitchen-mode)
   - Labels/badges: 12-14sp, medium

3. **Spacing**: 8pt grid, generous padding (kitchen-friendly)

4. **Component theme**: Filled or lightly elevated cards, 44pt/48dp touch targets

#### D. State Management Setup
- Set up Riverpod providers structure
- Create base providers for repositories
- Create state notifiers for each feature area

### Documentation references
- Design tokens & typography: `designs.md` lines 32-73
- Motion timing: `designs.md` lines 74-109
- Database schema for models: `supabase_migration_v2.sql`

### Verification checklist
- [ ] All 5 model classes created with correct types (no `dynamic`)
- [ ] Repository queries return correct data from Supabase
- [ ] Theme applied — warm colors visible, typography scale consistent
- [ ] Touch targets meet 44pt/48dp minimum
- [ ] Riverpod providers compile and resolve correctly

### Anti-pattern guards
- Do NOT use `dynamic` or `any` types in models — use explicit Dart types
- Do NOT hardcode colors/sizes — use theme tokens
- Do NOT create separate themes for light/dark mode yet — MVP is single theme
- Do NOT add Russian/Cyrillic fields to the UI models — MVP is Uzbek Latin only

---

## Phase 3: Navigation Shell & Home Screen

### What to implement

#### A. Navigation Shell
- Bottom navigation bar with 4 tabs: Bosh sahifa (Home), Qidiruv (Search), Nima pishirsam?, Sevimlilar (Favorites)
- Use `go_router` with `StatefulShellRoute` for persistent tab state
- "Nima pishirsam?" tab: visually emphasized with accent color pill/halo background
- Recipe Detail as a pushed route (not a tab destination)

Reference: `designs.md` lines 54-62 (Navigation model section)

#### B. Home Screen

Reference: `designs.md` lines 114-158 (Home screen playbook)

**Layout:**
- Sticky top app bar with app name/logo
- Vertical scroll of category sections
- Each category: section header ("Asosiy taomlar", "Sho'rvalar", etc.) + horizontal carousel of recipe cards
- 7 visible categories (from database `categories` table, sorted by `sort_order`)

**Recipe Card Component (REUSABLE — used across Home/Search/Favorites):**
- Recipe image (or placeholder if `image_url` is null)
- Recipe title (max 2 lines, truncated)
- Cook time display (e.g., "50 daqiqa")
- Difficulty badge pill: "Oson" / "O'rta" / "Qiyin"
- Card aspect: image 1:1 or 4:3, card width consistent in carousel

**States to handle:**
- Loading: Skeleton/shimmer placeholders
- Empty category: Hide entire section (don't show empty carousel)
- Error: Retry prompt

**Microinteractions** (from designs.md lines 123-126):
- Pressed state feedback: 80-120ms
- Smooth horizontal scroll with snap behavior
- Card tap leads to Recipe Detail (push navigation)

### Documentation references
- Home screen patterns: `designs.md` lines 114-158
- Navigation model: `designs.md` lines 54-62
- Recipe card component: `designs.md` lines 64-68
- Categories from DB: `supabase_migration_v2.sql` (categories table + seed data)

### Verification checklist
- [ ] Bottom nav shows 4 tabs, "Nima pishirsam?" is visually distinct
- [ ] Tab state persists when switching tabs (doesn't rebuild)
- [ ] Home screen loads categories from Supabase
- [ ] Horizontal carousels scroll smoothly with recipe cards
- [ ] Recipe cards show: image/placeholder, title, cook time, difficulty badge
- [ ] Empty categories are hidden
- [ ] Tapping a card navigates to Recipe Detail (can be placeholder for now)
- [ ] All text in Uzbek Latin

### Anti-pattern guards
- Do NOT use a floating action button for "Nima pishirsam?" — it's a tab destination, not an action
- Do NOT load all recipes at once — load per category with reasonable limits
- Do NOT add search icon in the app bar — Search has its own tab
- Do NOT hardcode category names — pull from database

---

## Phase 4: Recipe Detail Screen

### What to implement

Reference: `designs.md` lines 302-350 (Recipe Detail playbook)

**Layout (top to bottom):**
1. **Hero image** — 16:9 aspect ratio, full-width. Placeholder if no image_url
2. **Title** — recipe title_uz, max 2 lines, 24-28sp semibold
3. **Halal badge** — subtle, small, near title ("Halol" text or icon)
4. **Info row** — horizontal: prep time | cook time | difficulty | servings
   - Icons + labels: "Tayyorlash: 20 daq", "Pishirish: 30 daq", "O'rta", "4 kishi"
5. **Ingredients section**
   - Section header "Masalliqlar"
   - List of ingredients with amounts + units
   - Grouped by `group_key` if present (e.g., "Xamir uchun", "Nachinka uchun")
   - Display: `display_name_uz` (or fall back to ingredient `name_uz`) + amount + unit + note_uz
   - Optional ingredients marked differently (lighter text or "ixtiyoriy" label)
6. **Instructions section**
   - Section header "Tayyorlash tartibi"
   - Numbered steps from `recipe_instructions` (ordered by step_number)
   - Large readable text (18sp body for kitchen use)
7. **Favorite button** — Floating heart icon, toggles save/unsave
   - Heart fill animation: 150-200ms (from designs.md timing scale)

**Special state — Ingredient match highlighting:**
- When navigated from Ingredient Results screen, pass matched ingredient IDs
- Highlight matched ingredients with soft green background
- Non-matched ingredients displayed normally

**Microinteractions** (from designs.md lines 311-321):
- Container transform from card to detail: 280-420ms
- Heart toggle: 150-200ms with scale animation
- Smooth scroll through long content

### Documentation references
- Recipe Detail patterns: `designs.md` lines 302-350
- Motion timing: `designs.md` lines 82-96
- Schema: `supabase_migration_v2.sql` (recipes + recipe_ingredients + recipe_instructions joins)
- Ingredient grouping: `group_key` field in recipe_ingredients table

### Verification checklist
- [ ] Detail screen shows all recipe data correctly
- [ ] Ingredients grouped by group_key when present
- [ ] Instructions numbered and ordered by step_number
- [ ] Heart button toggles favorite state (saves to local storage)
- [ ] Info row shows prep/cook time, difficulty, servings
- [ ] Text is large and readable (18sp body minimum)
- [ ] Navigation back returns to origin screen
- [ ] Ingredient highlighting works when coming from Ingredient Results

### Anti-pattern guards
- Do NOT add dynamic serving scaling — explicitly excluded from MVP
- Do NOT add social sharing buttons — excluded from MVP
- Do NOT add comments or ratings — excluded from MVP
- Do NOT add step-by-step cooking mode with timer — save for post-MVP

---

## Phase 5: Search Screen

### What to implement

Reference: `designs.md` lines 161-198 (Search screen playbook)

**Layout:**
1. **Search field** — top of screen
   - Placeholder text: "Retsept nomini yozing..."
   - Clear ("x") button appears when text is entered
   - Auto-focus on tab selection (keyboard opens automatically)
2. **Results list** — vertical list of recipe cards (same component as Home)
   - Live results as user types (debounced ~300ms)
   - Uses trigram similarity search on `title_uz` via Supabase

**States** (from designs.md lines 163-167):
- **Empty input**: Friendly illustration + tip text (e.g., "Retsept nomini yozing va biz topamiz!")
- **Typing/results**: Live-updating vertical list of matching recipe cards
- **No results**: "Hech narsa topilmadi" message + suggestion to try different query or use ingredient search

**Search implementation:**
- Query Supabase using the `idx_recipes_title_uz_trgm` trigram index
- Use `similarity()` or `ILIKE` with the pg_trgm extension for typo-tolerant search
- Filter by `is_published = true`
- Order by similarity score (best matches first)
- Debounce input to avoid excessive queries

**Microinteractions** (from designs.md lines 169-172):
- Search results appear with subtle fade-in
- Clear button appears/disappears with short animation

### Documentation references
- Search patterns: `designs.md` lines 161-198
- Trigram index: `supabase_migration_v2.sql` (idx_recipes_title_uz_trgm)
- Recipe card component: reuse from Phase 3

### Verification checklist
- [ ] Search field has correct placeholder in Uzbek
- [ ] Live results appear as user types
- [ ] Typo-tolerant: minor typos still return results (trigram)
- [ ] No results state shows appropriate message
- [ ] Empty state shows illustration/guidance
- [ ] Clear button works
- [ ] Tapping result navigates to Recipe Detail
- [ ] Results only include published recipes

### Anti-pattern guards
- Do NOT add advanced filters (time, difficulty, cuisine) — deferred to Phase 2+
- Do NOT use full-text search as the only method — trigram is needed for typo tolerance
- Do NOT fetch all recipes client-side and filter — use server-side Supabase queries

---

## Phase 6: Ingredient Selection & Results Screens

### What to implement

This is the core differentiating feature. Two screens: Selection + Results.

#### A. Ingredient Selection Screen

Reference: `designs.md` lines 201-254 (Ingredient Selection playbook)

**Layout:**
1. **Typeahead input field** — top of screen
   - Placeholder: "Masalliq nomini yozing..."
   - As user types, show 5-7 autocomplete suggestions from `ingredients` table
   - Uses trigram search on `name_uz` (idx_ingredients_name_uz_trgm)
2. **Suggestion dropdown list** — appears below input during typing
   - Each suggestion shows ingredient name
   - Tap to add to selected list
3. **Selected ingredients** — horizontal row of input chips
   - Each chip shows ingredient name + "x" to remove
   - Chips animate in/out (150-200ms from timing scale)
4. **"Topish" (Find) button** — pinned at bottom
   - Disabled state until >= 1 ingredient selected
   - Accent color (primary terracotta) when active

**Microinteractions** (from designs.md lines 210-226):
- Chip add: scale-in animation 150-200ms
- Chip remove: shrink-out + layout shift 150-200ms
- Suggestion list: subtle slide-in
- Button state change: color transition

#### B. Ingredient Results Screen

Reference: `designs.md` lines 257-299 (Ingredient Results playbook)

**Layout:**
1. **Selected ingredients summary** (optional) — horizontal chip row at top (read-only) with "Tahrirlash" (Edit) button to go back
2. **Results list** — vertical list of recipe cards (variant)
   - Each card shows:
     - Recipe title
     - **Match percentage**: "85% mos keladi" (matched/total ingredients)
     - **Missing count**: "2 ta yetishmaydi"
   - Sorted by match % descending (best matches first)

**Match algorithm:**
```
Match % = (number of selected ingredients found in recipe) / (total ingredients in recipe) * 100
```
- Query: For each recipe, count how many of the user's selected ingredient IDs appear in `recipe_ingredients`
- This can be done via a Supabase RPC function or client-side calculation
- Only show recipes with at least 1 match
- Optional grouping: "Best matches" (>=80%) vs "Possible with purchases" (<80%)

**Navigation from results:**
- Tapping a recipe card navigates to Recipe Detail
- Pass matched ingredient IDs to Recipe Detail for highlighting (Phase 4 feature)

**Microinteractions** (from designs.md lines 266-271):
- Results list entrance: staggered fade-in
- Match percentage badge: filled bar or colored badge

### Documentation references
- Ingredient Selection: `designs.md` lines 201-254
- Ingredient Results: `designs.md` lines 257-299
- Ingredient autocomplete index: `supabase_migration_v2.sql` (idx_ingredients_name_uz_trgm)
- Recipe-ingredient junction: `supabase_migration_v2.sql` (recipe_ingredients table)
- Match formula: `mvp-features.md` ("Match % = matched/total ingredients")

### Verification checklist
- [ ] Typeahead shows ingredient suggestions as user types
- [ ] Suggestions are typo-tolerant (trigram search)
- [ ] Selected ingredients appear as chips
- [ ] Chips can be removed by tapping "x"
- [ ] "Topish" button disabled when no ingredients selected
- [ ] Results screen shows recipes ranked by match %
- [ ] Match % calculation is correct
- [ ] Missing ingredient count is correct
- [ ] Tapping a result navigates to Recipe Detail with matched ingredients highlighted
- [ ] "Edit" button returns to selection screen with previous selections preserved

### Anti-pattern guards
- Do NOT implement ingredient scanning or voice input — excluded from MVP
- Do NOT add ingredient categories/grouping in selection UI — keep it simple typeahead
- Do NOT calculate matches client-side if recipe count grows — use database query
- Do NOT show recipes with 0% match

---

## Phase 7: Favorites Screen & Local Storage

### What to implement

Reference: `designs.md` lines 353-393 (Favorites screen playbook)

#### A. Local Storage for Favorites
- Store favorite recipe IDs in local storage (SharedPreferences or Hive)
- No cloud sync, no user account — purely local
- Operations: add, remove, check if favorited, get all favorite IDs

#### B. Favorites Screen

**Layout:**
1. **Vertical list** of recipe cards (reuse standard recipe card from Phase 3)
   - Shows all favorited recipes
   - Fetches recipe details from Supabase using stored IDs

**States:**
- **Has favorites**: Scrollable list of recipe cards
- **Empty state**: "Hali sevimlilar yo'q" (No favorites yet) + illustration + CTA button to Home or Ingredient tab

**Interactions:**
- Tap card -> Recipe Detail (push navigation)
- Remove from favorites: swipe-to-dismiss or long-press, with snackbar "Undo" option
  - Snackbar: 180-240ms enter/exit (from timing scale)
  - Undo timeout: ~4 seconds

#### C. Favorite Toggle Integration
- Heart button on Recipe Detail (Phase 4) writes to local storage
- Heart button state reflects current favorite status
- Heart animation: 150-200ms scale + fill

### Documentation references
- Favorites patterns: `designs.md` lines 353-393
- Snackbar behavior: `designs.md` lines 105-108
- Heart toggle timing: `designs.md` lines 82-96

### Verification checklist
- [ ] Favorites persist across app restarts (local storage)
- [ ] Empty favorites screen shows correct Uzbek message + CTA
- [ ] Favorited recipes appear with correct data
- [ ] Remove from favorites works with Undo snackbar
- [ ] Heart on Recipe Detail reflects current state
- [ ] Heart toggle updates Favorites list immediately

### Anti-pattern guards
- Do NOT use Supabase for favorites storage — it's local only (no accounts)
- Do NOT add folders/collections for favorites — MVP is a single flat list
- Do NOT add sorting/filtering in favorites — just show the list

---

## Phase 8: Polish, Animations & Edge Cases

### What to implement

#### A. Animations & Transitions

Reference: `designs.md` lines 74-109 (Motion system)

1. **Screen transitions**: Card -> Recipe Detail container transform (280-420ms, ease-out)
2. **List animations**: Staggered entrance for recipe cards (220-320ms per item)
3. **Skeleton loading**: Shimmer placeholders during data fetch (max 1.2s perceived loading)
4. **Reduced motion**: Check `MediaQuery.disableAnimations` and fall back to fade-only

#### B. Empty & Error States

Reference: `designs.md` lines 396-405 (Cross-cutting states)

- Network error -> Retry button with clear message
- Empty search results -> Helpful suggestion text
- Empty category -> Hide section (don't show empty carousel)
- Empty favorites -> Illustration + navigation CTA
- Image loading failed -> Placeholder with recipe initial or icon

#### C. Accessibility

Reference: `designs.md` accessibility sections per screen

- Touch targets: 44pt/48dp minimum everywhere
- Text contrast: 4.5:1 minimum (test with contrast checker)
- State not conveyed by color alone (add text labels for difficulty, match %)
- Support for larger text sizes (Dynamic Type / system font scaling)
- Semantic labels on interactive elements

#### D. Performance
- Image caching via `cached_network_image`
- Debounced search input (300ms)
- Pagination for long recipe lists (if needed beyond 50)
- Lazy loading for horizontal carousels

### Verification checklist
- [ ] Container transform animation works smoothly (card -> detail)
- [ ] Skeleton loading visible during data fetch
- [ ] Reduced motion setting disables animations
- [ ] All touch targets >= 44pt/48dp
- [ ] Text contrast passes 4.5:1
- [ ] Error states show meaningful messages in Uzbek
- [ ] App handles no-network gracefully
- [ ] Image placeholders display when image_url is null
- [ ] No jank or dropped frames in scrolling

### Anti-pattern guards
- Do NOT add complex hero animations that cause jank
- Do NOT over-animate — keep to the timing scale in designs.md
- Do NOT skip reduced-motion support
- Do NOT add offline-first caching — MVP requires network for data

---

## Phase 9: Final Testing & Release Preparation

### What to implement

1. **End-to-end user flow testing**
   - Browse -> Tap recipe -> View detail -> Save to favorites -> Check favorites
   - Search -> Type query -> See results -> Tap recipe
   - Ingredient selection -> Add 3 ingredients -> Find recipes -> View match -> Open detail (ingredients highlighted)
   - Favorites -> Remove recipe -> Undo -> Verify restored

2. **Data verification**
   - All 50 recipes render correctly
   - All ingredients display with correct amounts/units
   - All instructions numbered and readable
   - Categories populated correctly (7 main + 1 "boshqa")
   - No missing required fields in UI

3. **Device testing**
   - Test on iOS simulator (iPhone SE for small screen, iPhone 15 for standard)
   - Test on Android emulator (small + large device)
   - Verify text scaling at 1.0x, 1.5x, 2.0x
   - Test landscape orientation (should work or lock to portrait)

4. **Performance benchmarks**
   - App cold start < 3 seconds
   - Screen transitions smooth (60fps)
   - Search results appear within 500ms of typing
   - Ingredient autocomplete < 300ms response

5. **Release prep**
   - App icon and splash screen
   - App name: "MBP" in device
   - Review all Uzbek text for correctness

### Verification checklist
- [ ] All 5 user flows work end-to-end without crashes
- [ ] All 50 recipes render with complete data
- [ ] Works on both iOS and Android
- [ ] Performance targets met
- [ ] All text is in Uzbek Latin (no English UI text leaked)
- [ ] Halal badge displays on recipe detail

---

## Phase Summary

| Phase | Focus | Key Deliverable |
|-------|-------|----------------|
| 1 | Project Setup & Supabase Backend | Flutter project + database with 50 recipes |
| 2 | Data Layer & Design System | Models, repositories, theme, state management |
| 3 | Navigation Shell & Home Screen | Bottom nav + category carousels + recipe cards |
| 4 | Recipe Detail Screen | Full recipe view + favorites toggle |
| 5 | Search Screen | Live trigram search with results |
| 6 | Ingredient Selection & Results | Core "Nima pishirsam?" feature |
| 7 | Favorites Screen & Local Storage | Persistent local favorites |
| 8 | Polish, Animations & Edge Cases | Motion, accessibility, error states |
| 9 | Final Testing & Release Prep | E2E testing, device testing, release |

### Implementation Order Rationale
- Phase 1-2 are foundation (no UI without data + theme)
- Phase 3 establishes navigation shell (all other screens plug into it)
- Phase 4 before features that navigate to it (Search, Ingredients, Favorites all go to Detail)
- Phase 5-6 are the search features (simple search before complex ingredient matching)
- Phase 7 is favorites (depends on Detail screen's heart button)
- Phase 8-9 are polish and verification (after all features work)

---

## Database Schema Quick Reference

### Tables
- **categories** (8 rows): id, slug, name_uz, sort_order
- **recipes**: id, title_uz, slug, category_id(FK), halal_status, image_url, prep/cook/total_time_min, servings, difficulty, is_published
- **ingredients**: id, name_uz, group_name
- **recipe_ingredients**: id, recipe_id(FK), ingredient_id(FK), group_key, amount, unit, display_name_uz, note_uz, sort_order, is_optional
- **recipe_instructions**: id, recipe_id(FK), step_number, text_uz, image_url, timer_seconds

### Key Indexes
- `idx_recipes_title_uz_trgm` — trigram on title_uz (typo-tolerant search)
- `idx_ingredients_name_uz_trgm` — trigram on name_uz (autocomplete)
- `idx_recipes_category` — category_id WHERE is_published
- `idx_ri_ingredient` — ingredient_id (for match queries)

### Difficulty Values
- `oson` (Easy), `o_rta` (Medium), `qiyin` (Hard)

### Unit Values
- g, kg, ml, l, pcs, tbsp, tsp, cup, pinch
