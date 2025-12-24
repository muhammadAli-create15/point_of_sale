import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import '../../services/api/api_client.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  Map<String, dynamic>? report;

  @override
  void initState() {
    super.initState();
    loadReport();
  }

  Future<void> loadReport() async {
    try {
      final response = await ApiClient().getSalesReport();
      if (response.statusCode == 200) {
        final data = response.data;
        // handle report data
      }
    } on DioException catch (e) {
      print('❌ API error: ${e.message}');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to fetch report: ${e.response?.statusCode}'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (report == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Sales Report')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Total Sales: UGX ${report!['total_sales']}'),
            Text('Transactions: ${report!['total_transactions']}'),
            Text('Average Transaction: UGX ${report!['average_transaction']}'),
          ],
        ),
      ),
    );
  }
}
