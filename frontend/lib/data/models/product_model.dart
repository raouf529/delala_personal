import 'package:flutter/foundation.dart';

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
  int? get productId {
    // If id is empty, return null
    if (id.isEmpty) {
      debugPrint('🔍 productId: id is empty');
      return null;
    }
    
    // Try to parse as integer directly
    final directParse = int.tryParse(id);
    if (directParse != null) {
      debugPrint('🔍 productId: Parsed directly as integer: $directParse from id="$id"');
      return directParse;
    }
    
    // If it starts with 'prod_', extract the numeric hash part
    if (id.startsWith('prod_')) {
      final hashPart = id.substring(5); // Remove 'prod_' prefix
      // The uniqid() creates a hex string, treat it as base-16
      try {
        final result = int.parse(hashPart, radix: 16);
        debugPrint('🔍 productId: Parsed from hex (prod_ format): $result from id="$id"');
        return result;
      } catch (e) {
        debugPrint('❌ productId: Failed to parse hex from id="$id" - $e');
        return null;
      }
    }
    
    debugPrint('❌ productId: Could not parse id="$id" - not empty, not integer, not prod_ format');
    return null;
  }
  int? get sellerId => int.tryParse(ownerId);
}
