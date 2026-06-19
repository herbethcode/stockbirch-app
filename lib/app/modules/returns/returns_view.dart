import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../config/app_colors.dart';
import '../../data/models/sale_model.dart';
import '../../global_widgets/app_scaffold.dart';
import '../../global_widgets/date_range_bar.dart';
import '../../global_widgets/list_widgets.dart';
import '../../global_widgets/snackbars.dart';
import '../../routes/app_pages.dart';
import '../../utils/formatters.dart';
import '../../utils/server_pdf.dart';
import '../reports/report_charts.dart';
import 'returns_controller.dart';

class ReturnsView extends GetView<ReturnsController> {
  const ReturnsView({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentRoute: Routes.returns,
      title: 'Returns & Refunds'.tr,
      showBack: true,
      showBottomNav: false,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openNewReturn(context),
        icon: const Icon(Icons.assignment_return_outlined),
        label: Text('New return'.tr),
      ),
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
              hint: 'Search return or invoice…'.tr,
              onChanged: controller.onSearchChanged,
            ),
          ),
          Expanded(
            child: PaginatedListView<SaleReturn>(
              controller: controller,
              emptyMessage: 'No returns yet.'.tr,
              header: const _ReturnsStatsPanel(),
              itemBuilder: (context, r) => Card(
                child: ListTile(
                  onTap: () => _showDetail(context, r),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(r.reference,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                      ),
                      Text('- ${Formatters.money(r.refundTotal)}',
                          style: const TextStyle(
                              color: AppColors.danger,
                              fontWeight: FontWeight.w700)),
                    ],
                  ),
                  subtitle: Text(
                    '${r.saleReference ?? ''} · ${r.customerName ?? 'Walk-in'.tr}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openNewReturn(BuildContext context) => Get.bottomSheet(
        const _NewReturnSheet(),
        isScrollControlled: true,
        backgroundColor: Theme.of(context).cardColor,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      );

  void _showDetail(BuildContext context, SaleReturn r) => Get.bottomSheet(
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(r.reference, style: Theme.of(context).textTheme.titleLarge),
              if (r.createdAt != null)
                Text(
                  DateFormat('dd MMM yyyy · HH:mm')
                      .format(DateTime.parse(r.createdAt!).toLocal()),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              const Divider(height: 24),
              for (final it in r.items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                          child: Text(
                              '${it.name}  ×${Formatters.number(it.quantity)}')),
                      Text(Formatters.money(it.lineTotal)),
                    ],
                  ),
                ),
              const Divider(height: 24),
              if ((r.reason ?? '').isNotEmpty) ...[
                Text('Reason'.tr,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(r.reason!),
                const SizedBox(height: 12),
              ],
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Refund total'.tr,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(Formatters.money(r.refundTotal),
                      style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.danger)),
                ],
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () => openServerPdf(
                  '/sale-returns/${r.id}/pdf/',
                  filename: 'return-${r.reference}.pdf',
                ),
                icon: const Icon(Icons.picture_as_pdf_outlined),
                label: Text('Return PDF'.tr),
              ),
            ],
          ),
        ),
        isScrollControlled: true,
      );
}

/// Create a return: search a sale, set return quantities, give a reason.
class _NewReturnSheet extends StatefulWidget {
  const _NewReturnSheet();
  @override
  State<_NewReturnSheet> createState() => _NewReturnSheetState();
}

class _NewReturnSheetState extends State<_NewReturnSheet> {
  final controller = Get.find<ReturnsController>();
  final _reason = TextEditingController();
  List<Sale> _matches = [];
  Sale? _sale;
  final Map<String, double> _qty = {}; // productId -> return qty
  bool _searching = false;
  bool _saving = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _search(String term) async {
    setState(() => _searching = true);
    final res = await controller.searchSales(term);
    if (!mounted) return;
    setState(() {
      _matches = res;
      _searching = false;
    });
  }

  void _pick(Sale s) => setState(() {
        _sale = s;
        _matches = [];
        _qty.clear();
      });

  double get _refundTotal => _sale == null
      ? 0
      : _sale!.items.fold(
          0, (sum, it) => sum + (_qty[it.product] ?? 0) * it.unitPrice);

