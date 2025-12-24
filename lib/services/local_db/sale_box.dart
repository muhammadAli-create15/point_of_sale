import 'package:hive/hive.dart';
import 'hive_service.dart';

class SaleBox {
  static final Box _box = HiveService.saleBox;

  static List<Map> getAll() => _box.values.cast<Map>().toList();

  static Future<void> addSale(Map<String, dynamic> sale) async {
    await _box.put(sale['id'], sale);
  }

  static Future<void> deleteSale(String id) async {
    await _box.delete(id);
  }

  static Map<String, dynamic>? getById(String id) =>
      _box.get(id) as Map<String, dynamic>?;
}
