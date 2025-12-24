import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class SalesReportScreen extends StatefulWidget {
  const SalesReportScreen({Key? key}) : super(key: key);

  @override
  _SalesReportScreenState createState() => _SalesReportScreenState();
}

class _SalesReportScreenState extends State<SalesReportScreen> {
  double totalSales = 0;

  void calculateTotalSales() async {
    var box = await Hive.openBox('sales');
    double sum = 0;
    for (var sale in box.values) {
      sum += (sale['total'] ?? 0);
    }
    setState(() {
      totalSales = sum;
    });
  }

  @override
  void initState() {
    super.initState();
    calculateTotalSales();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Sales Report")),
      body: Center(
        child: Text(
          "Total Sales: $totalSales",
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
