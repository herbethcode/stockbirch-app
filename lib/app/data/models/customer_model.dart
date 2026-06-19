double _d(dynamic v) {
  if (v == null) return 0;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString()) ?? 0;
}

/// Mirrors the backend `CustomerSerializer`.
class Customer {
  final String id;
  final String name;
  final String? phone;
  final String? email;
  final String? address;
  final double balance; // outstanding debt (read-only)
  final double creditLimit;
  final bool isActive;

  const Customer({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    this.address,
    this.balance = 0,
    this.creditLimit = 0,
    this.isActive = true,
  });

  bool get hasDebt => balance > 0;

  factory Customer.fromJson(Map<String, dynamic> j) => Customer(
        id: j['id']?.toString() ?? '',
        name: j['name'] as String? ?? '',
        phone: j['phone'] as String?,
        email: j['email'] as String?,
        address: j['address'] as String?,
        balance: _d(j['balance']),
        creditLimit: _d(j['credit_limit']),
        isActive: j['is_active'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'phone': phone ?? '',
        'email': email ?? '',
        'address': address ?? '',
        'credit_limit': creditLimit,
        'is_active': isActive,
      };
}
