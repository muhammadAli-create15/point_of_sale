import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/product.dart';
import '../../providers/cart_provider.dart';
import '../../services/api/api_client.dart';
import '../../services/local_db/product_box.dart';
import '../../widgets/pos/product_tile.dart';
import '../../widgets/pos/cart_item_tile.dart';
import 'checkout_screen.dart';
import '../../utils/formatters.dart'; // ✅ UGX formatter

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  late List<Product> products = [];
  bool isRefreshing = false;
  DateTime? lastSync;

  @override
  void initState() {
    super.initState();
    loadProductsFromApi();
  }

  void loadProductsFromApi() async {
    setState(() => isRefreshing = true);

    try {
      final response = await ApiClient().getProducts();

      print("Raw response type: ${response.data.runtimeType}");
      print("Response data: ${response.data}");

      List<dynamic> productsJson;
      if (response.data is Map<String, dynamic> &&
          response.data['data'] is List) {
        productsJson = response.data['data'];
      } else if (response.data is List) {
        productsJson = response.data;
      } else {
        productsJson = [];
      }

      final parsed = productsJson.map((e) => Product.fromJson(e)).toList();

      setState(() {
        products = parsed;
        isRefreshing = false;
      });
    } catch (e) {
      print("❌ Error fetching products: $e");
      setState(() => isRefreshing = false);
    }
  }

  void loadProductsFromHive() async {
    setState(() => isRefreshing = true);

    final raw = ProductBox.getAll();
    final parsed = raw.map((e) => Product.fromJson(e)).toList();

    final lastSyncRaw = Hive.box('meta').get('product_sync_time');
    final parsedSync = lastSyncRaw != null
        ? DateTime.tryParse(lastSyncRaw)
        : null;

    setState(() {
      products = parsed;
      lastSync = parsedSync;
      isRefreshing = false;
    });
  }

  String formatSyncTime(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inMinutes < 1) return "Just now";
    if (difference.inMinutes < 60) return "${difference.inMinutes} min ago";
    if (difference.inHours < 24) return "${difference.inHours} hr ago";

    return "${time.year}-${time.month.toString().padLeft(2, '0')}-${time.day.toString().padLeft(2, '0')} "
        "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}";
  }

  void showCartDrawer(BuildContext context, CartProvider cartProvider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) {
        final cart = cartProvider.cart;
        return Container(
          padding: const EdgeInsets.all(16),
          height: MediaQuery.of(ctx).size.height * 0.6,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Cart Summary",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const Divider(),
              Expanded(
                child: cart.isEmpty
                    ? const Center(child: Text("Your cart is empty"))
                    : ListView.builder(
                        itemCount: cart.length,
                        itemBuilder: (context, index) {
                          final entry = cart.entries.elementAt(index);
                          return CartItemTile(
                            product: entry.key,
                            quantity: entry.value,
                            cartProvider: cartProvider,
                          );
                        },
                      ),
              ),
              const Divider(),
              Text("Subtotal: ${formatUGX(cartProvider.subtotal)}"),
              Text("Tax (5%): ${formatUGX(cartProvider.tax)}"),
              Text(
                "Total: ${formatUGX(cartProvider.total)}",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CheckoutScreen(
                        cart: cartProvider.cart,
                        subtotal: cartProvider.subtotal,
                        tax: cartProvider.tax,
                        total: cartProvider.total,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.payment),
                label: const Text("Confirm Checkout"),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(40),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.blueGrey.shade900,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Point of Sale"),
            Text(
              "Last synced: ${lastSync != null ? formatSyncTime(lastSync!) : 'Never'}",
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            tooltip: "Refresh from API",
            onPressed: () {
              loadProductsFromApi();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Products refreshed from API")),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: GridView.builder(
          itemCount: products.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.8,
          ),
          itemBuilder: (context, index) {
            final product = products[index];
            return ProductTile(
              product: product,
              onTap: () {
                cartProvider.add(product);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("${product.name} added to cart")),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: "pos_fab",
        onPressed: () => showCartDrawer(context, cartProvider),
        icon: const Icon(Icons.shopping_cart),
        label: Text("Cart (${cartProvider.cart.length})"),
        backgroundColor: Colors.blue.shade700,
      ),
    );
  }
}
