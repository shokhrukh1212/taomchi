import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/repositories/repositories.dart';
import '../config/supabase_config.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(supabase);
});

final recipeRepositoryProvider = Provider<RecipeRepository>((ref) {
  return RecipeRepository(supabase);
});

final ingredientRepositoryProvider = Provider<IngredientRepository>((ref) {
  return IngredientRepository(supabase);
});
