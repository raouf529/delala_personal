class Chat {
  final dynamic chatId; // Can be int (local DB) or String (Firestore)
  final int? productId;
  final int? buyerId;
  final int? sellerId;
  final String? createdAt;
  final String? updatedAt;

  Chat({
    this.chatId,
    this.productId,
    this.buyerId,
    this.sellerId,
    this.createdAt,
    this.updatedAt,
  });

  factory Chat.fromMap(Map<String, dynamic> json) => Chat(
        chatId: json['chat_id'] ?? json['id'],
        productId: json['product_id'] is int ? json['product_id'] : int.tryParse(json['product_id']?.toString() ?? ''),
        buyerId: json['buyer_id'] is int ? json['buyer_id'] : int.tryParse(json['buyer_id']?.toString() ?? '0'),
        sellerId: json['seller_id'] is int ? json['seller_id'] : int.tryParse(json['seller_id']?.toString() ?? '0'),
        createdAt: json['created_at'],
        updatedAt: json['updated_at'],
      );

  // For Firestore API response
  factory Chat.fromFirestore(Map<String, dynamic> json) => Chat(
        chatId: json['id'],
        productId: json['product_id'] is int ? json['product_id'] : int.tryParse(json['product_id']?.toString() ?? ''),
        buyerId: json['buyer_id'] is int ? json['buyer_id'] : int.tryParse(json['buyer_id']?.toString() ?? '0'),
        sellerId: json['seller_id'] is int ? json['seller_id'] : int.tryParse(json['seller_id']?.toString() ?? '0'),
        createdAt: json['created_at'],
        updatedAt: json['updated_at'],
      );

  Map<String, dynamic> toMap() => {
        if (chatId != null) 'chat_id': chatId,
        if (productId != null) 'product_id': productId,
        'buyer_id': buyerId,
        'seller_id': sellerId,
        'created_at': createdAt,
        if (updatedAt != null) 'updated_at': updatedAt,
      };

  Map<String, dynamic> toJson() => {
        if (chatId != null) 'id': chatId,
        if (productId != null) 'product_id': productId,
        'buyer_id': buyerId,
        'seller_id': sellerId,
        'created_at': createdAt,
        if (updatedAt != null) 'updated_at': updatedAt,
      };
}
