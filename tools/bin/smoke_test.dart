import 'package:dotenv/dotenv.dart';
import 'package:supabase/supabase.dart';

/// Smoke test: verifies Supabase connection and data integrity.
/// Run from tools/ directory: dart run bin/smoke_test.dart
Future<void> main() async {
  final env = DotEnv(includePlatformEnvironment: true)..load(['.env']);
  final supabaseUrl = env['SUPABASE_URL']!;
  // Use service role key for full access, but anon key would work for reads too
  final key = env['SUPABASE_SERVICE_ROLE_KEY']!;

  final supabase = SupabaseClient(supabaseUrl, key);
  var passed = 0;
  var failed = 0;

  Future<void> test(String name, Future<bool> Function() check) async {
    try {
      final result = await check();
      if (result) {
        print('  PASS: $name');
        passed++;
      } else {
        print('  FAIL: $name');
        failed++;
      }
    } catch (e) {
      print('  FAIL: $name — $e');
      failed++;
    }
  }

  print('=== Supabase Smoke Test ===\n');

  // Test 1: Categories
  await test('8 categories loaded', () async {
    final data = await supabase.from('categories').select();
    print('       Found ${data.length} categories');
    return data.length == 8;
  });

  // Test 2: Recipes
  await test('48 recipes loaded', () async {
    final data = await supabase.from('recipes').select('id');
    print('       Found ${data.length} recipes');
    return data.length == 48;
  });

  // Test 3: Recipes are published
  await test('All recipes are published', () async {
    final unpublished = await supabase
        .from('recipes')
        .select('id')
        .eq('is_published', false);
    print('       Unpublished: ${unpublished.length}');
    return unpublished.isEmpty;
  });

  // Test 4: Ingredients
  await test('288 ingredients loaded', () async {
    final data = await supabase.from('ingredients').select('id');
    print('       Found ${data.length} ingredients');
    return data.length == 288;
  });

  // Test 5: Recipe-ingredients
  await test('545 recipe-ingredient links loaded', () async {
    final data = await supabase.from('recipe_ingredients').select('id');
    print('       Found ${data.length} links');
    return data.length == 545;
  });

  // Test 6: Instructions
  await test('304 instructions loaded', () async {
    final data = await supabase.from('recipe_instructions').select('id');
    print('       Found ${data.length} instructions');
    return data.length == 304;
  });

  // Test 7: Category mapping works (recipe has valid category_id)
  await test('Recipes have valid category references', () async {
    final orphans = await supabase
        .from('recipes')
        .select('id, category_id')
        .filter('category_id', 'is', 'null');
    print('       Recipes without category: ${orphans.length}');
    return orphans.isEmpty;
  });

  // Test 8: Recipe with joined data
  await test('Recipe detail join works (ingredients + instructions)', () async {
    final recipe = await supabase
        .from('recipes')
        .select('title_uz, recipe_ingredients(id), recipe_instructions(id)')
        .limit(1)
        .single();
    final title = recipe['title_uz'];
    final ingCount = (recipe['recipe_ingredients'] as List).length;
    final stepCount = (recipe['recipe_instructions'] as List).length;
    print('       "$title" — $ingCount ingredients, $stepCount steps');
    return ingCount > 0 && stepCount > 0;
  });

  // Test 9: Trigram search
  await test('Trigram search for "palov" returns results', () async {
    final data = await supabase
        .from('recipes')
        .select('title_uz')
        .textSearch('title_uz', 'palov');
    print('       Found ${data.length} results for "palov"');
    return data.isNotEmpty;
  });

  // Test 10: Ingredient autocomplete
  await test('Ingredient search for "piyoz" returns results', () async {
    final data = await supabase
        .from('ingredients')
        .select('name_uz')
        .textSearch('name_uz', 'piyoz');
    print('       Found ${data.length} results for "piyoz"');
    return data.isNotEmpty;
  });

  print('\n=== Results: $passed passed, $failed failed ===');
  supabase.dispose();
}
