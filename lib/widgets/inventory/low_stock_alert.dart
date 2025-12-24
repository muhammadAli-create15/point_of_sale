import 'package:flutter/material.dart';
import '../../models/product.dart';
import '../../services/local_db/product_box.dart';

class LowStockAlert extends StatefulWidget {
  final int minStockThreshold;

  const LowStockAlert({Key? key, this.minStockThreshold = 10})
    : super(key: key);

  @override
  State<LowStockAlert> createState() => _LowStockAlertState();
}

class _LowStockAlertState extends State<LowStockAlert> {
  List<Map<String, dynamic>> lowStockItems = [];

  @override
  void initState() {
    super.initState();
    _loadLowStockItems();
  }

  void _loadLowStockItems() {
    final allProducts = ProductBox.getAll()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();

    setState(() {
      lowStockItems = allProducts.where((p) {
        final trackStock = p['trackStock'] == true;
        final currentStock = (p['currentStock'] ?? 0) as int;
        return trackStock && currentStock <= widget.minStockThreshold;
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    if (lowStockItems.isEmpty) {
      return const Center(
        child: Text(
          'All items have sufficient stock 👍',
          style: TextStyle(fontSize: 16),
        ),
      );
    }

    return ListView.builder(
      itemCount: lowStockItems.length,
      itemBuilder: (context, index) {
        final product = lowStockItems[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
          color: Colors.red.shade50,
          child: ListTile(
            leading: const Icon(Icons.warning_amber, color: Colors.red),
            title: Text(product['name'] ?? 'Unnamed'),
            subtitle: Text(
              'Stock: ${product['currentStock'] ?? 0}',
              style: const TextStyle(color: Colors.red),
            ),
          ),
        );
      },
    );
  }
}
