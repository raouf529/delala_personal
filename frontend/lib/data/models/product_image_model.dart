class ProductImage {
  final int? imageId;
  final int? productId;
  final String imagePath;
  final String? uploadedAt;

  ProductImage({
    this.imageId,
    this.productId,
    required this.imagePath,
    this.uploadedAt,
  });

  factory ProductImage.fromMap(Map<String, dynamic> json) => ProductImage(
        imageId: json['image_id'] as int?,
        productId: json['product_id'],
        imagePath: json['image_path'],
        uploadedAt: json['uploaded_at'],
      );

  Map<String, dynamic> toMap() => {
        if (imageId != null) 'image_id': imageId,
        'product_id': productId,
        'image_path': imagePath,
        'uploaded_at': uploadedAt,
      };
}

class Product {
  final String id;
  final String ownerId;
  final String name;
  final String description;
  final double price;
  final List<String> images;
  final String categoryId;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final String? condition;
  final String? status;
  final int quantity;

  Product({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.description,
    required this.price,
    required this.images,
    required this.categoryId,
    this.createdAt,
    this.updatedAt,
    this.condition,
    this.status,
    this.quantity = 1,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id']?.toString() ?? '',
      ownerId: json['owner_id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'No Name',
      description: json['description']?.toString() ?? '',
      price: double.tryParse(json['price']?.toString() ?? '0') ?? 0.0,
      images: json['images'] != null ? List<String>.from(json['images']) : [],
      categoryId: json['category_id']?.toString() ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'])
          : null,
      condition: json['condition']?.toString(),
      status: json['status']?.toString(),
      quantity: int.tryParse(json['quantity']?.toString() ?? '1') ?? 1,
    );
  }

  factory Product.fromMap(Map<String, dynamic> map, {List<String>? images}) {
    return Product(
      id: map['id']?.toString() ?? map['product_id']?.toString() ?? '',
      ownerId: map['owner_id']?.toString() ?? map['seller_id']?.toString() ?? '',
      name: map['name']?.toString() ?? map['product_name']?.toString() ?? 'No Name',
      description: map['description']?.toString() ?? '',
      price: double.tryParse(map['price']?.toString() ?? '0') ?? 0.0,
      images: images ?? (map['images'] != null ? List<String>.from(map['images']) : []),
      categoryId: map['category_id']?.toString() ?? '',
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'])
          : null,
      updatedAt: map['updated_at'] != null
          ? DateTime.tryParse(map['updated_at'])
          : null,
      condition: map['condition']?.toString(),
      status: map['status']?.toString(),
      quantity: int.tryParse(map['quantity']?.toString() ?? '1') ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'owner_id': ownerId,
      'name': name,
      'description': description,
      'price': price,
      'images': images,
      'category_id': categoryId,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'condition': condition,
      'status': status,
      'quantity': quantity,
    };
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'owner_id': ownerId,
      'name': name,
      'description': description,
      'price': price,
      'images': images,
      'category_id': categoryId,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'condition': condition,
      'status': status,
      'quantity': quantity,
    };
  }

  // Getters for backward compatibility with screens using different names
  String get productName => name;
  int? get productId => int.tryParse(id);
  int? get sellerId => int.tryParse(ownerId);
}