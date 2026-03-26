import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/product_model.dart';
import '../../screens/session_manager.dart';
import '../../config/api_config.dart';

class ProductRepository {
  // Centralized base URL from ApiConfig
  static const String baseUrl = ApiConfig.baseUrl;

  // Helper to get the token
  Future<String?> _getToken() async {
    final sessionManager = await SessionManager.getInstance();
    return sessionManager.getAuthToken();
  }

  Future<Product?> createProduct(Product product, List<File> imageFiles) async {
    String? token = await _getToken();

    if (token == null) {
      throw Exception("Authentication Error: You are not logged in");
    }

    token = token.replaceAll('"', '').trim();

    final uri = Uri.parse('$baseUrl/products');
    var request = http.MultipartRequest('POST', uri);

    request.headers.addAll({
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    });

    // Add Text Fields
    request.fields['name'] = product.name;
    request.fields['description'] = product.description;
    request.fields['price'] = product.price.toString();
    request.fields['category_id'] = product.categoryId;

    if (product.condition != null) {
      request.fields['condition'] = product.condition!;
    }

    // Add Multiple Images
    // We use 'images[]' so Laravel treats it as an array
    for (var file in imageFiles) {
      var pic = await http.MultipartFile.fromPath('images[]', file.path);
      request.files.add(pic);
    }

    // Send Request
    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 201) {
      final data = json.decode(response.body)['data'];
      return Product.fromJson(data);
    } else {
      throw Exception('Failed to create product: ${response.body}');
    }
  }

  // 2. Get All Products (Public)
  Future<List<Product>> getAllProducts() async {
    final uri = Uri.parse('$baseUrl/products');

    try {
      final response = await http.get(
        uri,
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((json) => Product.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load products');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // 3. Get My Products (Protected)
  Future<List<Product>> getMyProducts() async {
    final token = await _getToken();
    if (token == null) {
      throw Exception("Authentication Error: You are not logged in");
    }

    final uri = Uri.parse('$baseUrl/my-products');

    try {
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body)['data'];
        return data.map((json) => Product.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load user products');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // 4. Delete Product
  Future<bool> deleteProduct(String productId) async {
    final token = await _getToken();
    if (token == null) {
      throw Exception("Authentication Error: You are not logged in");
    }

    final uri = Uri.parse('$baseUrl/products/$productId');

    debugPrint('🗑️ Deleting product with ID: $productId');
    debugPrint('🗑️ DELETE URL: $uri');

    try {
      final response = await http.delete(
        uri,
        headers: {
          // Ensure token is clean (no quotes/whitespace)
          'Authorization': 'Bearer ${token.replaceAll('"', '').trim()}',
          'Accept': 'application/json',
        },
      );
      
      debugPrint('🗑️ Delete Response: ${response.statusCode}');
      debugPrint('🗑️ Delete Body: ${response.body}');
      
      // Consider any 2xx as success per REST conventions
      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      debugPrint('❌ Delete Error: $e');
      return false;
    }
  }

  // 5. Get Product by ID (Details)
  Future<Product?> getProductById(String productId) async {
    final uri = Uri.parse('$baseUrl/products/$productId');

    try {
      final response = await http.get(
        uri,
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body)['data'];
        return Product.fromJson(data);
      } else if (response.statusCode == 404) {
        return null; // Product not found
      } else {
        throw Exception('Failed to load product details');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  // 6. Update Product
  Future<Product?> updateProduct(String productId, Product product, {File? newImageFile}) async {
    final rawToken = await _getToken();
    if (rawToken == null) {
      throw Exception("Authentication Error: You are not logged in");
    }

    final token = rawToken.replaceAll('"', '').trim();

    final uri = Uri.parse('$baseUrl/products/$productId');
    
    debugPrint('📝 UPDATE START - Product ID: $productId');
    debugPrint('📝 UPDATE - Name: ${product.name}');
    debugPrint('📝 UPDATE - Price: ${product.price}');
    debugPrint('📝 UPDATE - Description: ${product.description}');
    debugPrint('📝 UPDATE - New image: ${newImageFile != null ? "Yes" : "No"}');
    
    // Use PUT for update (Laravel supports multipart PUT)
    var request = http.MultipartRequest('PUT', uri);

    request.headers.addAll({
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
    });

    // Add Text Fields
    if (product.name.isNotEmpty) {
      request.fields['name'] = product.name;
    }
    if (product.description.isNotEmpty) {
      request.fields['description'] = product.description;
    }
    request.fields['price'] = product.price.toString();
    if (product.categoryId.isNotEmpty) {
      request.fields['category_id'] = product.categoryId;
    }
    if (product.condition != null) {
      request.fields['condition'] = product.condition!;
    }

    // Add new image if provided
    if (newImageFile != null) {
      var pic = await http.MultipartFile.fromPath('images[]', newImageFile.path);
      request.files.add(pic);
    }

    debugPrint('📝 UPDATE - Sending request to: $uri');
    debugPrint('📝 UPDATE - Request fields: ${request.fields}');
    debugPrint('📝 UPDATE - Request files count: ${request.files.length}');

    // Send Request
    var streamedResponse = await request.send();
    var response = await http.Response.fromStream(streamedResponse);

    debugPrint('📝 UPDATE Response: ${response.statusCode}');
    debugPrint('📝 UPDATE Response Body: ${response.body}');

    if (response.statusCode == 200) {
      final data = json.decode(response.body)['data'];
      return Product.fromJson(data);
    } else {
      debugPrint('❌ Update failed: ${response.statusCode} - ${response.body}');
      throw Exception('Failed to update product: ${response.body}');
    }
  }
}




