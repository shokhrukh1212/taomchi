class RecipeInstruction {
  final String id;
  final String recipeId;
  final int stepNumber;
  final String textUz;
  final String? imageUrl;
  final int? timerSeconds;

  const RecipeInstruction({
    required this.id,
    required this.recipeId,
    required this.stepNumber,
    required this.textUz,
    this.imageUrl,
    this.timerSeconds,
  });

  factory RecipeInstruction.fromJson(Map<String, dynamic> json) =>
      RecipeInstruction(
        id: json['id'] as String,
        recipeId: json['recipe_id'] as String,
        stepNumber: json['step_number'] as int,
        textUz: json['text_uz'] as String,
        imageUrl: json['image_url'] as String?,
        timerSeconds: json['timer_seconds'] as int?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'recipe_id': recipeId,
        'step_number': stepNumber,
        'text_uz': textUz,
        'image_url': imageUrl,
        'timer_seconds': timerSeconds,
      };
}
