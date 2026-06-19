import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../../global_widgets/app_scaffold.dart';
import '../../global_widgets/list_widgets.dart';
import '../../routes/app_pages.dart';
import '../../utils/formatters.dart';
import 'finance_controllers.dart';

class StatementsView extends GetView<StatementsController> {
  const StatementsView({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentRoute: Routes.financialStatements,
      title: 'Financial Statements'.tr,
      showBack: true,
      showBottomNav: false,
      body: Obx(() {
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
        final d = controller.data.value;
        if (d == null) return const SizedBox.shrink();
        return RefreshIndicator(
          onRefresh: controller.load,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _profitLoss(context, (d['profit_loss'] as Map?) ?? {}),
              const SizedBox(height: 16),
              _balanceSheet(context, (d['balance_sheet'] as Map?) ?? {}),
              const SizedBox(height: 16),
              _trialBalance(context, (d['trial_balance'] as Map?) ?? {}),
            ],
          ),
        );
      }),
    );
  }

  num _n(dynamic v) => v is num ? v : num.tryParse('$v') ?? 0;

  Widget _section(BuildContext context, String title, List<Widget> rows) {
    return Card(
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
            ...rows,
          ],
        ),
      ),
    );
  }

  Widget _row(String label, num amount, {bool bold = false, Color? color}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(label,
                  style: TextStyle(
                      fontWeight: bold ? FontWeight.w700 : FontWeight.w400)),
            ),
            Text(Formatters.money(amount),
                style: TextStyle(
                    fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
                    color: color)),
          ],
        ),
      );

  List<Widget> _lines(List<dynamic> items) => items
      .map((e) => _row((e as Map)['name']?.toString() ?? '', _n(e['amount'])))
      .toList();

  Widget _profitLoss(BuildContext context, Map pl) {
    return _section(context, 'Profit & Loss', [
      Text('Income'.tr, style: const TextStyle(fontWeight: FontWeight.w600)),
      ..._lines((pl['income'] as List?) ?? const []),
      _row('Total income'.tr, _n(pl['income_total']), bold: true),
      const SizedBox(height: 8),
      Text('Expenses'.tr, style: const TextStyle(fontWeight: FontWeight.w600)),
      ..._lines((pl['expenses'] as List?) ?? const []),
      _row('Total expenses'.tr, _n(pl['expense_total']), bold: true),
      const Divider(),
      _row('Net profit'.tr, _n(pl['net_profit']),
          bold: true,
          color: _n(pl['net_profit']) >= 0
              ? AppColors.success
              : AppColors.danger),
    ]);
  }

  Widget _balanceSheet(BuildContext context, Map bs) {
    return _section(context, 'Balance Sheet', [
      Text('Assets'.tr, style: const TextStyle(fontWeight: FontWeight.w600)),
      ..._lines((bs['assets'] as List?) ?? const []),
      _row('Total assets'.tr, _n(bs['assets_total']), bold: true),
      const SizedBox(height: 8),
      Text('Liabilities'.tr,
          style: const TextStyle(fontWeight: FontWeight.w600)),
      ..._lines((bs['liabilities'] as List?) ?? const []),
      _row('Total liabilities'.tr, _n(bs['liabilities_total']), bold: true),
      const SizedBox(height: 8),
      Text('Equity'.tr, style: const TextStyle(fontWeight: FontWeight.w600)),
      ..._lines((bs['equity'] as List?) ?? const []),
      _row('Total equity'.tr, _n(bs['equity_total']), bold: true),
    ]);
  }

  Widget _trialBalance(BuildContext context, Map tb) {
    final rows = (tb['rows'] as List?) ?? const [];
    return _section(context, 'Trial Balance', [
      for (final r in rows)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              Expanded(
                  child: Text(
                      '${(r as Map)['code'] ?? ''}  ${r['name'] ?? ''}')),
              SizedBox(
                width: 90,
                child: Text(Formatters.money(_n(r['debit'])),
                    textAlign: TextAlign.right),
              ),
              SizedBox(
                width: 90,
                child: Text(Formatters.money(_n(r['credit'])),
                    textAlign: TextAlign.right),
              ),
            ],
          ),
        ),
      const Divider(),
      _row('Total debit'.tr, _n(tb['total_debit']), bold: true),
      _row('Total credit'.tr, _n(tb['total_credit']), bold: true),
    ]);
  }
}
