class Ingredient {
  final String id;
  final String nameUz;
  final String? groupName;

  const Ingredient({
    required this.id,
    required this.nameUz,
    this.groupName,
  });

  factory Ingredient.fromJson(Map<String, dynamic> json) => Ingredient(
        id: json['id'] as String,
        nameUz: json['name_uz'] as String,
        groupName: json['group_name'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name_uz': nameUz,
        'group_name': groupName,
      };
}
