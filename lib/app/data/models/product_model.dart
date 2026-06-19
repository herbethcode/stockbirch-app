/// Parse a DRF decimal (returned as a string) into a double.
double _d(dynamic v) {
  if (v == null) return 0;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString()) ?? 0;
}

double? _dn(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString());
}

/// An extra selling unit (e.g. Dozen = 12, Crate = 24) — mirrors `ProductUnit`.
class ProductUnit {
  final String id;
  final String? unit; // Unit FK id
  final String unitCode;
  final String name;
  final double factor;
  final double price;
  final bool isBase;

  const ProductUnit({
    required this.id,
    this.unit,
    this.unitCode = '',
    this.name = '',
    this.factor = 1,
    this.price = 0,
    this.isBase = false,
  });

  factory ProductUnit.fromJson(Map<String, dynamic> j) => ProductUnit(
        id: j['id']?.toString() ?? '',
        unit: j['unit']?.toString(),
        unitCode: j['unit_code'] as String? ?? '',
        name: j['name'] as String? ?? '',
        factor: _d(j['factor']),
        price: _d(j['price']),
        isBase: j['is_base'] as bool? ?? false,
      );
}

/// Mirrors the backend `ProductSerializer`.
class Product {
  final String id;
  final String sku;
  final String name;
  final String? description;
  final String? image;
  final String? category;
  final String? categoryName;
  final double price;
  final double cost;
  final String? unit;
  final String? baseUnit;
  final String? baseUnitCode;
  final String? tax;
  final String? taxName;
  final double? taxRate;
  final List<ProductUnit> units;
  final double stockQuantity;
  final double reorderLevel;
  final bool isLowStock;
  final double? shopStock;
  final bool? shopIsLowStock;
  final bool isActive;

  const Product({
    required this.id,
    required this.sku,
    required this.name,
    this.description,
    this.image,
    this.category,
    this.categoryName,
    this.price = 0,
    this.cost = 0,
    this.unit,
    this.baseUnit,
    this.baseUnitCode,
    this.tax,
    this.taxName,
    this.taxRate,
    this.units = const [],
    this.stockQuantity = 0,
    this.reorderLevel = 0,
    this.isLowStock = false,
    this.shopStock,
    this.shopIsLowStock,
    this.isActive = true,
  });

  /// Stock relevant to the current view: per-shop when present, else total.
  double get effectiveStock => shopStock ?? stockQuantity;
  bool get isOutOfStock => effectiveStock <= 0;

  factory Product.fromJson(Map<String, dynamic> j) => Product(
        id: j['id']?.toString() ?? '',
        sku: j['sku'] as String? ?? '',
        name: j['name'] as String? ?? '',
        description: j['description'] as String?,
        image: j['image'] as String?,
        category: j['category']?.toString(),
        categoryName: j['category_name'] as String?,
        price: _d(j['price']),
        cost: _d(j['cost']),
        unit: j['unit'] as String?,
        baseUnit: j['base_unit']?.toString(),
        baseUnitCode: j['base_unit_code'] as String?,
        tax: j['tax']?.toString(),
        taxName: j['tax_name'] as String?,
        taxRate: _dn(j['tax_rate']),
        units: (j['units'] as List? ?? const [])
            .map((e) => ProductUnit.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        stockQuantity: _d(j['stock_quantity']),
        reorderLevel: _d(j['reorder_level']),
        isLowStock: j['is_low_stock'] as bool? ?? false,
        shopStock: _dn(j['shop_stock']),
        shopIsLowStock: j['shop_is_low_stock'] as bool?,
        isActive: j['is_active'] as bool? ?? true,
      );

  /// Payload for create/update (only the writable fields).
  Map<String, dynamic> toJson() => {
        'sku': sku,
        'name': name,
        'description': description ?? '',
        if (category != null) 'category': category,
        'price': price,
        'cost': cost,
        if (baseUnit != null) 'base_unit': baseUnit,
        if (tax != null) 'tax': tax,
        'stock_quantity': stockQuantity,
        'reorder_level': reorderLevel,
        'is_active': isActive,
      };
}
