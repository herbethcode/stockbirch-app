double _d(dynamic v) {
  if (v == null) return 0;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString()) ?? 0;
}

/// A line on a purchase order — mirrors `PurchaseItemSerializer`.
class PurchaseItem {
  final String id;
  final String? product;
  final String name;
  final double quantity;
  final String unitName;
  final double unitCost;
  final double lineTotal;

  const PurchaseItem({
    required this.id,
    this.product,
    this.name = '',
    this.quantity = 0,
    this.unitName = '',
    this.unitCost = 0,
    this.lineTotal = 0,
  });

  factory PurchaseItem.fromJson(Map<String, dynamic> j) => PurchaseItem(
        id: j['id']?.toString() ?? '',
        product: j['product']?.toString(),
        name: j['name'] as String? ?? '',
        quantity: _d(j['quantity']),
        unitName: j['unit_name'] as String? ?? '',
        unitCost: _d(j['unit_cost']),
        lineTotal: _d(j['line_total']),
      );
}

/// An approval action recorded against a purchase — `PurchaseApprovalSerializer`.
class PurchaseApproval {
  final String id;
  final String? levelName;
  final String? approverName;
  final String action;
  final String actionDisplay;
  final String? comment;
  final String? createdAt;

  const PurchaseApproval({
    required this.id,
    this.levelName,
    this.approverName,
    this.action = '',
    this.actionDisplay = '',
    this.comment,
    this.createdAt,
  });

  factory PurchaseApproval.fromJson(Map<String, dynamic> j) => PurchaseApproval(
        id: j['id']?.toString() ?? '',
        levelName: j['level_name'] as String?,
        approverName: j['approver_name'] as String?,
        action: j['action'] as String? ?? '',
        actionDisplay: j['action_display'] as String? ?? '',
        comment: j['comment'] as String?,
        createdAt: j['created_at'] as String?,
      );
}

/// A purchase order — mirrors `PurchaseSerializer`.
class Purchase {
  final String id;
  final String reference;
  final String? shop;
  final String? shopName;
  final String? supplier;
  final String? supplierName;
  final double total;
  final String? note;
  final String status;
  final String statusDisplay;
  final String? currentLevelName;
  final String? createdByName;
  final bool canApprove;
  final List<PurchaseItem> items;
  final List<PurchaseApproval> approvals;
  final String? createdAt;

  const Purchase({
    required this.id,
    required this.reference,
    this.shop,
    this.shopName,
    this.supplier,
    this.supplierName,
    this.total = 0,
    this.note,
    this.status = '',
    this.statusDisplay = '',
    this.currentLevelName,
    this.createdByName,
    this.canApprove = false,
    this.items = const [],
    this.approvals = const [],
    this.createdAt,
  });

  factory Purchase.fromJson(Map<String, dynamic> j) => Purchase(
        id: j['id']?.toString() ?? '',
        reference: j['reference'] as String? ?? '',
        shop: j['shop']?.toString(),
        shopName: j['shop_name'] as String?,
        supplier: j['supplier']?.toString(),
        supplierName: j['supplier_name'] as String?,
        total: _d(j['total']),
        note: j['note'] as String?,
        status: j['status'] as String? ?? '',
        statusDisplay: j['status_display'] as String? ?? '',
        currentLevelName: j['current_level_name'] as String?,
        createdByName: j['created_by_name'] as String?,
        canApprove: j['can_approve'] as bool? ?? false,
        items: (j['items'] as List? ?? const [])
            .map((e) => PurchaseItem.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        approvals: (j['approvals'] as List? ?? const [])
            .map((e) =>
                PurchaseApproval.fromJson((e as Map).cast<String, dynamic>()))
            .toList(),
        createdAt: j['created_at'] as String?,
      );
}

/// An approval-chain level — mirrors `ApprovalLevelSerializer`.
class ApprovalLevel {
  final String id;
  final String name;
  final int level;
  final double minAmount;
  final List<String> approvers;
  final List<String> approverNames;
  final bool isActive;

  const ApprovalLevel({
    required this.id,
    required this.name,
    this.level = 1,
    this.minAmount = 0,
    this.approvers = const [],
    this.approverNames = const [],
    this.isActive = true,
  });

  factory ApprovalLevel.fromJson(Map<String, dynamic> j) => ApprovalLevel(
        id: j['id']?.toString() ?? '',
        name: j['name'] as String? ?? '',
        level: (j['level'] as num?)?.toInt() ?? 1,
        minAmount: _d(j['min_amount']),
        approvers: (j['approvers'] as List? ?? const [])
            .map((e) => e.toString())
            .toList(),
        approverNames: (j['approver_names'] as List? ?? const [])
            .map((e) => e.toString())
            .toList(),
        isActive: j['is_active'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'level': level,
        'min_amount': minAmount,
        'approvers': approvers,
        'is_active': isActive,
      };
}
