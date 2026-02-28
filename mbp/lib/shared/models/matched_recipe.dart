class MatchedRecipe {
  final String id;
  final String titleUz;
  final String slug;
  final String? categoryId;
  final String? imageUrl;
  final int? totalTimeMin;
  final String difficulty;
  final int totalIngredients;
  final int matchedCount;
  final int matchPercent;

  const MatchedRecipe({
    required this.id,
    required this.titleUz,
    required this.slug,
    this.categoryId,
    this.imageUrl,
    this.totalTimeMin,
    required this.difficulty,
    required this.totalIngredients,
    required this.matchedCount,
    required this.matchPercent,
  });

  factory MatchedRecipe.fromJson(Map<String, dynamic> json) => MatchedRecipe(
        id: json['id'] as String,
        titleUz: json['title_uz'] as String,
        slug: json['slug'] as String,
        categoryId: json['category_id'] as String?,
        imageUrl: json['image_url'] as String?,
        totalTimeMin: json['total_time_min'] as int?,
        difficulty: json['difficulty'] as String? ?? 'oson',
        totalIngredients: (json['total_ingredients'] as num).toInt(),
        matchedCount: (json['matched_count'] as num).toInt(),
        matchPercent: (json['match_percent'] as num).toInt(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title_uz': titleUz,
        'slug': slug,
        'category_id': categoryId,
        'image_url': imageUrl,
        'total_time_min': totalTimeMin,
        'difficulty': difficulty,
        'total_ingredients': totalIngredients,
        'matched_count': matchedCount,
        'match_percent': matchPercent,
      };
}
