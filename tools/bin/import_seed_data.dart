import 'dart:convert';
import 'dart:io';

import 'package:dotenv/dotenv.dart';
import 'package:supabase/supabase.dart';

/// Reusable import script for MBP recipe seed data.
///
/// Reads JSON files from ../mvp_50_database/ and upserts them into Supabase.
/// Safe to re-run: uses upsert with onConflict='id' so existing records
/// are updated and new records are inserted without duplicates.
///
/// Usage:
///   dart run bin/import_seed_data.dart
///   dart run bin/import_seed_data.dart --set-published
///   dart run bin/import_seed_data.dart --clear  (deletes all data first)
Future<void> main(List<String> args) async {
  final setPublished = args.contains('--set-published');
  final clearFirst = args.contains('--clear');

  // Load environment variables
  final env = DotEnv(includePlatformEnvironment: true)..load(['.env']);
  final supabaseUrl = env['SUPABASE_URL'];
  final serviceRoleKey = env['SUPABASE_SERVICE_ROLE_KEY'];

  if (supabaseUrl == null || supabaseUrl.isEmpty) {
    stderr.writeln('Error: SUPABASE_URL not set in .env');
    exit(1);
  }
  if (serviceRoleKey == null || serviceRoleKey.isEmpty) {
    stderr.writeln('Error: SUPABASE_SERVICE_ROLE_KEY not set in .env');
    stderr.writeln('Get it from: Supabase Dashboard -> Settings -> API -> service_role key');
    exit(1);
  }

  // Initialize Supabase client with service role key (bypasses RLS)
  final supabase = SupabaseClient(supabaseUrl, serviceRoleKey);

  final dataDir = _resolveDataDir();
  print('Data directory: $dataDir');
  print('---');

  try {
    // Step 0: Optionally clear existing data
    if (clearFirst) {
      await _clearAllData(supabase);
    }

    // Step 1: Build category slug → UUID mapping
    final categoryMap = await _buildCategoryMap(supabase);

    // Step 2: Import ingredients (no FK dependencies)
    final ingredientCount = await _importIngredients(supabase, dataDir);

    // Step 3: Import recipes (depends on categories)
    final recipeCount = await _importRecipes(supabase, dataDir, categoryMap);

    // Step 4: Import recipe_ingredients (depends on recipes + ingredients)
    final riCount = await _importRecipeIngredients(supabase, dataDir);

    // Step 5: Import instructions (depends on recipes)
    final instructionCount = await _importInstructions(supabase, dataDir);

    // Step 6: Optionally set all recipes to published
    if (setPublished) {
      await _setAllPublished(supabase);
    }

    // Summary
    print('');
    print('=== Import Complete ===');
    print('  Ingredients:         $ingredientCount');
    print('  Recipes:             $recipeCount');
    print('  Recipe-Ingredients:  $riCount');
    print('  Instructions:        $instructionCount');
    if (setPublished) {
      print('  All recipes set to is_published = true');
    }
  } catch (e, stack) {
    stderr.writeln('Import failed: $e');
    stderr.writeln(stack);
    exit(1);
  } finally {
    supabase.dispose();
  }
}

/// Resolves the path to mvp_50_database/ relative to the tools/ directory.
String _resolveDataDir() {
  // Script runs from tools/, data is at ../mvp_50_database/
  final scriptDir = Directory.current.path;
  final dataDir = '$scriptDir/../mvp_50_database';
  final resolved = Directory(dataDir);
  if (!resolved.existsSync()) {
    stderr.writeln('Error: Data directory not found at ${resolved.absolute.path}');
    stderr.writeln('Make sure you run this script from the tools/ directory.');
    exit(1);
  }
  return resolved.absolute.path;
}

/// Reads and parses a JSON file, returning a List of Map objects.
List<Map<String, dynamic>> _readJsonFile(String dataDir, String filename) {
  final file = File('$dataDir/$filename');
  if (!file.existsSync()) {
    stderr.writeln('Error: File not found: ${file.path}');
    exit(1);
  }
  final content = file.readAsStringSync();
  final parsed = jsonDecode(content) as List<dynamic>;
  return parsed.cast<Map<String, dynamic>>();
}

/// Queries the categories table and builds a slug → UUID map.
Future<Map<String, String>> _buildCategoryMap(SupabaseClient supabase) async {
  print('Loading category mappings...');
  final categories = await supabase.from('categories').select('id, slug');
  final map = <String, String>{};
  for (final cat in categories) {
    map[cat['slug'] as String] = cat['id'] as String;
  }
  print('  Found ${map.length} categories: ${map.keys.join(', ')}');
  return map;
}

/// Imports ingredients from mvp_50_ingredients.json.
/// Extracts only DB-relevant fields: id, name_uz, group_name.
Future<int> _importIngredients(
  SupabaseClient supabase,
  String dataDir,
) async {
  print('Importing ingredients...');
  final items = _readJsonFile(dataDir, 'mvp_50_ingredients.json');

  final rows = items.map((item) => {
    'id': item['id'],
    'name_uz': item['name_uz'],
    'group_name': item['group_name'],
  }).toList();

  await _upsertBatch(supabase, 'ingredients', rows, 'id');
  print('  Imported ${rows.length} ingredients');
  return rows.length;
}

