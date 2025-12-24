import 'package:flutter/material.dart';
import '../../models/product.dart';
import '../services/local_db/cart_box.dart';

class CartProvider extends ChangeNotifier {
  final Map<Product, int> _cart = {};

  Map<Product, int> get cart => _cart;

  void add(Product product) {
    _cart.update(product, (qty) => qty + 1, ifAbsent: () => 1);
    persistCart(); // ✅ sync after change
    notifyListeners();
  }

  void increase(Product product) {
    _cart[product] = (_cart[product] ?? 1) + 1;
    notifyListeners();
  }

  void decrease(Product product) {
    final current = _cart[product] ?? 1;
    if (current > 1) {
      _cart[product] = current - 1;
    } else {
      _cart.remove(product);
    }
    notifyListeners();
  }

  void remove(Product product) {
    _cart.remove(product);
    notifyListeners();
  }

  void clear() {
    _cart.clear();
    notifyListeners();
  }

  double get subtotal => _cart.entries.fold(
    0.0,
    (sum, entry) => sum + entry.key.sellPrice * entry.value,
  );

  double get tax => subtotal * 0.15;

  double get total => subtotal + tax;

  // ✅ Hive persistence
  void persistCart() {
    CartBox.saveCart(_cart);
  }

  void restoreCart() {
    _cart.clear();
    _cart.addAll(CartBox.loadCart());
    notifyListeners();
  }
}
