class Product {
  final int id;
  final String sku;
  final String? barcode;
  final String name;
  final String? imageUrl; // ✅ Add this line
  final String? description;
  final double costPrice;
  final double sellPrice;
  final int storeId;
  final int? categoryId;
  final Map<String, dynamic>? taxes;
  final bool trackStock;
  final int reorderLevel;
  final bool isActive;
  final int currentStock;
  final bool isLowStock;

  Product({
    required this.id,
    required this.sku,
    this.barcode,
    required this.name,
    this.description,
    required this.costPrice,
    required this.sellPrice,
    required this.storeId,
    this.categoryId,
    this.taxes,
    required this.trackStock,
    required this.reorderLevel,
    required this.isActive,
    this.currentStock = 0,
    this.isLowStock = false,
    this.imageUrl,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      // id: json['id'],
      id: int.tryParse(json['id'].toString()) ?? -1,
      //sku: json['sku'],
      sku: json['sku']?.toString() ?? '',
      barcode: json['barcode'],
      name: json['name']?.toString() ?? 'Unnamed Product',
      description: json['description'],
      costPrice: double.tryParse(json['cost_price'].toString()) ?? 0.0,
      sellPrice: double.tryParse(json['sell_price'].toString()) ?? 0.0,
      storeId: json['store_id'],
      categoryId: json['category_id'],
      taxes: json['taxes'],
      trackStock: json['track_stock'] == true || json['track_stock'] == 1,
      reorderLevel: json['reorder_level'] ?? 0,
      isActive: json['is_active'] ?? true,
      currentStock: json['current_stock'] ?? 0,
      isLowStock: json['is_low_stock'] ?? false,
      imageUrl: json['image_url'], // ✅ Add this line
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sku': sku,
      'barcode': barcode,
      'name': name,
      'description': description,
      'cost_price': costPrice,
      'sell_price': sellPrice,
      'store_id': storeId,
      'category_id': categoryId,
      'taxes': taxes,
      'track_stock': trackStock,
      'reorder_level': reorderLevel,
      'is_active': isActive,
      'current_stock': currentStock,
      'is_low_stock': isLowStock,
      'image_url': imageUrl, // ✅ Add this line
    };
  }
}
