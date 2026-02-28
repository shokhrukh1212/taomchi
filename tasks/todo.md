# Phase 1: Project Setup & Supabase Backend — Implementation Plan

## Overview
Set up the Flutter project, configure Supabase, and create a **reusable** data import pipeline that can be re-run whenever the recipe JSON files change.

---

## Sub-phase 1A: Flutter Project Initialization

### Tasks
- [ ] Run `flutter create --org com.mbp mbp` inside the `recipe/` directory
- [ ] Verify project compiles: `cd mbp && flutter run` (on simulator)
- [ ] Create folder structure inside `lib/`:
  ```
  lib/
  ├── core/
  │   ├── config/          # Supabase client, env config
  │   ├── theme/           # (Phase 2 — placeholder only)
  │   └── constants/       # App-wide constants
  ├── features/            # Feature-first modules (Phase 3+)
  ├── shared/
  │   ├── models/          # (Phase 2 — data models)
  │   ├── widgets/         # (Phase 4+ — reusable widgets)
  │   └── utils/           # Helpers
  └── main.dart
  ```
- [ ] Create `.gitignore` at `recipe/` root level (cover Flutter build artifacts, `.env`, `.DS_Store`, etc.)
- [ ] Create `.env.template` with placeholder keys (checked into git)
- [ ] Create `.env` with real Supabase credentials (git-ignored)

