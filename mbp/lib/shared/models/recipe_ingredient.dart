class RecipeIngredient {
  final String id;
  final String recipeId;
  final String ingredientId;
  final String? groupKey;
  final double? amount;
  final String? unit;
  final String? displayNameUz;
  final String? noteUz;
  final int sortOrder;
  final bool isOptional;

  const RecipeIngredient({
    required this.id,
    required this.recipeId,
    required this.ingredientId,
    this.groupKey,
    this.amount,
    this.unit,
    this.displayNameUz,
    this.noteUz,
    required this.sortOrder,
    required this.isOptional,
  });

  factory RecipeIngredient.fromJson(Map<String, dynamic> json) =>
      RecipeIngredient(
        id: json['id'] as String,
        recipeId: json['recipe_id'] as String,
        ingredientId: json['ingredient_id'] as String,
        groupKey: json['group_key'] as String?,
        amount: (json['amount'] as num?)?.toDouble(),
        unit: json['unit'] as String?,
        displayNameUz: json['display_name_uz'] as String?,
        noteUz: json['note_uz'] as String?,
        sortOrder: json['sort_order'] as int? ?? 0,
        isOptional: json['is_optional'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'recipe_id': recipeId,
        'ingredient_id': ingredientId,
        'group_key': groupKey,
        'amount': amount,
        'unit': unit,
        'display_name_uz': displayNameUz,
        'note_uz': noteUz,
        'sort_order': sortOrder,
        'is_optional': isOptional,
      };
}
