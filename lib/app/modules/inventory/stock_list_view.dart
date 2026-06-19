import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../../data/models/product_model.dart';
import '../../global_widgets/app_scaffold.dart';
import '../../global_widgets/list_widgets.dart';
import '../../global_widgets/snackbars.dart';
import '../../utils/formatters.dart';
import '../reports/report_charts.dart';
import 'inventory_controller.dart';

/// Product-stock list shared by Stock Levels, Stock Adjustments and Low Stock.
/// When [editable] is true, tapping a row lets the user set a new quantity.
class StockListView extends StatelessWidget {
  const StockListView({
    super.key,
    required this.route,
    required this.title,
    this.editable = false,
    this.showStats = false,
    this.emptyMessage,
  });

  final String route;
  final String title;
  final bool editable;
  final bool showStats;
  final String? emptyMessage;

  InventoryController get controller => Get.find<InventoryController>();

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentRoute: route,
      title: title.tr,
      showBack: true,
      showBottomNav: false,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SearchField(
              hint: 'Search product or SKU…'.tr,
              onChanged: controller.onSearchChanged,
            ),
          ),
          Expanded(
            child: PaginatedListView<Product>(
              controller: controller,
              emptyMessage: emptyMessage ?? 'No products.'.tr,
              header: showStats ? const _StockStatsPanel() : null,
              itemBuilder: (context, p) => Card(
                child: ListTile(
                  onTap: editable ? () => _adjust(context, p) : null,
                  title: Text(p.name,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(p.sku),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${Formatters.number(p.effectiveStock)} ${p.unit ?? ''}',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: p.isOutOfStock
                              ? AppColors.danger
                              : (p.isLowStock ? AppColors.warning : null),
                        ),
                      ),
                      if (p.isLowStock && !p.isOutOfStock)
                        Text('Low'.tr,
                            style: const TextStyle(
                                fontSize: 11, color: AppColors.warning))
                      else if (p.isOutOfStock)
                        Text('Out'.tr,
                            style: const TextStyle(
                                fontSize: 11, color: AppColors.danger))
                      else if (editable)
                        const Icon(Icons.edit_outlined, size: 16),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _adjust(BuildContext context, Product p) {
    final qtyCtl =
        TextEditingController(text: Formatters.number(p.effectiveStock));
    Get.dialog(
      AlertDialog(
        title: Text(p.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${'Current'.tr}: ${Formatters.number(p.effectiveStock)} ${p.unit ?? ''}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: qtyCtl,
              autofocus: true,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: 'New stock quantity'.tr),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: Get.back, child: Text('Cancel'.tr)),
          FilledButton(
            onPressed: () async {
              final qty = double.tryParse(qtyCtl.text.trim());
              if (qty == null) return;
              Get.back();
              final ok = await controller.adjustStock(p, qty);
              if (ok) Snack.success('Stock updated.'.tr);
            },
            child: Text('Save'.tr),
          ),
        ],
      ),
    );
  }
}

/// Inventory analytics panel — mirrors the admin's `StockCharts`.
class _StockStatsPanel extends StatefulWidget {
  const _StockStatsPanel();
  @override
  State<_StockStatsPanel> createState() => _StockStatsPanelState();
}

class _StockStatsPanelState extends State<_StockStatsPanel> {
  final controller = Get.find<InventoryController>();

  @override
  void initState() {
    super.initState();
    controller.loadStats();
  }

  static num _n(dynamic v) => v is num ? v : num.tryParse('$v') ?? 0;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final d = controller.stats.value;
      if (d == null) return const SizedBox.shrink();
      final t = (d['totals'] as Map?) ?? {};
      final byCategory = ((d['by_category'] as List?) ?? const [])
          .map((e) => (
                label: (e as Map)['category']?.toString() ?? '—',
                value: _n(e['value']).toDouble(),
              ))
          .toList();
      final top = ((d['top_products'] as List?) ?? const [])
          .take(6)
          .map((e) => (
                label: (e as Map)['name']?.toString() ?? '',
                value: _n(e['value']).toDouble(),
              ))
          .toList();
      return Column(
        children: [
          StatCards(items: [
            (label: 'Products'.tr, value: Formatters.number(_n(t['products']))),
            (label: 'Low stock'.tr, value: Formatters.number(_n(t['low']))),
            (label: 'In stock'.tr, value: Formatters.number(_n(t['ok']))),
            (label: 'Stock value'.tr, value: Formatters.money(_n(t['stock_value']))),
          ]),
          const SizedBox(height: 12),
          ChartCard(
              title: 'Stock value by category'.tr,
              child: ReportDonut(points: byCategory)),
          const SizedBox(height: 12),
          ChartCard(
              title: 'Top products by value'.tr,
              child: ReportBars(points: top)),
          const SizedBox(height: 8),
        ],
      );
    });
  }
}
