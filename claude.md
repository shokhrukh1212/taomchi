# MBP - Uzbek Recipe App: MVP Implementation Plan

## Project Overview

**App Name:** MBP (Mobile recipe app for Uzbekistan)
**Tech Stack:** Flutter (mobile) + Supabase (Postgres backend)
**Core Feature:** "Nima pishirsam?" — ingredient-based recipe discovery
**Language:** Uzbek Latin UI only (MVP)
**Database:** 50 seed recipes, 5 tables (categories, recipes, ingredients, recipe_ingredients, recipe_instructions)

### Screens (8 total)

1. Splash Screen — Fullscreen logo with fade/scale animation
2. Onboarding — 3 horizontal swipeable screens (first launch only)
3. Home — Browse recipes by category (horizontal carousels)
4. Search — Find recipes by name (live local results)
5. Ingredient Selection — "Nima pishirsam?" typeahead + chips
6. Ingredient Results — Recipes ranked by match %
7. Recipe Detail — Full recipe view (pushed screen, not a tab)
8. Favorites — Locally saved recipes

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

| Document                         | Purpose                                                                   | Key Sections                                                                                                                                                                                                                                                     |
| -------------------------------- | ------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `mvp-planning-document-final.md` | Full MVP spec: user flows, screens, features, exclusions                  | Entire document                                                                                                                                                                                                                                                  |
| `mvp-features.md`                | Feature list with scope boundaries                                        | 7 MVP features defined                                                                                                                                                                                                                                           |
| `designs_new.md`                 | UI/UX design spec: global system, per-screen specs, motion, accessibility | 1️⃣ Global (1-18), 2️⃣ Splash (20-26), 3️⃣ Onboarding (28-36), 4️⃣ Home (38-48), 5️⃣ Search (50-64), 6️⃣ Ingredient Selection (66-83), 7️⃣ Ingredient Results (85-94), 8️⃣ Recipe Detail (96-108), 9️⃣ Favorites (110-117), 🎬 Motion (127-139), 💎 Cultural UX (141-147) |
| `designs_old.md`                 | Previous design research report (superseded by designs_new.md)            | Reference only                                                                                                                                                                                                                                                   |
| `supabase_migration_v2.sql`      | Complete database schema with RLS, indexes, triggers                      | All tables + indexes                                                                                                                                                                                                                                             |
| `mvp_50_database/`               | 50 seed recipes in JSON format (recipes, ingredients, instructions)       | JSON files for import                                                                                                                                                                                                                                            |
| `mvp_50_database/README.md`      | Data status notes, known quality issues                                   | Import guidance                                                                                                                                                                                                                                                  |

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

Reference: `designs_new.md` lines 1-18 (1️⃣ Global UI System)

1. **Color palette** (concrete hex values from design spec):

   - `background`: Cream/off-white `#FDF5E6`
   - `primary`: Terracotta/orange `#E07A5F` (CTA buttons, emphasized tab)
   - `secondary`: Saffron yellow `#F2CC8F`
   - `accent`: Soft green/teal `#42A67F` (ingredient match highlights, chips)
   - `highlight`: Turquoise `#40E0D0`
   - `onSurface`: Dark gray `#333333` (primary text)
   - `onSurfaceVariant`: Mid-gray `#666666` (secondary text)
   - `error`: Bright red/orange `#E63946` / `#FF9500`
   - `success`: Green `#4CAF50`
   - WCAG AA contrast: >= 4.5:1 normal text, >= 3:1 large text

2. **Typography scale** (SF Pro Text iOS / Roboto Android):

   - H1 page title: ~34pt, bold
   - H2 section header: ~24pt, bold/medium
   - H3 subsection: ~20pt, semibold
   - Body: 17pt, regular (kitchen-readable)
   - Secondary body: 15pt, regular
   - Captions: 13pt, regular
   - Minimum: never below ~12pt
   - Line height: 1.4-1.6x font size

3. **Spacing** (8-point grid):

   - Screen edge padding: 16dp
   - Small gaps: 8dp
   - Section gaps: 24dp
   - List item spacing: 16dp between items
   - Card internal padding: 8-12dp

