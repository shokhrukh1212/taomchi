import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/category.dart';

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
