class Store {
  final int id;
  final String name;
  final String? address;
  final String? phone;
  final String? email;
  final String? currency;

  Store({
    required this.id,
    required this.name,
    this.address,
    this.phone,
    this.email,
    this.currency,
  });

  factory Store.fromJson(Map<String, dynamic> json) {
    return Store(
      id: json['id'],
      name: json['name'],
      address: json['address'],
      phone: json['phone'],
      email: json['email'],
      currency: json['currency'] ?? 'UGX', // ✅ Default fallback
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'phone': phone,
      'email': email,
      'currency': currency,
    };
  }
}
