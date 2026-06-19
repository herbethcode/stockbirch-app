/// A shop / branch — mirrors `ShopSerializer`.
class Shop {
  final String id;
  final String? company;
  final String name;
  final String? code;
  final String? address;
  final String? phone;
  final bool isActive;

  const Shop({
    required this.id,
    this.company,
    required this.name,
    this.code,
    this.address,
    this.phone,
    this.isActive = true,
  });

  factory Shop.fromJson(Map<String, dynamic> j) => Shop(
        id: j['id']?.toString() ?? '',
        company: j['company']?.toString(),
        name: j['name'] as String? ?? '',
        code: j['code'] as String?,
        address: j['address'] as String?,
        phone: j['phone'] as String?,
        isActive: j['is_active'] as bool? ?? true,
      );

  /// Writable fields for create/update. `company` is only sent by Super Admins
  /// (tenants' shops inherit their own company server-side).
  Map<String, dynamic> toJson() => {
        'name': name,
        'code': code ?? '',
        'address': address ?? '',
        'phone': phone ?? '',
        'is_active': isActive,
        if (company != null) 'company': company,
      };
}
