class Category {
  final String id;
  final String slug;
  final String nameUz;
  final int sortOrder;

  const Category({
    required this.id,
    required this.slug,
    required this.nameUz,
    required this.sortOrder,
  });

  factory Category.fromJson(Map<String, dynamic> json) => Category(
        id: json['id'] as String,
        slug: json['slug'] as String,
        nameUz: json['name_uz'] as String,
        sortOrder: json['sort_order'] as int? ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'slug': slug,
        'name_uz': nameUz,
        'sort_order': sortOrder,
      };
}