  Future<void> _submit() async {
    final items = <Map<String, dynamic>>[];
    for (final it in _sale?.items ?? const <SaleItem>[]) {
      final q = _qty[it.product] ?? 0;
      if (q > 0) items.add({'product': it.product, 'quantity': q});
    }
    setState(() => _saving = true);
    final ok = await controller.submit(
      saleId: _sale!.id,
      reason: _reason.text.trim(),
      items: items,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      Snack.success('Return processed.'.tr);
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('New return'.tr,
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            if (_sale == null) ...[
              TextField(
                onChanged: _search,
                decoration: InputDecoration(
                  labelText: 'Find sale by reference or customer'.tr,
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searching
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: SizedBox(
                              height: 16,
                              width: 16,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2)))
                      : null,
                ),
              ),
              const SizedBox(height: 8),
              for (final s in _matches)
                ListTile(
                  title: Text(s.reference),
                  subtitle: Text(
                      '${s.customerName ?? 'Walk-in'.tr} · ${Formatters.money(s.total)}'),
                  onTap: () => _pick(s),
                ),
            ] else ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(_sale!.reference),
                subtitle: Text(_sale!.customerName ?? 'Walk-in'.tr),
                trailing: TextButton(
                  onPressed: () => setState(() => _sale = null),
                  child: Text('Change'.tr),
                ),
              ),
              const Divider(),
              for (final it in _sale!.items) _itemRow(it),
              const SizedBox(height: 12),
              TextField(
                controller: _reason,
                decoration: InputDecoration(labelText: 'Reason'.tr),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Refund total'.tr,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text(Formatters.money(_refundTotal),
                      style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.danger)),
                ],
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _saving || _refundTotal <= 0 ? null : _submit,
                child: _saving
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.4, color: Colors.white))
                    : Text('Process return'.tr),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _itemRow(SaleItem it) {
    final max = it.quantity;
    final q = _qty[it.product] ?? 0;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(it.name,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                Text('${'sold'.tr}: ${Formatters.number(max)}',
                    style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.remove_circle_outline),
            onPressed: q <= 0
                ? null
                : () => setState(() => _qty[it.product!] = q - 1),
          ),
          Text(Formatters.number(q),
              style: const TextStyle(fontWeight: FontWeight.w600)),
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: q >= max
                ? null
                : () => setState(() => _qty[it.product!] = q + 1),
          ),
        ],
      ),
    );
  }
}

/// Returns analytics panel — mirrors the admin's `ReturnsStats`.
class _ReturnsStatsPanel extends GetView<ReturnsController> {
  const _ReturnsStatsPanel();

  static num _n(dynamic v) => v is num ? v : num.tryParse('$v') ?? 0;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final d = controller.stats.value;
      if (d == null) return const SizedBox.shrink();
      final t = (d['totals'] as Map?) ?? {};
      final trend = ((d['trend'] as List?) ?? const [])
          .map((e) {
            final dt = DateTime.tryParse('${(e as Map)['date']}');
            return (
              label: dt == null ? '' : DateFormat('MMM d').format(dt),
              value: _n(e['refund']).toDouble(),
            );
          })
          .toList();
      final byReason = ((d['by_reason'] as List?) ?? const [])
          .map((e) => (
                label: (e as Map)['reason']?.toString() ?? '—',
                value: _n(e['refund']).toDouble(),
              ))
          .toList();
      return Column(
        children: [
          StatCards(items: [
            (label: 'Returns'.tr, value: Formatters.number(_n(t['count']))),
            (label: 'Refunded'.tr, value: Formatters.money(_n(t['refund']))),
            (label: 'Cost'.tr, value: Formatters.money(_n(t['cost']))),
            (label: 'Avg refund'.tr, value: Formatters.money(_n(t['avg_refund']))),
          ]),
          const SizedBox(height: 12),
          ChartCard(title: 'Refund trend'.tr, child: ReportLineChart(points: trend)),
          const SizedBox(height: 12),
          ChartCard(title: 'By reason'.tr, child: ReportBars(points: byReason)),
          const SizedBox(height: 8),
        ],
      );
    });
  }
}
