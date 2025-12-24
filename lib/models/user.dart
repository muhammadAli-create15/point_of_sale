class User {
  final int id;
  final String name;
  final String email;
  final String? phone;
  final int storeId;
  final List<String> roles;
  final bool isActive;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    required this.storeId,
    required this.roles,
    required this.isActive,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
      storeId: json['store_id'],
      roles: List<String>.from(json['roles'] ?? []),
      isActive: json['is_active'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'store_id': storeId,
      'roles': roles,
      'is_active': isActive,
    };
  }

  bool get isOwner => roles.contains('Owner');
  bool get isManager => roles.contains('Manager');
  bool get isCashier => roles.contains('Cashier');
}
