import '../models/product.dart';

class CartService {
  static final CartService _instance = CartService._internal();
  factory CartService() => _instance;
  CartService._internal();

  final Map<Product, int> cart = {};

  void add(Product p) => cart.update(p, (q) => q + 1, ifAbsent: () => 1);
  void remove(Product p) => cart.remove(p);
  void increase(Product p) => cart[p] = (cart[p] ?? 1) + 1;
  void decrease(Product p) {
    final current = cart[p] ?? 1;
    if (current > 1)
      cart[p] = current - 1;
    else
      cart.remove(p);
  }

  double get total =>
      cart.entries.fold(0.0, (sum, e) => sum + e.key.sellPrice * e.value);
}
