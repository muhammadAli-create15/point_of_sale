import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:point_of_sale/screens/inventory/stock_adjustment_screen.dart';
import 'package:provider/provider.dart';
import '../../providers/inventory_provider.dart';
import '../../widgets/inventory/stock_level_indicator.dart';
import 'low_stock_screen.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<InventoryProvider>(context, listen: false).loadStockLevels();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory'),
        actions: [
          IconButton(
            icon: const Icon(Icons.warning),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const LowStockScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              Provider.of<InventoryProvider>(
                context,
                listen: false,
              ).loadStockLevels();
            },
          ),
        ],
      ),
      body: Consumer<InventoryProvider>(
        builder: (context, inventoryProvider, child) {
          if (inventoryProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (inventoryProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64.w, color: Colors.red),
                  SizedBox(height: 16.h),
                  Text(
                    inventoryProvider.error!,
                    style: TextStyle(fontSize: 16.sp),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 16.h),
                  ElevatedButton(
                    onPressed: () => inventoryProvider.loadStockLevels(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final stockLevels = inventoryProvider.stockLevels;

          if (stockLevels.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.inventory_2_outlined,
                    size: 64.w,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    'No inventory data available',
                    style: TextStyle(fontSize: 16.sp, color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => inventoryProvider.loadStockLevels(),
            child: ListView.builder(
              padding: EdgeInsets.all(16.w),
              itemCount: stockLevels.length,
              itemBuilder: (context, index) {
                final stock = stockLevels[index];
                return Card(
                  margin: EdgeInsets.only(bottom: 8.h),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: stock['is_low_stock']
                          ? Colors.red
                          : Colors.green,
                      child: Text(
                        '${stock['current_stock']}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    title: Text(
                      stock['name'],
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('SKU: ${stock['sku']}'),
                        if (stock['category'] != null)
                          Text('Category: ${stock['category']}'),
                        SizedBox(height: 4.h),
                        StockLevelIndicator(
                          currentStock: stock['current_stock'],
                          reorderLevel: stock['reorder_level'],
                          isLowStock: stock['is_low_stock'],
                        ),
                      ],
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'adjust') {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => StockAdjustmentScreen(
                                productId: stock['id'],
                                productName: stock['name'],
                                currentStock: stock['current_stock'],
                              ),
                            ),
                          );
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'adjust',
                          child: Row(
                            children: [
                              Icon(Icons.edit),
                              SizedBox(width: 8),
                              Text('Adjust Stock'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const StockAdjustmentScreen(),
          ),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
