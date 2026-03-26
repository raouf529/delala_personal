class Favorite {
  final int userId;
  final String? productId;
  final String? createdAt;

  Favorite({
    required this.userId,
    required this.productId,
    this.createdAt,
  });

  factory Favorite.fromMap(Map<String, dynamic> json) => Favorite(
        userId: json['user_id'],
        productId: json['product_id'],
        createdAt: json['created_at'],
      );

  Map<String, dynamic> toMap() => {
        'user_id': userId,
        'product_id': productId,
        'created_at': createdAt,
      };
}
