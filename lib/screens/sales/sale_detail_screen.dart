import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hive/hive.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class SaleDetailScreen extends StatefulWidget {
  final String saleId;

  const SaleDetailScreen({Key? key, required this.saleId}) : super(key: key);

  @override
  _SaleDetailScreenState createState() => _SaleDetailScreenState();
}

class _SaleDetailScreenState extends State<SaleDetailScreen> {
  Map<String, dynamic>? saleData;

  @override
  void initState() {
    super.initState();
    loadSale();
  }

  void loadSale() async {
    var box = await Hive.openBox('sales');
    setState(() {
      saleData = box.get(widget.saleId, defaultValue: {});
    });
  }

  @override
  Widget build(BuildContext context) {
    if (saleData == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Sale Details")),
      body: Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Sale ID: ${widget.saleId}",
              style: TextStyle(fontSize: 18.sp),
            ),
            SizedBox(height: 10.h),
            Text("Items: ${saleData!['items'] ?? 'No items'}"),
            Text("Total: ${saleData!['total'] ?? 0}"),
            ElevatedButton.icon(
              onPressed: () => _printReceipt(saleData!),
              icon: const Icon(Icons.print),
              label: const Text('Print Receipt'),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _printReceipt(Map<String, dynamic> sale) async {
  final pdf = pw.Document();

  pdf.addPage(
    pw.Page(
      build: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            'Store: ${sale['store_name'] ?? 'My Store'}',
            style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
          ),
          pw.Text('Invoice #: ${sale['invoice_no']}'),
          pw.Text('Date: ${sale['created_at']}'),
          pw.SizedBox(height: 12),
          pw.Text(
            'Items:',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.Table.fromTextArray(
            headers: ['Product', 'Qty', 'Price', 'Total'],
            data: (sale['items'] as List<dynamic>)
                .map(
                  (item) => [
                    item['product']['name'],
                    item['quantity'].toString(),
                    item['unit_price'].toString(),
                    item['line_total'].toString(),
                  ],
                )
                .toList(),
          ),
          pw.Divider(),
          pw.Text('Subtotal: UGX ${sale['subtotal']}'),
          if ((sale['discount_amount'] ?? 0) > 0)
            pw.Text('Discount: UGX ${sale['discount_amount']}'),
          if ((sale['tax_amount'] ?? 0) > 0)
            pw.Text('Tax: UGX ${sale['tax_amount']}'),
          pw.Text(
            'Total: UGX ${sale['total']}',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    ),
  );

  await Printing.layoutPdf(onLayout: (_) => pdf.save());
}
