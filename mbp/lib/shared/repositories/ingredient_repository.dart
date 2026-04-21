import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/ingredient.dart';

class IngredientRepository {
  IngredientRepository(this._client);
  final SupabaseClient _client;

  /// Trigram autocomplete search on name_uz via RPC.
  Future<List<Ingredient>> search(String query, {int limit = 10}) async {
    final data =
        await _client.rpc(
              'search_ingredients',
              params: {'search_query': query, 'result_limit': limit},
            )
            as List<dynamic>;
    return data
        .map((json) => Ingredient.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  /// All ingredients, alphabetically by name_uz.
  Future<List<Ingredient>> getAll() async {
    final data = await _client.from('ingredients').select().order('name_uz');
    return data.map((json) => Ingredient.fromJson(json)).toList();
  }
}
