import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/matched_recipe.dart';
import '../models/recipe.dart';

class RecipeRepository {
  RecipeRepository(this._client);
  final SupabaseClient _client;

  /// Recipes for a category, newest first.
  Future<List<Recipe>> getByCategory(
    String categoryId, {
    int limit = 10,
  }) async {
    final data = await _client
        .from('recipes')
        .select()
        .eq('category_id', categoryId)
        .eq('is_published', true)
        .order('created_at', ascending: false)
        .limit(limit);
    return data.map((json) => Recipe.fromJson(json)).toList();
  }

  /// Trigram search on title_uz via RPC.
  Future<List<Recipe>> search(String query, {int limit = 20}) async {
    final data =
        await _client.rpc(
              'search_recipes',
              params: {'search_query': query, 'result_limit': limit},
            )
            as List<dynamic>;
    return data
        .map((json) => Recipe.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Single recipe with joined ingredients and instructions.
  Future<Recipe> getById(String id) async {
    final data = await _client
        .from('recipes')
        .select(
          '*, recipe_ingredients(*, ingredients(name_uz)), recipe_instructions(*)',
        )
        .eq('id', id)
        .single();
    return Recipe.fromJson(data);
  }

  /// Ingredient matching via RPC — returns recipes ranked by match %.
  Future<List<MatchedRecipe>> getByIngredients(
    List<String> ingredientIds,
  ) async {
    final data =
        await _client.rpc(
              'match_recipes_by_ingredients',
              params: {'ingredient_ids': ingredientIds},
            )
            as List<dynamic>;
    return data
        .map((json) => MatchedRecipe.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// Fetch multiple recipes by their IDs (for favorites).
  Future<List<Recipe>> getByIds(List<String> ids) async {
    if (ids.isEmpty) return [];
    final data = await _client.from('recipes').select().inFilter('id', ids);
    return data.map((json) => Recipe.fromJson(json)).toList();
  }
}
