import 'package:hive/hive.dart';
import 'hive_service.dart';

class CustomerBox {
  static final Box _box = HiveService.customerBox;

  static List<Map> getAll() => _box.values.cast<Map>().toList();

  static Future<void> addCustomer(Map<String, dynamic> customer) async {
    await _box.put(customer['id'], customer);
  }

  static Future<void> updateCustomer(Map<String, dynamic> customer) async {
    await _box.put(customer['id'], customer);
  }

  static Future<void> deleteCustomer(String id) async {
    await _box.delete(id);
  }

  static Map<String, dynamic>? getById(String id) =>
      _box.get(id) as Map<String, dynamic>?;
}
