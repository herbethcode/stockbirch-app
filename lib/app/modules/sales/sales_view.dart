import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../config/app_colors.dart';
import '../../config/app_config.dart';
import '../../data/models/sale_model.dart';
import '../../data/services/printer_service.dart';
import '../../global_widgets/app_scaffold.dart';
import '../../global_widgets/date_range_bar.dart';
import '../../global_widgets/list_widgets.dart';
import '../../global_widgets/snackbars.dart';
import '../../routes/app_pages.dart';
import '../../utils/formatters.dart';
import '../../utils/server_pdf.dart';
import '../reports/report_charts.dart';
import 'sales_controller.dart';

Color statusColor(String status) {
  switch (status.toLowerCase()) {
    case 'paid':
      return AppColors.success;
    case 'pending':
      return AppColors.warning;
    case 'unpaid':
    case 'failed':
      return AppColors.danger;
    case 'refunded':
      return AppColors.secondary;
    default:
      return AppColors.info;
  }
}

String _formatDate(String? iso) {
  if (iso == null) return '';
  final dt = DateTime.tryParse(iso);
  if (dt == null) return iso;
  return DateFormat('dd MMM yyyy · HH:mm').format(dt.toLocal());
}

class SalesView extends GetView<SalesController> {
  const SalesView({
    super.key,
    this.route = Routes.sales,
    this.title = 'All Sales',
    this.showStats = false,
    this.showBack = false,
  });

  /// The route this instance represents (All Sales vs Invoices).
  final String route;
  final String title;

  /// Show a totals strip above the list (used by the Invoices screen).
  final bool showStats;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentRoute: route,
      title: title.tr,
      showBack: showBack,
      showBottomNav: !showBack,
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
              hint: 'Search invoice or customer…'.tr,
              onChanged: controller.onSearchChanged,
            ),
          ),
          Expanded(
            child: PaginatedListView<Sale>(
              controller: controller,
              emptyMessage: 'No records found.'.tr,
              header: showStats ? const _SalesStatsPanel() : null,
              itemBuilder: (context, s) => _SaleTile(sale: s),
            ),
          ),
        ],
      ),
    );
  }
}

/// Sales analytics panel shown atop the Invoices screen — mirrors the admin's
/// `SalesStats` (totals + revenue trend + payment-method mix).
class _SalesStatsPanel extends StatefulWidget {
  const _SalesStatsPanel();
  @override
  State<_SalesStatsPanel> createState() => _SalesStatsPanelState();
}

class _SalesStatsPanelState extends State<_SalesStatsPanel> {
  final controller = Get.find<SalesController>();

  @override
  void initState() {
    super.initState();
    controller.loadStats();
  }

  num _n(dynamic v) => v is num ? v : num.tryParse('$v') ?? 0;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final d = controller.stats.value;
      if (d == null) return const SizedBox.shrink();
      final t = (d['totals'] as Map?) ?? {};
      final trend = ((d['trend'] as List?) ?? const [])
          .map((e) => (
                label: _shortDate((e as Map)['date']?.toString()),
                value: _n(e['total']).toDouble(),
              ))
          .toList();
      final byMethod = ((d['by_method'] as List?) ?? const [])
          .map((e) => (
                label: (e as Map)['label']?.toString() ??
                    e['method']?.toString() ??
                    '',
                value: _n(e['total']).toDouble(),
              ))
          .toList();
      return Column(
        children: [
          StatCards(items: [
            (label: 'Orders'.tr, value: Formatters.number(_n(t['orders']))),
            (label: 'Revenue'.tr, value: Formatters.money(_n(t['revenue']))),
            (label: 'Tax'.tr, value: Formatters.money(_n(t['tax']))),
            (label: 'Avg order'.tr, value: Formatters.money(_n(t['avg_order']))),
          ]),
          const SizedBox(height: 12),
          ChartCard(title: 'Revenue trend'.tr, child: ReportLineChart(points: trend)),
          const SizedBox(height: 12),
          ChartCard(
              title: 'By payment method'.tr,
              child: ReportDonut(points: byMethod)),
          const SizedBox(height: 8),
        ],
      );
    });
  }

  String _shortDate(String? iso) {
    final dt = iso == null ? null : DateTime.tryParse(iso);
    return dt == null ? (iso ?? '') : DateFormat('MMM d').format(dt);
  }
}

