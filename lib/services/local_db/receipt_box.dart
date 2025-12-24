import 'package:hive/hive.dart';

class ReceiptBox {
  static final Box _box = Hive.box('receipts');

  static Future<void> save(Map<String, dynamic> receipt) async {
    await _box.put(receipt['id'], receipt);
  }

  static List<Map<String, dynamic>> getAll() {
    return _box.values.map((e) => Map<String, dynamic>.from(e)).toList();
  }

  static Map<String, dynamic>? get(String id) {
    final raw = _box.get(id);
    return raw != null ? Map<String, dynamic>.from(raw) : null;
  }

  static Future<void> clear() async => await _box.clear();
}
