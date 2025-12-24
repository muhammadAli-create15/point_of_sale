import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

pw.Document buildReceiptPdf(Map<String, dynamic> sale) {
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

  return pdf;
}