/// Imports recipes from mvp_50_recipes.json.
/// Maps category_slug → category_id using the provided map.
Future<int> _importRecipes(
  SupabaseClient supabase,
  String dataDir,
  Map<String, String> categoryMap,
) async {
  print('Importing recipes...');
  final items = _readJsonFile(dataDir, 'mvp_50_recipes.json');

  final rows = <Map<String, dynamic>>[];
  final unmappedCategories = <String>{};

  for (final item in items) {
    final categorySlug = item['category_slug'] as String?;
    final categoryId = categorySlug != null ? categoryMap[categorySlug] : null;

    if (categorySlug != null && categoryId == null) {
      unmappedCategories.add(categorySlug);
    }

    // Normalize halal_status: DB CHECK allows only
    // 'halal', 'haram', 'mushbooh', 'unknown'.
    // JSON data may contain 'approved_manual' → map to 'halal'.
    final rawHalalStatus = item['halal_status'] as String?;
    final halalStatus = switch (rawHalalStatus) {
      'approved_manual' => 'halal',
      String s when ['halal', 'haram', 'mushbooh', 'unknown'].contains(s) => s,
      _ => 'unknown',
    };

    rows.add({
      'id': item['id'],
      'title_uz': item['title_uz'],
      'title_uz_cyr': item['title_uz_cyr'],
      'title_ru': item['title_ru'],
      'slug': item['slug'],
      'category_id': categoryId,
      'cuisine': item['cuisine'],
      'halal_status': halalStatus,
      'image_url': item['image_url'],
      'prep_time_min': item['prep_time_min'],
      'cook_time_min': item['cook_time_min'],
      'total_time_min': item['total_time_min'],
      'servings': item['servings'],
      'difficulty': item['difficulty'],
      'description_uz': item['description_uz'],
      'description_uz_cyr': item['description_uz_cyr'],
      'description_ru': item['description_ru'],
      'is_published': item['is_published'],
      'source': item['source'],
      'source_url': item['source_url'],
    });
  }

  if (unmappedCategories.isNotEmpty) {
    stderr.writeln(
      '  Warning: Unknown category slugs: ${unmappedCategories.join(', ')}',
    );
    stderr.writeln('  These recipes will have category_id = null');
  }

  await _upsertBatch(supabase, 'recipes', rows, 'id');
  print('  Imported ${rows.length} recipes');
  return rows.length;
}

/// Imports recipe-ingredient junction records from mvp_50_recipe_ingredients.json.
/// Strips ingredient_canonical_name (not a DB column).
Future<int> _importRecipeIngredients(
  SupabaseClient supabase,
  String dataDir,
) async {
  print('Importing recipe-ingredients...');
  final items = _readJsonFile(dataDir, 'mvp_50_recipe_ingredients.json');

  final rows = items.map((item) => {
    'id': item['id'],
    'recipe_id': item['recipe_id'],
    'ingredient_id': item['ingredient_id'],
    'group_key': item['group_key'],
    'amount': item['amount'],
    'unit': item['unit'],
    'display_name_uz': item['display_name_uz'],
    'note_uz': item['note_uz'],
    'sort_order': item['sort_order'],
    'is_optional': item['is_optional'],
  }).toList();

  await _upsertBatch(supabase, 'recipe_ingredients', rows, 'id');
  print('  Imported ${rows.length} recipe-ingredient links');
  return rows.length;
}

/// Imports instructions from mvp_50_instructions.json.
/// Strips text_uz_cyr and text_ru (not needed for MVP, but kept if DB has them).
Future<int> _importInstructions(
  SupabaseClient supabase,
  String dataDir,
) async {
  print('Importing instructions...');
  final items = _readJsonFile(dataDir, 'mvp_50_instructions.json');

  final rows = items.map((item) => {
    'id': item['id'],
    'recipe_id': item['recipe_id'],
    'step_number': item['step_number'],
    'text_uz': item['text_uz'],
    'text_uz_cyr': item['text_uz_cyr'],
    'text_ru': item['text_ru'],
    'image_url': item['image_url'],
    'timer_seconds': item['timer_seconds'],
  }).toList();

  await _upsertBatch(supabase, 'recipe_instructions', rows, 'id');
  print('  Imported ${rows.length} instructions');
  return rows.length;
}

/// Sets all recipes to is_published = true.
Future<void> _setAllPublished(SupabaseClient supabase) async {
  print('Setting all recipes to published...');
  final updated = await supabase
      .from('recipes')
      .update({'is_published': true})
      .eq('is_published', false)
      .select('id');
  print('  Updated ${updated.length} recipes to published');
}

/// Clears all data from tables in reverse FK order.
Future<void> _clearAllData(SupabaseClient supabase) async {
  print('Clearing existing data...');
  // Delete in reverse FK order to avoid constraint violations.
  // Categories are seeded by migration — don't delete those.
  await supabase.from('recipe_instructions').delete().neq('id', '');
  print('  Cleared recipe_instructions');
  await supabase.from('recipe_ingredients').delete().neq('id', '');
  print('  Cleared recipe_ingredients');
  await supabase.from('recipes').delete().neq('id', '');
  print('  Cleared recipes');
  await supabase.from('ingredients').delete().neq('id', '');
  print('  Cleared ingredients');
  print('  (categories kept — seeded by migration)');
}

/// Upserts rows into a table in batches of [batchSize].
/// Uses onConflict to make it idempotent.
Future<void> _upsertBatch(
  SupabaseClient supabase,
  String table,
  List<Map<String, dynamic>> rows,
  String conflictColumn, {
  int batchSize = 100,
}) async {
  for (var i = 0; i < rows.length; i += batchSize) {
    final end = (i + batchSize > rows.length) ? rows.length : i + batchSize;
    final batch = rows.sublist(i, end);
    await supabase.from(table).upsert(batch, onConflict: conflictColumn);
  }
}
