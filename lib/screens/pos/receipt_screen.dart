import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:point_of_sale/screens/pos/receipt_history.dart';
import 'package:share_plus/share_plus.dart';
import '../../models/product.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class ReceiptScreen extends StatelessWidget {
  final String customerName;
  final String paymentMethod;
  final DateTime timestamp;
  final String receiptId;
  final Map<Product, int> cart;
  final double subtotal;
  final double tax;
  final double discount;
  final double total;

  const ReceiptScreen({
    super.key,
    required this.customerName,
    required this.paymentMethod,
    required this.timestamp,
    required this.receiptId,
    required this.cart,
    required this.subtotal,
    required this.tax,
    required this.discount,
    required this.total,
  });

  Future<void> generateReceiptPdf() async {
    final pdf = pw.Document();
    final now = DateTime.now();

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              "RECEIPT",
              style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 10),
            pw.Text("Customer: $customerName"),
            pw.Text(
              "Payment: ${paymentMethod.replaceAll('_', ' ').toUpperCase()}",
            ),
            pw.Text("Date: ${now.toString().substring(0, 16)}"),
            pw.SizedBox(height: 10),
            pw.Text(
              "Items:",
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            ...cart.entries.map(
              (e) => pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("${e.key.name} x${e.value}"),
                  pw.Text(
                    "\$${(e.key.sellPrice * e.value).toStringAsFixed(2)}",
                  ),
                ],
              ),
            ),
            pw.Divider(),
            pw.Text("Subtotal: \$${subtotal.toStringAsFixed(2)}"),
            pw.Text("Tax: \$${tax.toStringAsFixed(2)}"),
            pw.Text("Discount: -\$${discount.toStringAsFixed(2)}"),
            pw.Text(
              "Total: \$${total.toStringAsFixed(2)}",
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
            ),
          ],
        ),
      ),
    );

    await Printing.layoutPdf(onLayout: (format) => pdf.save());
  }

  //Receipt sharing via the email
  Future<void> shareReceiptPdf() async {
    final pdf = pw.Document();
    final now = DateTime.now();

    // Build the PDF same way as generateReceiptPdf
    pdf.addPage(
      pw.Page(
        build: (pw.Context context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              "RECEIPT",
              style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 10),
            pw.Text("Customer: $customerName"),
            pw.Text(
              "Payment: ${paymentMethod.replaceAll('_', ' ').toUpperCase()}",
            ),
            pw.Text("Date: ${now.toString().substring(0, 16)}"),
            pw.SizedBox(height: 10),
            pw.Text(
              "Items:",
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            ),
            ...cart.entries.map(
              (e) => pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text("${e.key.name} x${e.value}"),
                  pw.Text(
                    "\$${(e.key.sellPrice * e.value).toStringAsFixed(2)}",
                  ),
                ],
              ),
            ),
            pw.Divider(),
            pw.Text("Subtotal: \$${subtotal.toStringAsFixed(2)}"),
            pw.Text("Tax: \$${tax.toStringAsFixed(2)}"),
            pw.Text("Discount: -\$${discount.toStringAsFixed(2)}"),
            pw.Text(
              "Total: \$${total.toStringAsFixed(2)}",
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
            ),
          ],
        ),
      ),
    );

    // Save PDF to temporary file
    final output = await getTemporaryDirectory();
    final file = File("${output.path}/receipt_$receiptId.pdf");
    await file.writeAsBytes(await pdf.save());

    // Share via email or other apps
    await Share.shareXFiles(
      [XFile(file.path)],
      text: "Receipt for $customerName - Total: \$${total.toStringAsFixed(2)}",
      subject: "Receipt #$receiptId",
    );
  }

  @override
  Widget build(BuildContext context) {
    final formattedTime = DateFormat('yyyy-MM-dd HH:mm').format(timestamp);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Receipt"),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            tooltip: "View Receipt History",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ReceiptHistoryScreen()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Receipt #: $receiptId",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text("Date: $formattedTime"),
            const SizedBox(height: 8),
            Text("Customer: $customerName"),
            Text(
              "Payment: ${paymentMethod.replaceAll('_', ' ').toUpperCase()}",
            ),
            const Divider(height: 24),

            const Text("Items:", style: TextStyle(fontWeight: FontWeight.bold)),
            ...cart.entries.map((entry) {
              final item = entry.key;
              final qty = entry.value;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(child: Text("${item.name} x$qty")),
                    Text("\$${(item.sellPrice * qty).toStringAsFixed(2)}"),
                  ],
                ),
              );
            }),

            const Divider(height: 24),
            Text("Subtotal: \$${subtotal.toStringAsFixed(2)}"),
            Text("Tax (15%): \$${tax.toStringAsFixed(2)}"),
            Text("Discount: -\$${discount.toStringAsFixed(2)}"),
            Text(
              "Total Paid: \$${total.toStringAsFixed(2)}",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const Spacer(),

            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Done"),
            ),
            const Spacer(),

            ElevatedButton.icon(
              onPressed: () => generateReceiptPdf(),
              icon: const Icon(Icons.print),
              label: const Text("Print Receipt"),
            ),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: () => shareReceiptPdf(),
              icon: const Icon(Icons.email),
              label: const Text("Share via Email"),
            ),
          ],
        ),
      ),
    );
  }
}
