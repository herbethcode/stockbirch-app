import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../config/app_colors.dart';
import '../../data/models/stock_movement_model.dart';
import '../../global_widgets/app_scaffold.dart';
import '../../global_widgets/date_range_bar.dart';
import '../../global_widgets/list_widgets.dart';
import '../../routes/app_pages.dart';
import '../../utils/formatters.dart';
import '../reports/report_charts.dart';
import 'inventory_controller.dart';

class StockMovementsView extends GetView<StockMovementsController> {
  const StockMovementsView({super.key});

  static const _kinds = <String, String>{
    'PURCHASE': 'Purchase',
    'SALE': 'Sale',
    'RETURN': 'Return',
    'ADJUSTMENT': 'Adjustment',
    'OPENING': 'Opening',
    'TRANSFER': 'Transfer',
  };

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentRoute: Routes.stockMovements,
      title: 'Stock Movements'.tr,
      showBack: true,
      showBottomNav: false,
      body: Column(
        children: [
          Obx(() => DateRangeBar(
                from: controller.dateFrom.value,
                to: controller.dateTo.value,
                onChanged: controller.setDateRange,
              )),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SearchField(
              hint: 'Search product or reference…'.tr,
              onChanged: controller.onSearchChanged,
            ),
          ),
          SizedBox(
            height: 44,
            child: Obx(
              () => ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  _chip(null, 'All'.tr),
                  for (final e in _kinds.entries) _chip(e.key, e.value.tr),
                ],
              ),
            ),
          ),
          Expanded(
            child: PaginatedListView<StockMovement>(
              controller: controller,
              emptyMessage: 'No movements yet.'.tr,
              header: const _MovementStatsPanel(),
              itemBuilder: (context, m) => Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: (m.isInflow ? AppColors.success : AppColors.danger)
                        .withValues(alpha: 0.14),
                    child: Icon(
                      m.isInflow ? Icons.south_west : Icons.north_east,
                      color: m.isInflow ? AppColors.success : AppColors.danger,
                      size: 20,
                    ),
                  ),
                  title: Text(m.productName,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(
                    [
                      m.kindDisplay,
                      if ((m.reference ?? '').isNotEmpty) m.reference!,
                      _date(m.createdAt),
                    ].where((s) => s.isNotEmpty).join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Text(
                    '${m.isInflow ? '+' : '-'}${Formatters.number(m.quantity)}',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color:
                          m.isInflow ? AppColors.success : AppColors.danger,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String? kind, String label) {
    final active = controller.kind.value == kind;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(label),
        selected: active,
        onSelected: (_) => controller.setKind(kind),
      ),
    );
  }

  String _date(String? iso) {
    if (iso == null) return '';
    final dt = DateTime.tryParse(iso);
    return dt == null ? '' : DateFormat('dd MMM HH:mm').format(dt.toLocal());
  }
}

/// Movement analytics panel — mirrors the admin's `MovementCharts`.
class _MovementStatsPanel extends StatefulWidget {
  const _MovementStatsPanel();
  @override
  State<_MovementStatsPanel> createState() => _MovementStatsPanelState();
}

class _MovementStatsPanelState extends State<_MovementStatsPanel> {
  final controller = Get.find<StockMovementsController>();

  static const _kindLabels = <String, String>{
    'PURCHASE': 'Purchase',
    'SALE': 'Sale',
    'RETURN': 'Return',
    'ADJUSTMENT': 'Adjustment',
    'OPENING': 'Opening',
    'TRANSFER': 'Transfer',
  };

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
      final byKind = ((d['by_kind'] as List?) ?? const [])
          .map((e) {
            final k = (e as Map)['kind']?.toString() ?? '';
            return (
              label: (_kindLabels[k] ?? k).tr,
              value: _n(e['quantity']).toDouble(),
            );
          })
          .toList();
      return Column(
        children: [
          StatCards(items: [
            (label: 'Movements'.tr, value: Formatters.number(_n(t['movements']))),
            (label: 'In'.tr, value: Formatters.number(_n(t['in']))),
            (label: 'Out'.tr, value: Formatters.number(_n(t['out']))),
            (label: 'Net'.tr, value: Formatters.number(_n(t['net']))),
          ]),
          const SizedBox(height: 12),
          ChartCard(title: 'By movement type'.tr, child: ReportDonut(points: byKind)),
          const SizedBox(height: 8),
        ],
      );
    });
  }
}
