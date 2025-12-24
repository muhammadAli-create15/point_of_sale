import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LowStockScreen extends StatelessWidget {
  const LowStockScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> lowStockItems = [
      {'name': 'Soda Bottle', 'quantity': 3, 'threshold': 10},
      {'name': 'Bread Loaf', 'quantity': 1, 'threshold': 5},
      {'name': 'Cooking Oil', 'quantity': 4, 'threshold': 8},
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Low Stock Alerts')),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: lowStockItems.isEmpty
            ? const Center(child: Text('All products are sufficiently stocked'))
            : ListView.builder(
                itemCount: lowStockItems.length,
                itemBuilder: (context, index) {
                  final item = lowStockItems[index];
                  final String name = item['name'] as String;
                  final int quantity = item['quantity'] as int;
                  final int threshold = item['threshold'] as int;

                  return Card(
                    margin: EdgeInsets.only(bottom: 12.h),
                    child: ListTile(
                      leading: const Icon(Icons.warning, color: Colors.orange),
                      title: Text(name),
                      subtitle: Text(
                        'Quantity: $quantity / Minimum: $threshold',
                      ),
                      trailing: ElevatedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Restock reminder set for $name'),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                        ),
                        child: const Text('Restock'),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