class _SaleTile extends StatelessWidget {
  const _SaleTile({required this.sale});
  final Sale sale;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = statusColor(sale.status);
    return Card(
      child: ListTile(
        onTap: () => _showDetail(context, sale),
        title: Row(
          children: [
            Expanded(
              child: Text(sale.reference,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ),
            Text(Formatters.money(sale.total),
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${sale.customerName ?? 'Walk-in'.tr} · ${_formatDate(sale.createdAt)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ),
              _StatusChip(label: sale.statusDisplay, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
            color: color, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}

void _showDetail(BuildContext context, Sale sale) {
  Get.bottomSheet(
    DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.95,
      builder: (context, scrollController) => Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: ListView(
          controller: scrollController,
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(sale.reference,
                    style: Theme.of(context).textTheme.titleLarge),
                _StatusChip(
                    label: sale.statusDisplay,
                    color: statusColor(sale.status)),
              ],
            ),
            const SizedBox(height: 4),
            Text(_formatDate(sale.createdAt),
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 16),
            _row('Customer'.tr, sale.customerName ?? 'Walk-in'.tr),
            _row('Payment'.tr, sale.paymentMethodDisplay),
            const Divider(height: 24),
            ...sale.items.map(
              (it) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${it.name}  ×${Formatters.number(it.quantity)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(Formatters.money(it.lineTotal)),
                  ],
                ),
              ),
            ),
            const Divider(height: 24),
            _row('Subtotal'.tr, Formatters.money(sale.subtotal)),
            if (sale.discount > 0)
              _row('Discount'.tr, '- ${Formatters.money(sale.discount)}'),
            _row('Tax'.tr, Formatters.money(sale.tax)),
            const SizedBox(height: 6),
            _row('Total'.tr, Formatters.money(sale.total), bold: true),
            const SizedBox(height: 20),
            Text('Receipt'.tr,
                style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _ReceiptAction(
                    icon: Icons.receipt_long_outlined,
                    label: 'View'.tr,
                    onTap: () => Get.to(() => _ReceiptPreviewScreen(sale: sale)),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ReceiptAction(
                    icon: Icons.picture_as_pdf_outlined,
                    label: 'PDF'.tr,
                    onTap: () => openServerPdf(
                      '/sales/${sale.id}/receipt/',
                      filename: 'receipt-${sale.reference}.pdf',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _ReceiptAction(
                    icon: Icons.print_outlined,
                    label: 'Thermal'.tr,
                    onTap: () => _printThermal(sale),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
    isScrollControlled: true,
  );
}

Widget _row(String label, String value, {bool bold = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: TextStyle(
                fontWeight: bold ? FontWeight.w700 : FontWeight.w500),
          ),
        ],
      ),
    );

/// A compact, stacked icon+label button used for the receipt format options.
class _ReceiptAction extends StatelessWidget {
  const _ReceiptAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 22),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}

/// Print a sale to the configured thermal printer. Asks for confirmation first,
/// and guides the user to set up a printer when none is configured.
Future<void> _printThermal(Sale sale) async {
  if (sale.status.toLowerCase() == 'pending') {
    Snack.info('Pending sales can\'t be printed.'.tr);
    return;
  }
  if (!Get.isRegistered<PrinterService>()) {
    Snack.error('No printer configured.'.tr);
    return;
  }
  final printer = Get.find<PrinterService>();
  if (printer.selected.value == null) {
    Snack.info(
      'Set up a thermal printer first.'.tr,
      title: 'No printer'.tr,
    );
    Get.toNamed(Routes.printers);
    return;
  }

  final printerName = printer.selected.value?.name ?? '';
  final confirmed = await Get.dialog<bool>(
    AlertDialog(
      title: Text('Print receipt?'.tr),
      content: Text(printerName.isEmpty
          ? 'Print receipt @ref to the thermal printer?'
              .trParams({'ref': sale.reference})
          : 'Print receipt @ref to @printer?'
              .trParams({'ref': sale.reference, 'printer': printerName})),
      actions: [
        TextButton(
          onPressed: () => Get.back(result: false),
          child: Text('No'.tr),
        ),
        FilledButton(
          onPressed: () => Get.back(result: true),
          child: Text('Yes, print'.tr),
        ),
      ],
    ),
  );
  if (confirmed != true) return;

  final ok = await printer.printReceipt(
    reference: sale.reference,
    items: sale.items
        .map((it) => ReceiptItem(it.name, it.quantity, it.lineTotal))
        .toList(),
    subtotal: sale.subtotal,
    total: sale.total,
    discount: sale.discount,
    tax: sale.tax,
    storeName: sale.shopName,
    storeAddress: sale.shopAddress,
    storePhone: sale.shopPhone,
    logoUrl: sale.companyLogo,
    customerName: sale.customerName,
    paymentMethod: sale.paymentMethodDisplay,
    when: sale.createdAt == null ? null : DateTime.tryParse(sale.createdAt!),
  );
  if (ok) {
    Snack.success('Receipt sent to printer.'.tr);
  } else {
    Snack.error('Could not print the receipt.'.tr);
  }
}

/// Receipt palette — a clean white "paper" look independent of app theme.
const _kInk = Color(0xFF1A1A1A);
const _kMuted = Color(0xFF6B6B6B);
const _kLine = Color(0xFFE2E2E2);

/// An on-screen, professionally styled preview of a sale receipt.
class _ReceiptPreviewScreen extends StatelessWidget {
  const _ReceiptPreviewScreen({required this.sale});
  final Sale sale;

  @override
  Widget build(BuildContext context) {
    final storeName = (sale.shopName?.trim().isNotEmpty ?? false)
        ? sale.shopName!.trim()
        : AppConfig.appName;
    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F4),
      appBar: AppBar(title: Text('Receipt'.tr)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 380),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.10),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // --- Store header --------------------------------------------
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (sale.companyLogo?.trim().isNotEmpty ?? false) ...[
                        Image.network(
                          sale.companyLogo!,
                          height: 64,
                          fit: BoxFit.contain,
                          alignment: Alignment.centerLeft,
                          errorBuilder: (_, _, _) =>
                              const SizedBox.shrink(),
                        ),
                        const SizedBox(height: 12),
                      ],
                      Text(
                        storeName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 22,
                          height: 1.1,
                          letterSpacing: 0.2,
                          color: _kInk,
                        ),
                      ),
                      if (sale.shopAddress?.trim().isNotEmpty ?? false) ...[
                        const SizedBox(height: 4),
                        Text(sale.shopAddress!.trim(),
                            style: const TextStyle(
                                fontSize: 12.5, color: _kMuted)),
                      ],
                      if (sale.shopPhone?.trim().isNotEmpty ?? false) ...[
                        const SizedBox(height: 2),
                        Text(sale.shopPhone!.trim(),
                            style: const TextStyle(
                                fontSize: 12.5, color: _kMuted)),
                      ],
                    ],
                  ),
                ),
                const Divider(height: 1, thickness: 1, color: _kLine),

                // --- Meta ----------------------------------------------------
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                  child: Column(
                    children: [
                      _meta('Receipt No.'.tr, sale.reference),
                      const SizedBox(height: 6),
                      _meta('Date'.tr, _formatDate(sale.createdAt)),
                      const SizedBox(height: 6),
                      _meta('Customer'.tr, sale.customerName ?? 'Walk-in'.tr),
                    ],
                  ),
                ),
                const Divider(height: 1, thickness: 1, color: _kLine),

