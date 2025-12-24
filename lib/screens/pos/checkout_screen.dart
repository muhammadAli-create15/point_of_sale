import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:point_of_sale/screens/pos/receipt_screen.dart';
import '../../models/product.dart';
import '../../services/api/api_client.dart';
import '../../services/local_db/receipt_box.dart';
import '../../utils/formatters.dart'; // ✅ UGX formatter helper

class CheckoutScreen extends StatefulWidget {
  final Map<Product, int> cart;
  final double subtotal;
  final double tax;
  final double total;

  const CheckoutScreen({
    super.key,
    required this.cart,
    required this.subtotal,
    required this.tax,
    required this.total,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final TextEditingController customerNameController = TextEditingController();
  DateTime? lastSync;

  int currentStoreId = 1;
  int? selectedCustomerId;
  double discountAmount = 0.0;
  double taxAmount = 0.0;

  String selectedPaymentMethod = "cash";
  final List<String> paymentMethods = [
    "cash",
    "mobile_money",
    "card",
    "bank_transfer",
  ];

  @override
  void initState() {
    super.initState();
    final raw = Hive.box('meta').get('product_sync_time');
    lastSync = raw != null ? DateTime.tryParse(raw) : null;
  }

  String formatSyncTime(DateTime time) {
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inMinutes < 1) return "Just now";
    if (diff.inMinutes < 60) return "${diff.inMinutes} min ago";
    if (diff.inHours < 24) return "${diff.inHours} hr ago";

    return "${time.year}-${time.month.toString().padLeft(2, '0')}-${time.day.toString().padLeft(2, '0')} ${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}";
  }

  Future<void> submitSale(Map<Product, int> cart) async {
    final customerName = customerNameController.text.trim();
    if (customerName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter customer name")),
      );
      return;
    }

    final receiptId = "POS-${DateTime.now().millisecondsSinceEpoch}";
    final timestamp = DateTime.now();

    final receipt = {
      "id": receiptId,
      "customer": customerName,
      "method": selectedPaymentMethod,
      "total": widget.total,
      "timestamp": timestamp.toIso8601String(),
      "items": cart.entries
          .map(
            (e) => {
              "name": e.key.name,
              "sku": e.key.sku,
              "quantity": e.value,
              "unit_price": e.key.sellPrice,
              "total": e.key.sellPrice * e.value,
            },
          )
          .toList(),
    };

    await ReceiptBox.save(receipt);

    try {
      final response = await ApiClient().createReceipt(receipt);
      if (response.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Sale completed successfully")),
        );
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ReceiptScreen(
              customerName: customerName,
              paymentMethod: selectedPaymentMethod,
              timestamp: timestamp,
              receiptId: receiptId,
              cart: widget.cart,
              subtotal: widget.subtotal,
              tax: widget.tax,
              discount: discountAmount,
              total: widget.total,
            ),
          ),
        );
      } else {
        throw Exception("Receipt sync failed: ${response.data}");
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartEntries = widget.cart.entries.toList();

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text("Checkout", style: TextStyle(color: Colors.white)),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Customer Name Field
            TextField(
              controller: customerNameController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: "Customer Name",
                labelStyle: const TextStyle(color: Colors.white70),
                filled: true,
                fillColor: const Color(0xFF1E1E1E),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Payment Method Dropdown
            DropdownButtonFormField<String>(
              value: selectedPaymentMethod,
              items: paymentMethods.map((method) {
                return DropdownMenuItem(
                  value: method,
                  child: Text(
                    method.replaceAll("_", " ").toUpperCase(),
                    style: const TextStyle(color: Colors.white),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => selectedPaymentMethod = value);
                }
              },
              dropdownColor: const Color(0xFF1E1E1E),
              decoration: InputDecoration(
                labelText: "Payment Method",
                labelStyle: const TextStyle(color: Colors.white70),
                filled: true,
                fillColor: const Color(0xFF1E1E1E),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 20),

            // Cart Items
            Expanded(
              child: cartEntries.isEmpty
                  ? const Center(
                      child: Text(
                        "Your cart is empty",
                        style: TextStyle(color: Colors.white),
                      ),
                    )
                  : ListView.builder(
                      itemCount: cartEntries.length,
                      itemBuilder: (context, index) {
                        final entry = cartEntries[index];
                        final item = entry.key;
                        final qty = entry.value;

                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E1E1E),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // Name + SKU
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      "SKU: ${item.sku}",
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Quantity (no controls here since cartProvider is not available)
                              Text(
                                "Qty: $qty",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              // Total price
                              // Total price (formatted UGX)
                              Text(
                                formatUGX(item.sellPrice * qty),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              /*Text(
                                "\UGX ${(item.sellPrice * qty).toStringAsFixed(2)}",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),*/
                            ],
                          ),
                        );
                      },
                    ),
            ),

            const SizedBox(height: 16),

            // Total + Confirm Button
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Total: \UGX ${widget.total.toStringAsFixed(2)}",
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                ElevatedButton(
                  onPressed: () => submitSale(widget.cart),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C3AED),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "Confirm",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            // Last synced timestamp
            Text(
              "Last synced: ${lastSync != null ? formatSyncTime(lastSync!) : 'Never'}",
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }
}
