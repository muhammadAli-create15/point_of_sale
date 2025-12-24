import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/api/api_client.dart';

class SalesChartScreen extends StatefulWidget {
  const SalesChartScreen({super.key});

  @override
  State<SalesChartScreen> createState() => _SalesChartScreenState();
}

class _SalesChartScreenState extends State<SalesChartScreen> {
  List<FlSpot> salesData = [];

  @override
  void initState() {
    super.initState();
    loadSalesTrend();
  }

  Future<void> loadSalesTrend() async {
    final response = await ApiClient().get('/reports/sales?range=7days');
    final data = response.data['trend'] as List<dynamic>;

    setState(() {
      salesData = data.asMap().entries.map((entry) {
        final i = entry.key;
        final day = entry.value;
        return FlSpot(i.toDouble(), double.parse(day['total'].toString()));
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sales Trend')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: LineChart(
          LineChartData(
            titlesData: FlTitlesData(show: true),
            borderData: FlBorderData(show: true),
            lineBarsData: [
              LineChartBarData(
                spots: salesData,
                isCurved: true,
                color: Colors.blue,
                barWidth: 3,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
