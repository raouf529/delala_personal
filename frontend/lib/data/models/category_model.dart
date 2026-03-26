class Category {
  final int? categoryId;
  final String categoryName;

  Category({this.categoryId, required this.categoryName});

  factory Category.fromMap(Map<String, dynamic> json) => Category(
        categoryId: json['category_id'] as int?,
        categoryName: json['category_name'],
      );

  Map<String, dynamic> toMap() => {
        if (categoryId != null) 'category_id': categoryId,
        'category_name': categoryName,
      };
}
