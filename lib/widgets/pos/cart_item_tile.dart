import 'package:flutter/material.dart';
import '../../models/product.dart';
import '../../providers/cart_provider.dart';

class CartItemTile extends StatelessWidget {
  final Product product;
  final int quantity;
  final CartProvider cartProvider;

  const CartItemTile({
    super.key,
    required this.product,
    required this.quantity,
    required this.cartProvider,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Product name + SKU
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  "SKU: ${product.sku}",
                  style: const TextStyle(fontSize: 12, color: Colors.black54),
                ),
              ],
            ),
          ),

          // Quantity controls
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.remove_circle_outline, size: 18),
                onPressed: () => cartProvider.decrease(product),
              ),
              Text(
                "$quantity",
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline, size: 18),
                onPressed: () => cartProvider.increase(product),
              ),
            ],
          ),

          // Price
          Text(
            "\UGX ${(product.sellPrice * quantity).toStringAsFixed(2)}",
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),

          // Remove button
          IconButton(
            icon: const Icon(Icons.close, size: 18, color: Colors.red),
            onPressed: () => cartProvider.remove(product),
          ),
        ],
      ),
    );
  }
}
