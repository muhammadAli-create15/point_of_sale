import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class StockLevelIndicator extends StatelessWidget {
  final int currentStock;
  final int reorderLevel;
  final bool isLowStock;

  const StockLevelIndicator({
    super.key,
    required this.currentStock,
    required this.reorderLevel,
    required this.isLowStock,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = reorderLevel > 0
        ? (currentStock / reorderLevel).clamp(0.0, 1.0)
        : 1.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Stock Level: $currentStock / $reorderLevel',
          style: TextStyle(
            fontSize: 14.sp,
            color: isLowStock ? Colors.red : Colors.black87,
          ),
        ),
        SizedBox(height: 4.h),
        LinearProgressIndicator(
          value: percentage,
          backgroundColor: Colors.grey.shade300,
          color: isLowStock ? Colors.red : Colors.green,
          minHeight: 6.h,
        ),
      ],
    );
  }
}
