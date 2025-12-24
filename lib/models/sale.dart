class Sale {
  final int id;
  final int customerId;
  final int userId;
  final double totalAmount;
  final double taxAmount;
  final double discountAmount;
  final double netAmount;
  final String paymentStatus;
  final String saleDate;
  final String? referenceNo;
  final List<SaleItem> items;

  Sale({
    required this.id,
    required this.customerId,
    required this.userId,
    required this.totalAmount,
    required this.taxAmount,
    required this.discountAmount,
    required this.netAmount,
    required this.paymentStatus,
    required this.saleDate,
    this.referenceNo,
    required this.items,
  });

  factory Sale.fromJson(Map<String, dynamic> json) {
    return Sale(
      id: json['id'],
      customerId: json['customer_id'],
      userId: json['user_id'],
      totalAmount: double.tryParse(json['total_amount'].toString()) ?? 0.0,
      taxAmount: double.tryParse(json['tax_amount'].toString()) ?? 0.0,
      discountAmount:
          double.tryParse(json['discount_amount'].toString()) ?? 0.0,
      netAmount: double.tryParse(json['net_amount'].toString()) ?? 0.0,
      paymentStatus: json['payment_status'],
      saleDate: json['sale_date'],
      referenceNo: json['reference_no'],
      items: (json['items'] as List<dynamic>? ?? [])
          .map((e) => SaleItem.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer_id': customerId,
      'user_id': userId,
      'total_amount': totalAmount,
      'tax_amount': taxAmount,
      'discount_amount': discountAmount,
      'net_amount': netAmount,
      'payment_status': paymentStatus,
      'sale_date': saleDate,
      'reference_no': referenceNo,
      'items': items.map((e) => e.toJson()).toList(),
    };
  }
}

class SaleItem {
  final int id;
  final int productId;
  final double quantity;
  final double unitPrice;
  final double totalPrice;

  SaleItem({
    required this.id,
    required this.productId,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
  });

  factory SaleItem.fromJson(Map<String, dynamic> json) {
    return SaleItem(
      id: json['id'],
      productId: json['product_id'],
      quantity: double.tryParse(json['quantity'].toString()) ?? 0.0,
      unitPrice: double.tryParse(json['unit_price'].toString()) ?? 0.0,
      totalPrice: double.tryParse(json['total_price'].toString()) ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'quantity': quantity,
      'unit_price': unitPrice,
      'total_price': totalPrice,
    };
  }
}
