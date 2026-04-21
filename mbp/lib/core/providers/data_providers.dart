import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/models/models.dart';
import 'repository_providers.dart';

/// All categories, sorted by sort_order.
final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  return ref.watch(categoryRepositoryProvider).getAll();
});

/// Recipes for a specific category.
final recipesByCategoryProvider = FutureProvider.family<List<Recipe>, String>((
  ref,
  categoryId,
) async {
  return ref.watch(recipeRepositoryProvider).getByCategory(categoryId);
});

/// Single recipe with full detail (ingredients + instructions).
final recipeDetailProvider = FutureProvider.family<Recipe, String>((
  ref,
  recipeId,
) async {
  return ref.watch(recipeRepositoryProvider).getById(recipeId);
});
