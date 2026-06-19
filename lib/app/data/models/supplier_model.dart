/// Mirrors the backend `SupplierSerializer`.
class Supplier {
  final String id;
  final String name;
  final String? phone;
  final String? email;
  final String? address;
  final bool isActive;

  const Supplier({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    this.address,
    this.isActive = true,
  });

  factory Supplier.fromJson(Map<String, dynamic> j) => Supplier(
        id: j['id']?.toString() ?? '',
        name: j['name'] as String? ?? '',
        phone: j['phone'] as String?,
        email: j['email'] as String?,
        address: j['address'] as String?,
        isActive: j['is_active'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'phone': phone ?? '',
        'email': email ?? '',
        'address': address ?? '',
        'is_active': isActive,
      };
}
