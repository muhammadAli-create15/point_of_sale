import 'package:flutter/material.dart';

class StockAdjustmentScreen extends StatefulWidget {
  final int? productId;
  final String? productName;
  final int? currentStock;

  const StockAdjustmentScreen({
    super.key,
    this.productId,
    this.productName,
    this.currentStock,
  });

  @override
  State<StockAdjustmentScreen> createState() => _StockAdjustmentScreenState();
}

class _StockAdjustmentScreenState extends State<StockAdjustmentScreen> {
  final TextEditingController _adjustmentController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.productName ?? 'Adjust Stock')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.productId != null)
              Text(
                'Product ID: ${widget.productId}',
                style: const TextStyle(fontSize: 16),
              ),
            if (widget.currentStock != null)
              Text(
                'Current Stock: ${widget.currentStock}',
                style: const TextStyle(fontSize: 16),
              ),
            const SizedBox(height: 16),
            TextField(
              controller: _adjustmentController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Adjustment Quantity',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              icon: const Icon(Icons.save),
              label: const Text('Apply Adjustment'),
              onPressed: () {
                // TODO: Save adjustment via InventoryProvider or API
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Stock adjusted for ${widget.productName ?? 'item'}',
                    ),
                  ),
                );
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}
