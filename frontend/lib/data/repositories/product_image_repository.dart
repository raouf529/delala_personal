import '../models/product_image_model.dart';
import '/database/dbhelper.dart';

class ProductImageRepository {
  final DBHelper dbHelper = DBHelper.instance;

  Future<int> insertProductImage(ProductImage image) async {
    final db = await dbHelper.database;
    return await db.insert('product_images', image.toMap());
  }

  Future<List<ProductImage>> getImagesByProductId(int productId) async {
    final db = await dbHelper.database;
    final result = await db.query(
      'product_images',
      where: 'product_id = ?',
      whereArgs: [productId],
    );
    return result.map((map) => ProductImage.fromMap(map)).toList();
  }

  // Add this method to your class
  Future<void> updateFirstImage(int productId, String newPath) async {
    final db = await dbHelper.database;

    final List<Map<String, dynamic>> existing = await db.query(
      'product_images',
      where: 'product_id = ?',
      whereArgs: [productId],
    );

    if (existing.isNotEmpty) {
      final int imageId = existing.first['image_id'];
      await db.update(
        'product_images',
        {'image_path': newPath}, 
        where: 'image_id = ?',
        whereArgs: [imageId],
      );
    } else {
      await db.insert('product_images', {
        'product_id': productId,
        'image_path': newPath,
        'uploaded_at': DateTime.now().toIso8601String(),
      });
    }
  }
}
