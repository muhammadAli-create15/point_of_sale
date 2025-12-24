import 'package:hive/hive.dart';
import 'hive_service.dart';

class ProductBox {
  static final Box _box = HiveService.productBox;

  static Box get box => _box;

  // ✅ Cast values properly
  static List<Map<String, dynamic>> getAll() {
    return _box.values.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  static Future<void> addProduct(Map<String, dynamic> product) async {
    await _box.put(product['id'], product);
  }

  static Future<void> updateProduct(Map<String, dynamic> product) async {
    await _box.put(product['id'], product);
  }

  static Future<void> deleteProduct(String id) async {
    await _box.delete(id);
  }

  static Map<String, dynamic>? getById(String id) =>
      _box.get(id) as Map<String, dynamic>?;
}
