double _d(dynamic v) {
  if (v == null) return 0;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString()) ?? 0;
}

/// A single entry in the stock ledger — mirrors `StockMovementSerializer`.
/// `kind` is one of PURCHASE, SALE, RETURN, ADJUSTMENT, OPENING, TRANSFER.
class StockMovement {
  final String id;
  final String? product;
  final String productName;
  final String productSku;
  final String? shop;
  final String? shopName;
  final String kind;
  final String kindDisplay;
  final double quantity;
  final double unitCost;
  final double? balanceAfter;
  final String? reference;
  final String? note;
  final String? createdAt;

  const StockMovement({
    required this.id,
    this.product,
    this.productName = '',
    this.productSku = '',
    this.shop,
    this.shopName,
    this.kind = '',
    this.kindDisplay = '',
    this.quantity = 0,
    this.unitCost = 0,
    this.balanceAfter,
    this.reference,
    this.note,
    this.createdAt,
  });

  /// In-flows add stock; SALE / TRANSFER are out-flows.
  bool get isInflow => !(kind == 'SALE' || kind == 'TRANSFER');

  factory StockMovement.fromJson(Map<String, dynamic> j) => StockMovement(
        id: j['id']?.toString() ?? '',
        product: j['product']?.toString(),
        productName: j['product_name'] as String? ?? '',
        productSku: j['product_sku'] as String? ?? '',
        shop: j['shop']?.toString(),
        shopName: j['shop_name'] as String?,
        kind: j['kind'] as String? ?? '',
        kindDisplay: j['kind_display'] as String? ?? '',
        quantity: _d(j['quantity']),
        unitCost: _d(j['unit_cost']),
        balanceAfter:
            j['balance_after'] == null ? null : _d(j['balance_after']),
        reference: j['reference'] as String?,
        note: j['note'] as String?,
        createdAt: j['created_at'] as String?,
      );
}