                // --- Items ---------------------------------------------------
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 14, 24, 8),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text('ITEMS'.tr, style: _colHeader),
                  ),
                ),
                ...sale.items.map(
                  (it) => Padding(
                    padding: const EdgeInsets.fromLTRB(24, 6, 24, 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(it.name,
                                  style: const TextStyle(
                                      fontSize: 14,
                                      color: _kInk,
                                      fontWeight: FontWeight.w500)),
                              const SizedBox(height: 2),
                              Text(
                                '${Formatters.number(it.quantity)} × '
                                '${Formatters.money(it.unitPrice)}',
                                style: const TextStyle(
                                    fontSize: 12.5, color: _kMuted),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(Formatters.money(it.lineTotal),
                            style: const TextStyle(
                                fontSize: 14,
                                color: _kInk,
                                fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                const Divider(height: 1, thickness: 1, color: _kLine),

                // --- Totals --------------------------------------------------
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 14, 24, 14),
                  child: Column(
                    children: [
                      _total('Subtotal'.tr, Formatters.money(sale.subtotal)),
                      if (sale.discount > 0) ...[
                        const SizedBox(height: 6),
                        _total('Discount'.tr,
                            '- ${Formatters.money(sale.discount)}'),
                      ],
                      if (sale.tax > 0) ...[
                        const SizedBox(height: 6),
                        _total('Tax'.tr, Formatters.money(sale.tax)),
                      ],
                    ],
                  ),
                ),

                // --- Grand total band ----------------------------------------
                Container(
                  color: const Color(0xFFF6F7F9),
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('TOTAL',
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                              color: _kInk)),
                      Text(Formatters.money(sale.total),
                          style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: _kInk)),
                    ],
                  ),
                ),

                // --- Footer --------------------------------------------------
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 22, 24, 26),
                  child: Column(
                    children: [
                      Text('Thank you for your purchase!'.tr,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: _kInk)),
                      const SizedBox(height: 8),
                      const Text('Powered by PayGala',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 11.5, color: _kMuted)),
                      const SizedBox(height: 14),
                      SvgPicture.asset(
                        'assets/logo/logo_full_light.svg',
                        height: 26,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static const _colHeader = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.6,
    color: _kMuted,
  );

  static Widget _meta(String label, String value) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 96,
            child: Text(label,
                style: const TextStyle(fontSize: 13, color: _kMuted)),
          ),
          Expanded(
            child: Text(value,
                style: const TextStyle(
                    fontSize: 13,
                    color: _kInk,
                    fontWeight: FontWeight.w600)),
          ),
        ],
      );

  static Widget _total(String label, String value) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 13.5, color: _kMuted)),
          Text(value,
              style: const TextStyle(
                  fontSize: 13.5, color: _kInk, fontWeight: FontWeight.w600)),
        ],
      );
}