### Key decisions
- **Org name**: `com.mbp` (adjust if user prefers different)
- **Folder structure**: Feature-first architecture per claude.md plan
- **Only create folder stubs** — no code in `features/`, `models/`, `theme/` yet (that's Phase 2+)

### Files created
```
recipe/
├── mbp/                          # Flutter project root
│   ├── lib/
│   │   ├── core/
│   │   │   ├── config/
│   │   │   │   └── supabase_config.dart
│   │   │   └── constants/
│   │   ├── features/             # empty, populated in later phases
│   │   ├── shared/
│   │   │   ├── models/           # empty, populated in Phase 2
│   │   │   ├── widgets/          # empty, populated in Phase 4+
│   │   │   └── utils/
│   │   └── main.dart             # Supabase init + placeholder app
│   ├── .env                      # git-ignored, real credentials
│   ├── .env.template             # checked in, placeholder
│   └── pubspec.yaml              # with all Phase 1 dependencies
├── .gitignore                    # at recipe/ root
└── (existing docs, SQL, mvp_50_database/)
```

### Verification
- [ ] `flutter run` launches on iOS simulator with no errors
- [ ] Folder structure matches the tree above
- [ ] `.env` is in `.gitignore`
- [ ] `.env.template` has `SUPABASE_URL=` and `SUPABASE_ANON_KEY=` placeholders

---

## Sub-phase 1B: Add Flutter Dependencies

### Tasks
- [ ] Add these dependencies to `pubspec.yaml`:
  ```yaml
  dependencies:
    flutter:
      sdk: flutter
    supabase_flutter: ^2.12.0     # Supabase client for Flutter
    flutter_riverpod: ^2.6.1      # State management
    go_router: ^14.8.1            # Routing/navigation
    shared_preferences: ^2.3.4    # Local storage (favorites, onboarding flag)
    cached_network_image: ^3.4.1  # Image caching
    flutter_dotenv: ^5.2.1        # Environment variables

  flutter:
    assets:
      - .env
  ```
- [ ] Run `flutter pub get` — verify all resolve
- [ ] Verify no version conflicts

### Notes
- **Version numbers**: Check pub.dev for latest stable at implementation time. The versions above are guides — use latest stable.
- `flutter_svg` listed in claude.md Phase 1 is deferred — add only if SVG assets are needed later.
- `hive` vs `shared_preferences`: Start with `shared_preferences` (simpler for storing a list of favorite IDs). Migrate to Hive only if we need more complex local storage.

### Verification
- [ ] `flutter pub get` succeeds with no errors
- [ ] `flutter run` still works after adding dependencies
- [ ] All packages are importable (smoke test in main.dart)

---

## Sub-phase 1C: Supabase Project Setup

### Tasks
- [ ] Create Supabase project via https://supabase.com/dashboard (manual — user does this)
- [ ] Get project URL and anon key from Supabase dashboard → Settings → API
- [ ] Get **service role key** from Supabase dashboard → Settings → API (for import script only)
- [ ] Run the migration SQL against the Supabase database:
  - Option A: Copy contents of `supabase_migration_v2.sql` into Supabase SQL Editor and execute
  - Option B: Use Supabase CLI: `supabase db push` (if CLI is set up)
- [ ] Verify in Supabase dashboard:
  - 5 tables created: `categories`, `recipes`, `ingredients`, `recipe_ingredients`, `recipe_instructions`
  - 8 categories seeded (check Table Editor → categories)
  - RLS enabled on all tables (check Authentication → Policies)
  - `pg_trgm` extension active (check Database → Extensions)
  - 12 indexes created (check Database → Indexes)

### Key info from schema analysis
- **Tables**: categories (8 seeded rows), recipes, ingredients, recipe_ingredients, recipe_instructions
- **RLS**: All tables have `"Public read"` policy → `SELECT USING (true)` — no auth needed for reads
- **No write policies** → imports must use service role key (bypasses RLS)
- **Extensions**: `pg_trgm` for trigram/typo-tolerant search
- **Trigger**: `recipes_updated_at` auto-updates `updated_at` on recipe changes

### Verification
- [ ] Can query categories from Supabase dashboard SQL Editor: `SELECT * FROM categories ORDER BY sort_order;` returns 8 rows
- [ ] RLS policies visible in Authentication → Policies for all 5 tables
- [ ] `pg_trgm` shows as enabled in Database → Extensions

---

## Sub-phase 1D: Configure Supabase Client in Flutter

### Tasks
- [ ] Populate `.env` file:
  ```
  SUPABASE_URL=https://<project-id>.supabase.co
  SUPABASE_ANON_KEY=eyJ...
  ```
- [ ] Create `lib/core/config/supabase_config.dart`:
  ```dart
  import 'package:flutter_dotenv/flutter_dotenv.dart';
  import 'package:supabase_flutter/supabase_flutter.dart';

  Future<void> initSupabase() async {
    await Supabase.initialize(
      url: dotenv.env['SUPABASE_URL']!,
      anonKey: dotenv.env['SUPABASE_ANON_KEY']!,
    );
  }

  /// Global Supabase client accessor
  SupabaseClient get supabase => Supabase.instance.client;
  ```
- [ ] Update `main.dart`:
  ```dart
  import 'package:flutter/material.dart';
  import 'package:flutter_dotenv/flutter_dotenv.dart';
  import 'core/config/supabase_config.dart';

  Future<void> main() async {
    WidgetsFlutterBinding.ensureInitialized();
    await dotenv.load(fileName: ".env");
    await initSupabase();
    runApp(const MbpApp());
  }

  class MbpApp extends StatelessWidget {
    const MbpApp({super.key});

    @override
    Widget build(BuildContext context) {
      return const MaterialApp(
        title: 'MBP',
        home: Scaffold(
          body: Center(child: Text('MBP - Supabase Connected')),
        ),
      );
    }
  }
  ```

### Verification
- [ ] App launches and shows "MBP - Supabase Connected"
- [ ] Add a temporary test query in main.dart to verify connection:
  ```dart
  final categories = await supabase.from('categories').select();
  debugPrint('Categories loaded: ${categories.length}');
  // Expected: 8
  ```
- [ ] Remove test query after verification

---

## Sub-phase 1E: Reusable Data Import Script (**CRITICAL**)

### Why this matters
The recipe JSON files **will change** — new recipes added, existing ones updated, data quality fixes. The import must be:
1. **Repeatable** — run it again and it updates without duplicates
2. **Idempotent** — running twice produces the same result
3. **Self-contained** — one command to import everything
4. **Ordered** — respects foreign key dependencies

### Architecture: Dart CLI Script

Create a standalone Dart CLI tool at `recipe/tools/import_seed_data.dart` that:
- Uses the `supabase` Dart package (NOT `supabase_flutter` — no Flutter dependency)
- Reads JSON files from `mvp_50_database/`
- Uses **upsert** (not insert) with `onConflict: 'id'` → safe to re-run
- Maps `category_slug` → `category_id` by querying the categories table
- Processes in correct order: ingredients → recipes → recipe_ingredients → instructions
- Supports a `--set-published` flag to set `is_published: true` after import

### File structure
```
recipe/
├── tools/
│   ├── pubspec.yaml              # Dart-only deps (supabase, dotenv)
│   ├── .env                      # service role key (git-ignored)
│   ├── .env.template             # placeholder (checked in)
│   └── bin/
│       └── import_seed_data.dart # Main import script
```

### Tasks
- [ ] Create `tools/` directory with its own `pubspec.yaml`:
  ```yaml
  name: mbp_tools
  description: CLI tools for MBP recipe data management
  environment:
    sdk: '>=3.0.0 <4.0.0'
  dependencies:
    supabase: ^2.4.0          # Dart-only Supabase client (no Flutter)
    dotenv: ^4.2.0            # Dart dotenv (not flutter_dotenv)
  ```
- [ ] Create `tools/.env` with service role key:
  ```
  SUPABASE_URL=https://<project-id>.supabase.co
  SUPABASE_SERVICE_ROLE_KEY=eyJ...
  ```
- [ ] Create `tools/.env.template` (checked into git):
  ```
  SUPABASE_URL=
  SUPABASE_SERVICE_ROLE_KEY=
  ```
- [ ] Implement `tools/bin/import_seed_data.dart` with this logic:

#### Import script logic (pseudocode)
```
1. Load .env (SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY)
2. Initialize Supabase client with service role key
3. Read category mappings:
   - Query `categories` table → build Map<String, String> (slug → UUID)
4. Import ingredients:
   - Read mvp_50_ingredients.json
   - For each: extract {id, name_uz, group_name} (skip non-DB fields)
   - Upsert into `ingredients` table with onConflict: 'id'
   - Print: "Imported N ingredients"
5. Import recipes:
   - Read mvp_50_recipes.json
   - For each: map category_slug → category_id using the map from step 3
   - Extract only DB columns (skip category_slug, non-DB Cyrillic fields)
   - Upsert into `recipes` table with onConflict: 'id'
   - Print: "Imported N recipes"
6. Import recipe_ingredients:
   - Read mvp_50_recipe_ingredients.json
   - For each: extract DB columns (skip ingredient_canonical_name)
   - Upsert into `recipe_ingredients` with onConflict: 'id'
   - Print: "Imported N recipe-ingredient links"
7. Import instructions:
   - Read mvp_50_instructions.json
   - For each: extract {id, recipe_id, step_number, text_uz, image_url, timer_seconds}
   - Upsert into `recipe_instructions` with onConflict: 'id'
   - Print: "Imported N instructions"
8. If --set-published flag:
   - UPDATE recipes SET is_published = true WHERE is_published = false
   - Print: "Set N recipes to published"
9. Print summary: total counts per table
```

#### Key implementation details
- **Upsert with `onConflict: 'id'`** → if ID exists, update all fields; if new, insert. This is what makes it re-runnable.
- **Batch size**: Process in chunks of 100 rows (Supabase has payload limits)
- **Category mapping**: Query once, build a `Map<String, String>`, use for all recipe inserts
- **Field filtering**: JSON files have extra fields not in DB (e.g., `name_uz_cyr`, `title_ru`, `ingredient_canonical_name`) — strip these before insert
- **Service role key**: Required because RLS has no write policies. NEVER expose this key in the Flutter app.
- **Error handling**: Wrap each table import in try/catch, report which table failed and on which record

#### Fields to extract per table

**ingredients** (from mvp_50_ingredients.json):
| JSON field | DB column | Include? |
|-----------|-----------|----------|
| id | id | Yes |
| name_uz | name_uz | Yes |
| name_uz_cyr | — | No (not in DB) |
| name_ru | — | No (not in DB) |
| group_name | group_name | Yes |

**recipes** (from mvp_50_recipes.json):
| JSON field | DB column | Include? |
|-----------|-----------|----------|
| id | id | Yes |
| title_uz | title_uz | Yes |
| title_uz_cyr | title_uz_cyr | Yes (column exists in DB) |
| title_ru | title_ru | Yes (column exists in DB) |
| slug | slug | Yes |
| category_slug | category_id | Transform: slug → UUID via map |
| cuisine | cuisine | Yes |
| halal_status | halal_status | Yes |
| image_url | image_url | Yes |
| prep_time_min | prep_time_min | Yes |
| cook_time_min | cook_time_min | Yes |
| total_time_min | total_time_min | Yes |
| servings | servings | Yes |
| difficulty | difficulty | Yes |
| description_uz | description_uz | Yes |
| description_uz_cyr | description_uz_cyr | Yes (column exists in DB) |
| description_ru | description_ru | Yes (column exists in DB) |
| is_published | is_published | Yes |
| source | source | Yes |
| source_url | source_url | Yes |

**recipe_ingredients** (from mvp_50_recipe_ingredients.json):
| JSON field | DB column | Include? |
|-----------|-----------|----------|
| id | id | Yes |
| recipe_id | recipe_id | Yes |
| ingredient_canonical_name | — | No (not in DB) |
| ingredient_id | ingredient_id | Yes |
| group_key | group_key | Yes |
| amount | amount | Yes |
| unit | unit | Yes |
| display_name_uz | display_name_uz | Yes |
| note_uz | note_uz | Yes |
| sort_order | sort_order | Yes |
| is_optional | is_optional | Yes |

**recipe_instructions** (from mvp_50_instructions.json):
| JSON field | DB column | Include? |
|-----------|-----------|----------|
| id | id | Yes |
| recipe_id | recipe_id | Yes |
| step_number | step_number | Yes |
| text_uz | text_uz | Yes |
| text_uz_cyr | text_uz_cyr | Yes (column exists in DB) |
| text_ru | text_ru | Yes (column exists in DB) |
| image_url | image_url | Yes |
| timer_seconds | timer_seconds | Yes |

### How to run
```bash
cd recipe/tools
dart pub get
dart run bin/import_seed_data.dart
# or with publish flag:
dart run bin/import_seed_data.dart --set-published
```

### When JSON files change
1. Update/replace the JSON files in `mvp_50_database/`
2. Run `dart run bin/import_seed_data.dart` again
3. Existing records update (via upsert), new records insert, nothing duplicates

### Verification
- [ ] `dart pub get` in `tools/` succeeds
- [ ] `dart run bin/import_seed_data.dart` completes without errors
- [ ] Check Supabase dashboard:
  - `ingredients` table: 288 rows
  - `recipes` table: 48 rows
  - `recipe_ingredients` table: 545 rows
  - `recipe_instructions` table: 304 rows
- [ ] Run import script again (idempotency test) — row counts unchanged
- [ ] Run with `--set-published` — verify recipes now have `is_published = true`

### Anti-pattern guards
- Do NOT use the anon key for imports — it can't write (no INSERT RLS policy)
- Do NOT hardcode Supabase credentials — use `.env` file
- Do NOT use `insert()` — use `upsert()` with `onConflict: 'id'` for idempotency
- Do NOT import recipe_ingredients before both recipes AND ingredients exist
- Do NOT commit `.env` files with real keys — only `.env.template`
- Do NOT put the import script inside the Flutter project — it's a separate Dart CLI tool

---

## Sub-phase 1F: Smoke Test — Full Connection Verification

### Tasks
- [ ] In the Flutter app (running on simulator), verify Supabase reads work:
  1. Fetch all categories → expect 8
  2. Fetch all published recipes → expect 48 (after `--set-published`)
  3. Fetch one recipe with ingredients → verify join works
  4. Search for "palov" using trigram → verify results return
- [ ] Remove all test code after verification (keep it clean for Phase 2)

### Verification
- [ ] All 4 queries return expected data
- [ ] No auth errors (anon key works for reads)
- [ ] Trigram search returns typo-tolerant results
- [ ] App runs without crashes on both iOS and Android simulators

---

## Execution Order Summary

| Step | Sub-phase | Depends on | Deliverable |
|------|-----------|-----------|-------------|
| 1 | 1A | Nothing | Flutter project with folder structure |
| 2 | 1B | 1A | Dependencies installed |
| 3 | 1C | Nothing (parallel with 1A-1B) | Supabase project with schema |
| 4 | 1D | 1A + 1B + 1C | Flutter ↔ Supabase connection |
| 5 | 1E | 1C | Reusable import script + data loaded |
| 6 | 1F | 1D + 1E | Full smoke test passed |

**Parallelizable**: 1A+1B (Flutter setup) and 1C (Supabase setup) can happen simultaneously.

---

## Data Quality Notes (from mvp_50_database/README.md)

These issues exist in the current data but do NOT block Phase 1:
- ~23 recipes missing `image_url` (null) — placeholder needed in UI (Phase 4+)
- All `description_uz` fields are null — can be added later
- ~15-20 recipes have user comments instead of real instructions — manual fix needed
- `prep_time_min` and `cook_time_min` mostly null (only `total_time_min` populated for some)
- Only 4 of 8 categories have recipes (asosiy_taomlar: 32, shirinliklar: 14, ichimliklar: 1, sho_rvalar: 1)

---

## Anti-pattern Guards (Phase 1 overall)

- Do NOT set up Supabase Auth — MVP has no user accounts
- Do NOT use realtime features — not needed
- Do NOT create custom API endpoints (Edge Functions) — use direct table queries
- Do NOT create a dark mode theme — single theme only (Phase 2)
- Do NOT import data manually via Supabase dashboard — use the script
- Do NOT store service role key in the Flutter app — it's for the import tool only