4. **Border radius**: Cards 8dp, buttons/chips 16dp (pill), smaller elements 8dp

5. **Shadows/elevation**: Cards 2-4dp, buttons/footers 1-2dp, floating/modals 8dp

6. **Component theme**: Filled or lightly elevated cards, 44pt/48dp touch targets, press feedback 0.96x scale ~100ms

#### D. State Management Setup

- Set up Riverpod providers structure
- Create base providers for repositories
- Create state notifiers for each feature area

### Documentation references

- Global UI System (colors, typography, spacing, components): `designs_new.md` lines 1-18
- Motion & Animation Principles: `designs_new.md` lines 127-139
- Cultural & One-handed UX Notes: `designs_new.md` lines 141-147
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

## Phase 3: Splash Screen & Onboarding

### What to implement

#### A. Splash Screen

Reference: `designs_new.md` lines 20-26 (2️⃣ Splash Screen)

**Layout:**

- Fullscreen with app logo centered
- Background: cream/off-white `#FDF5E6`
- Logo: subtle fade-in + scale animation (~1.5s duration)
- Transition: cross-dissolve to Home or Onboarding (200ms fade)
- Optional: loading progress indicator with shimmer effect

**Behavior:**

- Shows on every app launch
- Duration: ~1.5s animation, then auto-transition
- First launch -> transition to Onboarding
- Subsequent launches -> transition to Home
- Track "has seen onboarding" flag in local storage (SharedPreferences)

#### B. Onboarding Flow

Reference: `designs_new.md` lines 28-36 (3️⃣ Onboarding)

**Layout:**

- Maximum 3 horizontal swipeable screens (PageView)
- Each screen: ~40-50% height image/illustration at top, warm Uzbek-themed
- Below image: title text + brief description
- Pagination dots at bottom (indicate current page)
- Skip affordance: top-right corner ("O'tkazib yuborish")
- Final screen: "Boshlash" (Start) button instead of skip

**Content suggestions for 3 screens:**

1. Welcome / app purpose (browse recipes)
2. "Nima pishirsam?" feature introduction (cook from what you have)
3. Favorites / get started

**Microinteractions** (from designs_new.md):

- Swipe transitions: 300ms ease-out horizontal slide
- Page content fade-in: 250ms on each page load
- Pagination dots: animate active state

### Documentation references

- Splash Screen: `designs_new.md` lines 20-26
- Onboarding: `designs_new.md` lines 28-36
- Motion principles: `designs_new.md` lines 127-139

### Verification checklist

- [ ] Splash screen shows logo with fade/scale animation
- [ ] Splash transitions to Onboarding on first launch
- [ ] Splash transitions to Home on subsequent launches
- [ ] Onboarding has exactly 3 swipeable pages
- [ ] Skip link works from any page
- [ ] Final page has "Boshlash" button that goes to Home
- [ ] Pagination dots reflect current page
- [ ] "Has seen onboarding" persists in local storage
- [ ] All text in Uzbek Latin

### Anti-pattern guards

- Do NOT show onboarding on every launch — only first time
- Do NOT make onboarding mandatory (skip must always work)
- Do NOT add more than 3 screens — keep it brief
- Do NOT block the splash screen on network requests

---

## Phase 4: Navigation Shell & Home Screen

### What to implement

#### A. Navigation Shell

- Bottom navigation bar with 4 tabs: Bosh sahifa (Home), Qidiruv (Search), Nima pishirsam?, Sevimlilar (Favorites)
- Use `go_router` with `StatefulShellRoute` for persistent tab state
- "Nima pishirsam?" tab: centered and visually emphasized with accent color or larger icon
- Bottom nav height: 56dp, icons 24dp, label only on active tab (with >= 4 tabs)
- Min 80-100dp per tab for thumb reach
- Recipe Detail as a pushed route (not a tab destination)

Reference: `designs_new.md` lines 15 (bottom navigation specs)

#### B. Home Screen

Reference: `designs_new.md` lines 38-48 (4️⃣ Home Screen)

**Layout:**

- Fixed (pinned) top app bar with app name/logo
- Vertical scroll of category sections
- Each category: section header (~20pt semibold, 16dp padding) + horizontal carousel of recipe cards
- 7 visible categories (from database `categories` table, sorted by `sort_order`)

