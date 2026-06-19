double _d(dynamic v) {
  if (v == null) return 0;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString()) ?? 0;
}

/// Product category — mirrors `CategorySerializer`.
class Category {
  final String id;
  final String name;
  final String? description;
  final bool isDefault;
  final bool isActive;

  const Category({
    required this.id,
    required this.name,
    this.description,
    this.isDefault = false,
    this.isActive = true,
  });

  factory Category.fromJson(Map<String, dynamic> j) => Category(
        id: j['id']?.toString() ?? '',
        name: j['name'] as String? ?? '',
        description: j['description'] as String?,
        isDefault: j['is_default'] as bool? ?? false,
        isActive: j['is_active'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'description': description ?? '',
        'is_active': isActive,
      };
}

/// Unit of measure — mirrors `UnitSerializer`.
class Unit {
  final String id;
  final String name;
  final String code;
  final bool isDefault;

  const Unit({
    required this.id,
    required this.name,
    required this.code,
    this.isDefault = false,
  });

  factory Unit.fromJson(Map<String, dynamic> j) => Unit(
        id: j['id']?.toString() ?? '',
        name: j['name'] as String? ?? '',
        code: j['code'] as String? ?? '',
        isDefault: j['is_default'] as bool? ?? false,
      );
}

/// Tax rate — mirrors `TaxSerializer`.
class Tax {
  final String id;
  final String name;
  final double rate;
  final bool isDefault;

  const Tax({
    required this.id,
    required this.name,
    this.rate = 0,
    this.isDefault = false,
  });

  factory Tax.fromJson(Map<String, dynamic> j) => Tax(
        id: j['id']?.toString() ?? '',
        name: j['name'] as String? ?? '',
        rate: _d(j['rate']),
        isDefault: j['is_default'] as bool? ?? false,
      );
}
