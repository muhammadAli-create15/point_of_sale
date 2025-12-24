import 'package:hive/hive.dart';
import '../../models/product.dart';

class CartBox {
  static final Box _box = Hive.box('cart');

  static Future<void> saveCart(Map<Product, int> cart) async {
    final raw = cart.map(
      (product, qty) => MapEntry(product.id.toString(), {
        'product': product.toJson(),
        'quantity': qty,
      }),
    );
    await _box.putAll(raw);
  }

  static Map<Product, int> loadCart() {
    final raw = _box.toMap();
    final Map<Product, int> cart = {};
    for (var entry in raw.entries) {
      final data = entry.value as Map;
      final product = Product.fromJson(
        Map<String, dynamic>.from(data['product']),
      );
      final qty = data['quantity'] as int;
      cart[product] = qty;
    }
    return cart;
  }

  static Future<void> clear() async => await _box.clear();
}