**Recipe Card Component (REUSABLE — used across Home/Search/Favorites):**

- Card dimensions: ~160x200dp, 3:2 aspect ratio
- 8dp corner radius + light drop shadow (2-4dp elevation)
- Recipe image (or placeholder if `image_url` is null)
- Recipe title: 16-17pt semibold, max 2 lines, truncated
- Cook time display (e.g., "50 daqiqa")
- Difficulty badge pill: "Oson" / "O'rta" / "Qiyin" (8dp radius pill)
- 8-12dp internal padding in text area, 8dp between cards
- Press feedback: 0.96x scale, ease-out ~100ms

**States to handle:**

- Loading: Skeleton shimmer placeholders (800-1000ms left-to-right glow)
- Empty category: Hide entire section (don't show empty carousel)
- Error: Retry prompt
- Pull-to-refresh: skeleton loader + shimmer (not spinner)

**Microinteractions** (from designs_new.md):

- Card press: scale 0.96x, ~100ms
- Category title: fade-in from left 150ms
- Cards: fade/slide from right 200ms
- Card tap leads to Recipe Detail (push navigation, horizontal slide ~300ms)

### Documentation references

- Home screen: `designs_new.md` lines 38-48
- Bottom navigation: `designs_new.md` line 15
- Card style: `designs_new.md` line 9
- Motion principles: `designs_new.md` lines 127-139
- Categories from DB: `supabase_migration_v2.sql` (categories table + seed data)

### Verification checklist

- [ ] Bottom nav shows 4 tabs, "Nima pishirsam?" is visually distinct (centered, accent)
- [ ] Tab state persists when switching tabs (doesn't rebuild)
- [ ] Home screen loads categories from Supabase
- [ ] Horizontal carousels scroll smoothly with recipe cards
- [ ] Recipe cards show: image/placeholder, title, cook time, difficulty badge
- [ ] Card dimensions ~160x200dp with 8dp radius
- [ ] Empty categories are hidden
- [ ] Skeleton shimmer loading state works
- [ ] Pull-to-refresh triggers skeleton reload (not spinner)
- [ ] Tapping a card navigates to Recipe Detail
- [ ] All text in Uzbek Latin

### Anti-pattern guards

- Do NOT use a floating action button for "Nima pishirsam?" — it's a tab destination, not an action
- Do NOT load all recipes at once — load per category with reasonable limits
- Do NOT add search icon in the app bar — Search has its own tab
- Do NOT hardcode category names — pull from database
- Do NOT use scrollable tabs in bottom nav (Material "Don't")

---

## Phase 5: Recipe Detail Screen

### What to implement

Reference: `designs_new.md` lines 96-108 (8️⃣ Recipe Detail)

**Layout (top to bottom):**

1. **Hero image** — full-width, ~40% screen height, 16:9 aspect ratio
   - Parallax scroll effect (image scrolls at different rate than content)
   - Back arrow: top-left, white, overlaid on image
   - Placeholder if no image_url
2. **White content panel** — overlaps bottom of image slightly
3. **Title** — recipe title_uz, 24pt bold, max 2 lines
4. **Halal badge** — icon + "Halol" text, subtle gray
5. **Info row** — horizontal with icons:
   - Clock icon + "15 min" (prep time)
   - Fire icon + "30 min" (cook time)
   - Difficulty badge
   - People icon + "4 porsiya" (servings)
6. **Ingredients section**
   - Section header "Masalliqlar"
   - List with checkbox circle or bullet per ingredient
   - Tappable to mark as "gathered" — animate check (fade+scale 100-150ms, optional green circle)
   - Grouped by `group_key` if present (e.g., "Xamir uchun", "Nachinka uchun")
   - Display: `display_name_uz` (or fall back to ingredient `name_uz`) + amount + unit + note_uz
   - Optional ingredients marked differently (lighter text or "ixtiyoriy" label)
7. **Instructions section**
   - Section header "Tayyorlash tartibi"
   - Numbered steps (1., 2., 3.) from `recipe_instructions` (ordered by step_number)
   - ~16-17pt text with 1.4x line spacing for kitchen readability
   - Optional: step completion animation (fade to gray or strikethrough, 150ms ease-out)
8. **Favorite button** — Floating, 56x56dp, bottom-right, 16dp from edges
   - Scale/bounce animation ~200ms + fill/unfill icon
   - Light haptic feedback (Apple UIFeedbackGenerator)
   - Optional: particle/ripple effect (Duolingo-style)

**Special state — Ingredient match highlighting:**

- When navigated from Ingredient Results screen, pass matched ingredient IDs
- Highlight matched ingredients with soft green background (`#42A67F` tint)
- Non-matched ingredients displayed normally

**Microinteractions** (from designs_new.md 🎬 Motion section):

- Page transition: horizontal slide ~300ms ease-out
- Heart toggle: scale/bounce 200ms + fill + light haptic
- Ingredient check: fade+scale 100-150ms
- Parallax image: smooth scroll tracking
- Back swipe: iOS-style swipe-from-left-edge

### Documentation references

- Recipe Detail: `designs_new.md` lines 96-108
- Motion & Animation: `designs_new.md` lines 127-139
- Schema: `supabase_migration_v2.sql` (recipes + recipe_ingredients + recipe_instructions joins)
- Ingredient grouping: `group_key` field in recipe_ingredients table

### Verification checklist

- [ ] Detail screen shows all recipe data correctly
- [ ] Hero image with parallax scroll effect works
- [ ] Ingredients grouped by group_key when present
- [ ] Ingredient check animation works (tap to mark)
- [ ] Instructions numbered and ordered by step_number
- [ ] Heart button (56x56dp, bottom-right) toggles favorite state
- [ ] Heart animation: scale/bounce 200ms with haptic
- [ ] Info row shows icons + prep/cook time, difficulty, servings
- [ ] Text is readable (16-17pt body, 1.4x line height)
- [ ] Back arrow and swipe-from-left both navigate back
- [ ] Ingredient highlighting works when coming from Ingredient Results

### Anti-pattern guards

- Do NOT add dynamic serving scaling — explicitly excluded from MVP
- Do NOT add social sharing buttons — excluded from MVP
- Do NOT add comments or ratings — excluded from MVP
- Do NOT add step-by-step cooking mode with timer — save for post-MVP

---

## Phase 6: Search Screen

### What to implement

Reference: `designs_new.md` lines 50-64 (5️⃣ Search Screen)

**Layout:**

1. **Search field** — top of screen, 16dp padding left/right
   - Back arrow (if navigated) or "x" clear icon left, search icon right
   - Placeholder text: "Retsept nomini yozing..."
   - Keyboard opens on focus
   - Optionally show recent searches or suggestions below input (e.g., "Palov", "Moshxo'rda")
   - Suggestion chips: 8-12dp margin between
2. **Results list** — vertical list of recipe cards (same component as Home)
   - Live results as user types (debounced ~300ms)
   - Uses trigram similarity search on `title_uz` via Supabase

**States:**

- **Empty input**: Friendly illustration + tip text (e.g., "Retsept nomini yozing va biz topamiz!")
- **Typing/results**: Live-updating vertical list of matching recipe cards
- **No results**: "Hech narsa topilmadi" centered ~16-18pt with icon + suggestion to try ingredient search

**Search implementation:**

- Query Supabase using the `idx_recipes_title_uz_trgm` trigram index
- Use `similarity()` or `ILIKE` with the pg_trgm extension for typo-tolerant search
- Filter by `is_published = true`
- Order by similarity score (best matches first)
- Debounce input to avoid excessive queries

**Microinteractions:**

- Search results appear with subtle fade-in
- Clear button appears/disappears with short animation

### Documentation references

- Search screen: `designs_new.md` lines 50-64
- Trigram index: `supabase_migration_v2.sql` (idx_recipes_title_uz_trgm)
- Recipe card component: reuse from Phase 4
- Motion principles: `designs_new.md` lines 127-139

### Verification checklist

- [ ] Search field has correct placeholder in Uzbek
- [ ] Live results appear as user types
- [ ] Typo-tolerant: minor typos still return results (trigram)
- [ ] No results state shows "Hech narsa topilmadi" with icon
- [ ] Empty state shows illustration/guidance
- [ ] Clear button works
- [ ] Tapping result navigates to Recipe Detail
- [ ] Results only include published recipes

### Anti-pattern guards

- Do NOT add advanced filters (time, difficulty, cuisine) — deferred to Phase 2+
- Do NOT use full-text search as the only method — trigram is needed for typo tolerance
- Do NOT fetch all recipes client-side and filter — use server-side Supabase queries

---

## Phase 7: Ingredient Selection & Results Screens

### What to implement

This is the core differentiating feature. Two screens: Selection + Results.

#### A. Ingredient Selection Screen

Reference: `designs_new.md` lines 66-83 (6️⃣ Ingredient Selection)

**Layout:**

1. **Title**: "Nima pishirsam?" ~24pt bold, centered
2. **Typeahead input field** — rounded rectangle, 48dp height, 24dp radius, gray background
   - Placeholder: "+ Masalliq qo'shish"
   - As user types, show 5-7 autocomplete suggestions from `ingredients` table
   - Uses trigram search on `name_uz` (idx_ingredients_name_uz_trgm)
3. **Suggestion dropdown list** — appears below input during typing
   - Each suggestion shows ingredient name
   - Tap to add to selected list
4. **Selected ingredients** — row of input chips
   - 16dp horizontal, 8dp vertical padding, 16dp radius, gentle accent background
   - Each chip shows ingredient name + "x" icon on right to remove
   - Chips animate in/out (fade and scale ~100ms)
5. **"Topish" (Find) button** — pinned at bottom, 48dp height
   - Disabled state (gray `#CCCCCC`) until >= 1 ingredient selected
   - Enabled: terracotta `#E07A5F`, white text
   - Brief scale ease-out 150ms on press

**Spacing:** 16dp margins, 8dp between chips, 16dp input-to-chips, 24dp chips-to-button

#### B. Ingredient Results Screen

Reference: `designs_new.md` lines 85-94 (7️⃣ Ingredient Results)

**Layout:**

1. **Selected ingredients summary** (optional) — horizontal chip row at top (read-only) with "Tahrirlash" (Edit) button to go back
2. **Results list** — vertical list of recipe cards (variant), 16dp between cards, 16dp card padding
   - Each card shows:
     - Recipe title
     - **Match percentage**: "NN% mos keladi" in highlighted green text
     - **Missing count**: "X ta yetishmaydi" in gray
   - Sorted by match % descending (best matches first)

**No results state:** "Mos retsept topilmadi. Boshqa masalliqlar qo'shib ko'ring." centered ~18pt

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
- Pass matched ingredient IDs to Recipe Detail for highlighting (Phase 5 feature)
- Highlight matching ingredients in green (`#42A67F`)

### Documentation references

- Ingredient Selection: `designs_new.md` lines 66-83
- Ingredient Results: `designs_new.md` lines 85-94
- Ingredient autocomplete index: `supabase_migration_v2.sql` (idx_ingredients_name_uz_trgm)
- Recipe-ingredient junction: `supabase_migration_v2.sql` (recipe_ingredients table)
- Match formula: `mvp-features.md` ("Match % = matched/total ingredients")
- Motion principles: `designs_new.md` lines 127-139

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

## Phase 8: Favorites Screen & Local Storage

### What to implement

Reference: `designs_new.md` lines 110-117 (9️⃣ Favorites Screen)

#### A. Local Storage for Favorites

- Store favorite recipe IDs in local storage (SharedPreferences or Hive)
- No cloud sync, no user account — purely local
- Operations: add, remove, check if favorited, get all favorite IDs

#### B. Favorites Screen

**Layout:**

1. **Vertical list** of recipe cards (reuse standard recipe card from Phase 3)
   - Shows all favorited recipes
   - Fetches recipe details from Supabase using stored IDs

**Layout:**

- Top bar: "Sevimlilar" (20pt bold) + back arrow if needed
- Sorting: most recently added first

**States:**

- **Has favorites**: Scrollable list of recipe cards
- **Empty state**: "Hali sevimlilar yo'q" (18pt) + subtitle "Yuragingizni bosib retsept qo'shish" + illustration + CTA "Bosh sahifaga o'tish" button

**Interactions:**

- Tap card -> Recipe Detail (push navigation)
- Remove from favorites: swipe-to-dismiss or long-press, with snackbar "Undo" option
  - Snackbar: 180-240ms enter/exit (from timing scale)
  - Undo timeout: ~4 seconds

#### C. Favorite Toggle Integration

- Heart button on Recipe Detail (Phase 5) writes to local storage
- Heart button state reflects current favorite status
- Heart animation: scale/bounce 200ms + fill + light haptic

### Documentation references

- Favorites screen: `designs_new.md` lines 110-117
- Motion & Animation: `designs_new.md` lines 127-139
- Heart toggle: same motion section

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

## Phase 9: Polish, Animations & Edge Cases

### What to implement

#### A. Animations & Transitions

Reference: `designs_new.md` lines 127-139 (🎬 Motion & Animation Principles)

**Timing hierarchy:**

- Micro-interactions: <= 150ms (card press, chip add/remove, icon toggle)
- Screen changes: ~300ms ease-out (horizontal slide for detail, vertical/fade for modals)
- Exit transitions: slightly faster than entry (reduce perceived latency)
- Platform default: ~300ms for most transitions

**Specific animations:**

1. **Card press**: 0.95x scale, 100-150ms ease-out
2. **Button press**: 0.96x scale or ripple, ~100ms
3. **Page transitions**: horizontal slide for detail, ~300ms ease-out
4. **Favorite heart**: scale/bounce 200ms + fill icon + light haptic + optional particle/ripple
5. **Ingredient check**: fade+scale 100-150ms checkmark + optional green circle
6. **Step completion**: fade to gray or strikethrough, 150ms ease-out
7. **Skeleton loading**: placeholder boxes + shimmer, 800-1000ms left-to-right glow (LinkedIn/DoorDash style)
8. **Pull-to-refresh**: skeleton loader + subtle shimmer (NOT spinner)
9. **Haptic feedback**: light haptics for confirmations (Apple UIFeedbackGenerator)
10. **Reduced motion**: respect system setting, fall back to fade-only alternatives

#### B. Empty & Error States

- Network error -> Retry button with clear message in Uzbek
- Empty search results -> "Hech narsa topilmadi" with icon + suggestion
- Empty category -> Hide section (don't show empty carousel)
- Empty favorites -> "Hali sevimlilar yo'q" + illustration + CTA
- Empty ingredient results -> "Mos retsept topilmadi" + suggestion
- Image loading failed -> Placeholder with recipe initial or icon

#### C. Accessibility

Reference: `designs_new.md` line 18 (accessibility section in Global UI)

- Touch targets: >= 44x44pt minimum everywhere
- Text contrast: >= 4.5:1 normal text, >= 3:1 large text (WCAG AA)
- State not conveyed by color alone (add text labels for difficulty, match %)
- Descriptive labels for icons (e.g., VoiceOver "Qidirish" for search)
- Image alt text: recipe name or brief description
- Support dynamic type scaling with relative font units
- One-handed layouts: primary actions in thumb "green zone" (bottom of screen)
- Adequate spacing to prevent mis-taps

#### D. Cultural & One-handed UX

Reference: `designs_new.md` lines 141-147 (💎 Cultural & One-handed UX Notes)

- Warm, local palette: earthy reds, yellows, greens inspired by Uzbek textiles/ikat
- Uzbek Latin language: friendly, informal tone throughout
- Readability for users at arm's length or with moisture on fingers
- Thumb-friendly layout: actions in natural thumb zone
- Cultural trust: subtle Halal badge, minimal functional style

#### E. Performance

- Image caching via `cached_network_image`
- Debounced search input (300ms)
- Pagination for long recipe lists (if needed beyond 50)
- Lazy loading for horizontal carousels

### Verification checklist

- [ ] All animations follow timing hierarchy (<=150ms micro, ~300ms transitions)
- [ ] Skeleton shimmer loading visible (800-1000ms glow cycle)
- [ ] Pull-to-refresh uses skeleton, not spinner
- [ ] Reduced motion setting disables/simplifies animations
- [ ] Haptic feedback fires on heart toggle and confirmations
- [ ] All touch targets >= 44x44pt
- [ ] Text contrast passes WCAG AA (4.5:1 normal, 3:1 large)
- [ ] Error/empty states show meaningful messages in Uzbek
- [ ] App handles no-network gracefully
- [ ] Image placeholders display when image_url is null
- [ ] No jank or dropped frames in scrolling
- [ ] Primary actions accessible by thumb (bottom of screen)

### Anti-pattern guards

- Do NOT add complex hero animations that cause jank
- Do NOT over-animate — keep to the timing hierarchy in designs_new.md
- Do NOT skip reduced-motion support
- Do NOT add offline-first caching — MVP requires network for data
- Do NOT use spinners for loading — use skeleton shimmer instead

---

## Phase 10: Final Testing & Release Preparation

### What to implement

1. **End-to-end user flow testing**

   - First launch -> Splash -> Onboarding (3 screens) -> Home
   - Second launch -> Splash -> Home (skip onboarding)
   - Browse -> Tap recipe -> View detail -> Save to favorites -> Check favorites
   - Search -> Type query -> See results -> Tap recipe
   - Ingredient selection -> Add 3 ingredients -> Find recipes -> View match -> Open detail (ingredients highlighted)
   - Favorites -> Remove recipe -> Undo -> Verify restored
   - Back navigation: swipe-from-left edge on iOS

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
   - Test one-handed reachability (primary actions in thumb zone)

4. **Performance benchmarks**

   - App cold start < 3 seconds (including splash animation)
   - Screen transitions smooth (60fps)
   - Search results appear within 500ms of typing
   - Ingredient autocomplete < 300ms response
   - Skeleton shimmer renders without jank

5. **Release prep**
   - App icon and splash screen (already implemented in Phase 3)
   - App name: "MBP" in device
   - Review all Uzbek text for correctness

### Verification checklist

- [ ] All 7 user flows work end-to-end without crashes
- [ ] Splash + Onboarding first-launch flow works
- [ ] Onboarding is skipped on subsequent launches
- [ ] All 50 recipes render with complete data
- [ ] Works on both iOS and Android
- [ ] Performance targets met
- [ ] All text is in Uzbek Latin (no English UI text leaked)
- [ ] Halal badge displays on recipe detail
- [ ] Colors match design spec hex values

---

## Phase Summary

| Phase | Focus                            | Key Deliverable                                             |
| ----- | -------------------------------- | ----------------------------------------------------------- |
| 1     | Project Setup & Supabase Backend | Flutter project + database with 50 recipes                  |
| 2     | Data Layer & Design System       | Models, repositories, theme (hex colors), state management  |
| 3     | Splash Screen & Onboarding       | First-launch experience (3 swipeable screens)               |
| 4     | Navigation Shell & Home Screen   | Bottom nav + category carousels + recipe cards              |
| 5     | Recipe Detail Screen             | Full recipe view with parallax, ingredient check, favorites |
| 6     | Search Screen                    | Live trigram search with results                            |
| 7     | Ingredient Selection & Results   | Core "Nima pishirsam?" feature                              |
| 8     | Favorites Screen & Local Storage | Persistent local favorites                                  |
| 9     | Polish, Animations & Edge Cases  | Motion system, skeleton shimmer, haptics, accessibility     |
| 10    | Final Testing & Release Prep     | E2E testing (incl. splash/onboarding), device testing       |

### Implementation Order Rationale

- Phase 1-2 are foundation (no UI without data + theme)
- Phase 3 is splash/onboarding (first thing user sees, sets up local storage pattern)
- Phase 4 establishes navigation shell (all other screens plug into it)
- Phase 5 before features that navigate to it (Search, Ingredients, Favorites all go to Detail)
- Phase 6-7 are the search features (simple search before complex ingredient matching)
- Phase 8 is favorites (depends on Detail screen's heart button)
- Phase 9-10 are polish and verification (after all features work)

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

- gr, kg, ml, l, dona, "osh qoshiq", "choy qoshiq", "stakan/piyola", "chimdin"
