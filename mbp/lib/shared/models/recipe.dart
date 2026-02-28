import 'recipe_ingredient.dart';
import 'recipe_instruction.dart';

class Recipe {
  final String id;
  final String titleUz;
  final String slug;
  final String? categoryId;
  final String cuisine;
  final String halalStatus;
  final String? imageUrl;
  final int? prepTimeMin;
  final int? cookTimeMin;
  final int? totalTimeMin;
  final int? servings;
  final String difficulty;
  final String? descriptionUz;
  final bool isPublished;
  final List<RecipeIngredient>? ingredients;
  final List<RecipeInstruction>? instructions;

  const Recipe({
    required this.id,
    required this.titleUz,
    required this.slug,
    this.categoryId,
    required this.cuisine,
    required this.halalStatus,
    this.imageUrl,
    this.prepTimeMin,
    this.cookTimeMin,
    this.totalTimeMin,
    this.servings,
    required this.difficulty,
    this.descriptionUz,
    required this.isPublished,
    this.ingredients,
    this.instructions,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) {
    final rawIngredients = json['recipe_ingredients'] as List<dynamic>?;
    final rawInstructions = json['recipe_instructions'] as List<dynamic>?;

    return Recipe(
      id: json['id'] as String,
      titleUz: json['title_uz'] as String,
      slug: json['slug'] as String,
      categoryId: json['category_id'] as String?,
      cuisine: json['cuisine'] as String? ?? 'Uzbek',
      halalStatus: json['halal_status'] as String? ?? 'halal',
      imageUrl: json['image_url'] as String?,
      prepTimeMin: json['prep_time_min'] as int?,
      cookTimeMin: json['cook_time_min'] as int?,
      totalTimeMin: json['total_time_min'] as int?,
      servings: json['servings'] as int?,
      difficulty: json['difficulty'] as String? ?? 'oson',
      descriptionUz: json['description_uz'] as String?,
      isPublished: json['is_published'] as bool? ?? true,
      ingredients: rawIngredients
          ?.map((e) => RecipeIngredient.fromJson(e as Map<String, dynamic>))
          .toList(),
      instructions: rawInstructions
          ?.map((e) => RecipeInstruction.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title_uz': titleUz,
        'slug': slug,
        'category_id': categoryId,
        'cuisine': cuisine,
        'halal_status': halalStatus,
        'image_url': imageUrl,
        'prep_time_min': prepTimeMin,
        'cook_time_min': cookTimeMin,
        'total_time_min': totalTimeMin,
        'servings': servings,
        'difficulty': difficulty,
        'description_uz': descriptionUz,
        'is_published': isPublished,
      };
}
