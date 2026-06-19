import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../config/app_colors.dart';
import '../../global_widgets/app_scaffold.dart';
import '../../global_widgets/date_range_bar.dart';
import '../../global_widgets/list_widgets.dart';
import '../../utils/formatters.dart';
import 'report_charts.dart';
import 'reports_controller.dart';

class ReportView extends StatelessWidget {
  const ReportView({
    super.key,
    required this.kind,
    required this.route,
    required this.title,
  });

  final ReportKind kind;
  final String route;
  final String title;

  ReportController get controller => Get.find<ReportController>();

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentRoute: route,
      title: title.tr,
      showBack: true,
      showBottomNav: false,
      body: Column(
        children: [
          if (controller.supportsDateRange)
            Obx(() => DateRangeBar(
                  from: controller.from.value,
                  to: controller.to.value,
                  onChanged: controller.setRange,
                )),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              if (controller.error.value != null) {
                return StatusPlaceholder(
                  icon: Icons.cloud_off,
                  message: controller.error.value!,
                  retryLabel: 'Retry'.tr,
                  onRetry: controller.load,
                );
              }
              final d = controller.data.value ?? {};
              return RefreshIndicator(
                onRefresh: controller.load,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: _sections(context, d),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  num _n(dynamic v) => v is num ? v : num.tryParse('$v') ?? 0;

  List<Widget> _sections(BuildContext context, Map<String, dynamic> d) {
    switch (kind) {
      case ReportKind.sales:
      case ReportKind.advancedSales:
        return _salesSections(context, d);
      case ReportKind.inventory:
        return _inventorySections(context, d);
      case ReportKind.profitLoss:
        return _profitLossSections(context, d);
      case ReportKind.customers:
        return _customerSections(context, d);
    }
  }

  // --- Sales ---------------------------------------------------------------
  List<Widget> _salesSections(BuildContext context, Map<String, dynamic> d) {
    final t = (d['totals'] as Map?) ?? {};
    return [
      _statGrid([
        _Stat('Orders'.tr, Formatters.number(_n(t['orders']))),
        _Stat('Revenue'.tr, Formatters.money(_n(t['revenue']))),
        _Stat('Tax'.tr, Formatters.money(_n(t['tax']))),
        _Stat('Avg order'.tr, Formatters.money(_n(t['avg_order']))),
      ]),
      const SizedBox(height: 16),
      _chartCard(context, 'Revenue trend',
          ReportLineChart(points: _trend(d['trend'], 'total'))),
      const SizedBox(height: 16),
      _chartCard(
          context,
          'By payment method',
          ReportDonut(
              points: _named(d['by_method'], 'label', 'total',
                  fallbackLabel: 'method'))),
      const SizedBox(height: 16),
      _listCard(context, 'By payment method', (d['by_method'] as List?) ?? [],
          (m) => _kv((m as Map)['label']?.toString() ?? m['method'].toString(),
              '${Formatters.money(_n(m['total']))}  (${m['count']})')),
    ];
  }

  // --- Inventory -----------------------------------------------------------
  List<Widget> _inventorySections(BuildContext context, Map<String, dynamic> d) {
    final t = (d['totals'] as Map?) ?? {};
    return [
      _statGrid([
        _Stat('Products'.tr, Formatters.number(_n(t['products']))),
        _Stat('Low'.tr, Formatters.number(_n(t['low']))),
        _Stat('OK'.tr, Formatters.number(_n(t['ok']))),
        _Stat('Stock value'.tr, Formatters.money(_n(t['stock_value']))),
      ]),
      const SizedBox(height: 16),
      _chartCard(
          context,
          'Top products by value',
          ReportBars(
              points: _named(d['top_products'], 'name', 'value', take: 6))),
      const SizedBox(height: 16),
      _chartCard(context, 'Stock value by category',
          ReportDonut(points: _named(d['by_category'], 'category', 'value'))),
      const SizedBox(height: 16),
      _listCard(context, 'By category', (d['by_category'] as List?) ?? [],
          (c) => _kv((c as Map)['category']?.toString() ?? '',
              Formatters.money(_n(c['value'])))),
    ];
  }

  // --- Profit & Loss -------------------------------------------------------
  List<Widget> _profitLossSections(BuildContext context, Map<String, dynamic> d) {
    final pl = (d['profit_loss'] as Map?) ?? {};
    return [
      _statGrid([
        _Stat('Income'.tr, Formatters.money(_n(pl['income_total']))),
        _Stat('Expenses'.tr, Formatters.money(_n(pl['expense_total']))),
        _Stat('Net profit'.tr, Formatters.money(_n(pl['net_profit']))),
      ]),
      const SizedBox(height: 16),
      _chartCard(
          context,
          'Income vs Expenses',
          ReportBars(points: [
            (label: 'Income'.tr, value: _n(pl['income_total']).toDouble()),
            (label: 'Expenses'.tr, value: _n(pl['expense_total']).toDouble()),
            (label: 'Net'.tr, value: _n(pl['net_profit']).toDouble()),
          ])),
      const SizedBox(height: 16),
      _listCard(context, 'Income', (pl['income'] as List?) ?? [],
          (e) => _kv((e as Map)['name']?.toString() ?? '',
              Formatters.money(_n(e['amount'])))),
      const SizedBox(height: 16),
      _listCard(context, 'Expenses', (pl['expenses'] as List?) ?? [],
          (e) => _kv((e as Map)['name']?.toString() ?? '',
              Formatters.money(_n(e['amount'])))),
    ];
  }

  // --- Customer analytics --------------------------------------------------
  List<Widget> _customerSections(BuildContext context, Map<String, dynamic> d) {
    final sales = (d['sales'] as Map?) ?? {};
    return [
      _statGrid([
        _Stat('Total sales'.tr, Formatters.money(_n(sales['total']))),
        _Stat('Orders'.tr, Formatters.number(_n(sales['count']))),
        _Stat('Today'.tr, Formatters.money(_n(sales['today_total']))),
      ]),
      const SizedBox(height: 16),
      _chartCard(context, 'Sales trend',
          ReportLineChart(points: _trend(sales['trend'], 'total'))),
      const SizedBox(height: 16),
      _chartCard(
          context,
          'Top customers',
          ReportBars(
              points: _named(d['top_customers'], 'name', 'total', take: 6))),
      const SizedBox(height: 16),
      _listCard(context, 'Top customers', (d['top_customers'] as List?) ?? [],
          (c) => _kv((c as Map)['name']?.toString() ?? '',
              '${Formatters.money(_n(c['total']))}  (${c['count']})')),
      const SizedBox(height: 16),
      _listCard(context, 'Top products', (d['top_products'] as List?) ?? [],
          (p) => _kv((p as Map)['name']?.toString() ?? '',
              Formatters.money(_n(p['revenue'])))),
    ];
  }

  // --- chart data helpers --------------------------------------------------

  /// Build line-chart points from a trend array of `{date, <valueKey>}`.
  List<ChartPoint> _trend(dynamic raw, String valueKey) {
    final list = (raw as List?) ?? const [];
    return [
      for (final e in list)
        (
          label: _shortDate((e as Map)['date']?.toString()),
          value: _n(e[valueKey]).toDouble(),
        ),
    ];
  }

  /// Build chart points from a list of `{labelKey, valueKey}` maps.
  List<ChartPoint> _named(dynamic raw, String labelKey, String valueKey,
      {int? take, String? fallbackLabel}) {
    var list = ((raw as List?) ?? const []).cast<dynamic>();
    if (take != null && list.length > take) list = list.sublist(0, take);
    return [
      for (final e in list)
        (
          label: ((e as Map)[labelKey] ??
                  (fallbackLabel == null ? '' : e[fallbackLabel]) ??
                  '')
              .toString(),
          value: _n(e[valueKey]).toDouble(),
        ),
    ];
  }

  String _shortDate(String? iso) {
    final dt = iso == null ? null : DateTime.tryParse(iso);
    return dt == null ? (iso ?? '') : DateFormat('MMM d').format(dt);
  }

  Widget _chartCard(BuildContext context, String title, Widget chart) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title.tr,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              chart,
            ],
          ),
        ),
      );

  // --- shared widgets ------------------------------------------------------
  Widget _statGrid(List<_Stat> stats) => GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        childAspectRatio: 2.4,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        children: stats
            .map((s) => Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(s.label,
                            style: const TextStyle(
                                color: AppColors.secondary, fontSize: 12)),
                        const SizedBox(height: 4),
                        Text(s.value,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontWeight: FontWeight.w700, fontSize: 18)),
                      ],
                    ),
                  ),
                ))
            .toList(),
      );

  Widget _listCard(BuildContext context, String title, List<dynamic> items,
          Widget Function(dynamic) row) =>
      Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title.tr,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
              const Divider(),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text('No data.'.tr,
                      style: const TextStyle(color: AppColors.secondary)),
                )
              else
                ...items.map(row),
            ],
          ),
        ),
      );

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(child: Text(k, maxLines: 1, overflow: TextOverflow.ellipsis)),
            Text(v, style: const TextStyle(fontWeight: FontWeight.w600)),
          ],
        ),
      );
}

class _Stat {
  const _Stat(this.label, this.value);
  final String label;
  final String value;
}
