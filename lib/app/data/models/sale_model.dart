double _d(dynamic v) {
  if (v == null) return 0;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString()) ?? 0;
}

/// A line on a sale — mirrors `SaleItemSerializer`.
class SaleItem {
  final String id;
  final String? product;
  final String name;
  final double quantity;
  final String unitName;
  final double unitPrice;
  final double lineTotal;
  final double taxAmount;

  const SaleItem({
    required this.id,
    this.product,
    required this.name,
    this.quantity = 0,
    this.unitName = '',
    this.unitPrice = 0,
    this.lineTotal = 0,
    this.taxAmount = 0,
  });

  factory SaleItem.fromJson(Map<String, dynamic> j) => SaleItem(
        id: j['id']?.toString() ?? '',
        product: j['product']?.toString(),
        name: j['name'] as String? ?? '',
        quantity: _d(j['quantity']),
        unitName: j['unit_name'] as String? ?? '',
        unitPrice: _d(j['unit_price']),
        lineTotal: _d(j['line_total']),
        taxAmount: _d(j['tax_amount']),
      );
}

/// A line on a sale return — mirrors `SaleReturnItemSerializer`.
class SaleReturnItem {
  final String id;
  final String? product;
  final String name;
  final double quantity;
  final double unitPrice;
  final double lineTotal;

  const SaleReturnItem({
    required this.id,
    this.product,
    this.name = '',
    this.quantity = 0,
    this.unitPrice = 0,
    this.lineTotal = 0,
  });

  factory SaleReturnItem.fromJson(Map<String, dynamic> j) => SaleReturnItem(
        id: j['id']?.toString() ?? '',
        product: j['product']?.toString(),
        name: j['name'] as String? ?? '',
        quantity: _d(j['quantity']),
        unitPrice: _d(j['unit_price']),
        lineTotal: _d(j['line_total']),
      );
}

/// A returned/refunded sale — mirrors `SaleReturnSerializer`.
class SaleReturn {
  final String id;
  final String reference;
  final String? sale;
  final String? saleReference;
  final String? customerName;
  final String? reason;
  final double refundTotal;
  final double costTotal;
  final List<SaleReturnItem> items;
  final String? createdAt;

  const SaleReturn({
    required this.id,
    required this.reference,
    this.sale,
    this.saleReference,
    this.customerName,
    this.reason,
    this.refundTotal = 0,
    this.costTotal = 0,
    this.items = const [],
    this.createdAt,
  });

  factory SaleReturn.fromJson(Map<String, dynamic> j) => SaleReturn(
        id: j['id']?.toString() ?? '',
        reference: j['reference'] as String? ?? '',
        sale: j['sale']?.toString(),
        saleReference: j['sale_reference'] as String?,
        customerName: j['customer_name'] as String?,
        reason: j['reason'] as String?,
        refundTotal: _d(j['refund_total']),
        costTotal: _d(j['cost_total']),
        items: (j['items'] as List? ?? const [])
            .map((e) =>
                SaleReturnItem.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        createdAt: j['created_at'] as String?,
      );
}

/// A completed/pending sale — mirrors `SaleSerializer`.
class Sale {
  final String id;
  final String reference;
  final String? shop;
  final String? shopName;
  final String? shopAddress;
  final String? shopPhone;
  final String? companyLogo;
  final String? customer;
  final String? customerName;
  final double subtotal;
  final double discount;
  final double tax;
  final double total;
  final double amountPaid;
  final String paymentMethod;
  final String paymentMethodDisplay;
  final String status;
  final String statusDisplay;
  final String? note;
  final List<SaleItem> items;
  final String? createdAt;

  const Sale({
    required this.id,
    required this.reference,
    this.shop,
    this.shopName,
    this.shopAddress,
    this.shopPhone,
    this.companyLogo,
    this.customer,
    this.customerName,
    this.subtotal = 0,
    this.discount = 0,
    this.tax = 0,
    this.total = 0,
    this.amountPaid = 0,
    this.paymentMethod = '',
    this.paymentMethodDisplay = '',
    this.status = '',
    this.statusDisplay = '',
    this.note,
    this.items = const [],
    this.createdAt,
  });

  factory Sale.fromJson(Map<String, dynamic> j) => Sale(
        id: j['id']?.toString() ?? '',
        reference: j['reference'] as String? ?? '',
        shop: j['shop']?.toString(),
        shopName: j['shop_name'] as String?,
        shopAddress: j['shop_address'] as String?,
        shopPhone: j['shop_phone'] as String?,
        companyLogo: j['company_logo'] as String?,
        customer: j['customer']?.toString(),
        customerName: j['customer_name'] as String?,
        subtotal: _d(j['subtotal']),
        discount: _d(j['discount']),
        tax: _d(j['tax']),
        total: _d(j['total']),
        amountPaid: _d(j['amount_paid']),
        paymentMethod: j['payment_method'] as String? ?? '',
        paymentMethodDisplay: j['payment_method_display'] as String? ?? '',
        status: j['status'] as String? ?? '',
        statusDisplay: j['status_display'] as String? ?? '',
        note: j['note'] as String?,
        items: (j['items'] as List? ?? const [])
            .map((e) => SaleItem.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        createdAt: j['created_at'] as String?,
      );
}
