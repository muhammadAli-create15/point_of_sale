class Payment {
  final int id;
  final int saleId;
  final int customerId;
  final double amount;
  final String method; // e.g., cash, card, mobile_money
  final String paymentDate;
  final String? reference;
  final String? notes;

  Payment({
    required this.id,
    required this.saleId,
    required this.customerId,
    required this.amount,
    required this.method,
    required this.paymentDate,
    this.reference,
    this.notes,
  });

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'],
      saleId: json['sale_id'],
      customerId: json['customer_id'],
      amount: double.parse(json['amount'].toString()),
      method: json['method'],
      paymentDate: json['payment_date'],
      reference: json['reference'],
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sale_id': saleId,
      'customer_id': customerId,
      'amount': amount,
      'method': method,
      'payment_date': paymentDate,
      'reference': reference,
      'notes': notes,
    };
  }
}
