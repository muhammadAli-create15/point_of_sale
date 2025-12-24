class InventoryMovement {
  final int id;
  final int productId;
  final int storeId;
  final String type; // e.g., 'in', 'out', 'adjustment'
  final double quantity;
  final String movementDate;
  final String? reference;
  final String? notes;

  InventoryMovement({
    required this.id,
    required this.productId,
    required this.storeId,
    required this.type,
    required this.quantity,
    required this.movementDate,
    this.reference,
    this.notes,
  });

  factory InventoryMovement.fromJson(Map<String, dynamic> json) {
    return InventoryMovement(
      id: json['id'],
      productId: json['product_id'],
      storeId: json['store_id'],
      type: json['type'],
      quantity: double.parse(json['quantity'].toString()),
      movementDate: json['movement_date'],
      reference: json['reference'],
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'store_id': storeId,
      'type': type,
      'quantity': quantity,
      'movement_date': movementDate,
      'reference': reference,
      'notes': notes,
    };
  }
}
