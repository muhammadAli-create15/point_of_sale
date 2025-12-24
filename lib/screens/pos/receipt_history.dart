import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/product.dart';
import '../../services/local_db/receipt_box.dart';
import 'receipt_screen.dart';

class ReceiptHistoryScreen extends StatefulWidget {
  const ReceiptHistoryScreen({super.key});

  @override
  State<ReceiptHistoryScreen> createState() => _ReceiptHistoryScreenState();
}

class _ReceiptHistoryScreenState extends State<ReceiptHistoryScreen> {
  List<Map<String, dynamic>> allReceipts = [];
  List<Map<String, dynamic>> filteredReceipts = [];
  String searchQuery = "";

  @override
  void initState() {
    super.initState();
    loadReceipts();
  }

  void loadReceipts() {
    final all = ReceiptBox.getAll();
    all.sort((a, b) => b['timestamp'].compareTo(a['timestamp']));
    setState(() {
      allReceipts = all;
      filteredReceipts = all;
    });
  }

  void filterReceipts(String query) {
    final lower = query.toLowerCase();
    final filtered = allReceipts.where((r) {
      final name = r['customer']?.toLowerCase() ?? '';
      final date = r['timestamp']?.toLowerCase() ?? '';
      return name.contains(lower) || date.contains(lower);
    }).toList();

    setState(() {
      searchQuery = query;
      filteredReceipts = filtered;
    });
  }

  String formatTime(String iso) {
    final dt = DateTime.tryParse(iso);
    return dt != null ? DateFormat('yyyy-MM-dd HH:mm').format(dt) : 'Unknown';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text("Receipt History"),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: filterReceipts,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Search by customer or date...",
                hintStyle: const TextStyle(color: Colors.white70),
                filled: true,
                fillColor: const Color(0xFF1E1E1E),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Expanded(
            child: filteredReceipts.isEmpty
                ? const Center(
                    child: Text(
                      "No matching receipts",
                      style: TextStyle(color: Colors.white70),
                    ),
                  )
                : ListView.builder(
                    itemCount: filteredReceipts.length,
                    itemBuilder: (context, index) {
                      final r = filteredReceipts[index];
                      return ListTile(
                        title: Text(
                          r['customer'],
                          style: const TextStyle(color: Colors.white),
                        ),
                        subtitle: Text(
                          formatTime(r['timestamp']),
                          style: const TextStyle(color: Colors.white70),
                        ),
                        trailing: Text(
                          "\$${(r['total'] as double).toStringAsFixed(2)}",
                          style: const TextStyle(color: Colors.white),
                        ),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ReceiptScreen(
                                customerName: r['customer'],
                                paymentMethod: r['method'],
                                timestamp: DateTime.parse(r['timestamp']),
                                receiptId: r['id'],
                                cart: Map<String, dynamic>.from(r['items']).map(
                                  (key, value) => MapEntry(
                                    // You may need to rehydrate Product objects here
                                    // For now assume value contains product info
                                    value['product'] as Product,
                                    value['quantity'] as int,
                                  ),
                                ),
                                subtotal: (r['subtotal'] as double),
                                tax: (r['tax'] as double),
                                discount: (r['discount'] as double),
                                total: (r['total'] as double),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
