import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../../data/models/sale_model.dart';
import '../../global_widgets/app_logo.dart';
import '../../global_widgets/app_scaffold.dart';
import '../../routes/app_pages.dart';
import '../../utils/extensions.dart';
import '../../utils/formatters.dart';
import '../../utils/responsive.dart';
import '../sales/sales_view.dart' show statusColor;
import 'dashboard_charts.dart';
import 'dashboard_controller.dart';

class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentRoute: Routes.dashboard,
      title: 'Dashboard'.tr,
      // Home is the only screen with the personalised greeting + global controls
      // (notifications, profile). Theme & language live in Settings.
      titleWidget: _HomeTitle(controller: controller),
      showGlobalActions: true,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(Routes.pos),
        icon: const Icon(Icons.point_of_sale),
        label: Text('New Sale'.tr),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.summary.value == null) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.error.value != null && controller.summary.value == null) {
          return _ErrorState(
            message: controller.error.value!,
            onRetry: controller.loadSummary,
          );
        }
        return RefreshIndicator(
          onRefresh: controller.loadSummary,
          child: const _DashboardBody(),
        );
      }),
    );
  }
}

/// Personalised greeting shown in the Home app bar.
class _HomeTitle extends StatelessWidget {
  const _HomeTitle({required this.controller});
  final DashboardController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = controller.user;
    return Row(
      children: [
        // Brand mark in a soft, rounded tile for a polished, branded app bar.
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const AppLogo.mark(height: 26),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello, {name}'.trWith({'name': user?.firstName ?? ''}),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800),
              ),
              Text(
                user?.companyName ?? user?.roleDisplay ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style:
                    theme.textTheme.bodySmall?.copyWith(color: theme.hintColor),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DashboardBody extends StatelessWidget {
  const _DashboardBody();

  @override
  Widget build(BuildContext context) {
    final c = Get.find<DashboardController>();
    final cur = c.currency;
    final kpiCols = context.isWide ? 4 : 2;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // --- KPI gradient cards ---
        _Grid(
          columns: kpiCols,
          aspectRatio: context.isWide ? 2.1 : 1.7,
          children: [
            _KpiCard(
              label: "Today's Revenue".tr,
              value: Formatters.money(c.todayRevenue, cur),
              icon: Icons.payments_outlined,
              gradient: const [Color(0xFF22C55E), Color(0xFF16A34A)],
            ),
            _KpiCard(
              label: "Today's Orders".tr,
              value: Formatters.number(c.todayOrders),
              icon: Icons.shopping_cart_outlined,
              gradient: const [Color(0xFF6366F1), Color(0xFF4F46E5)],
            ),
            _KpiCard(
              label: 'Stock Value'.tr,
              value: Formatters.money(c.stockValue, cur),
              icon: Icons.inventory_2_outlined,
              gradient: const [Color(0xFF38BDF8), Color(0xFF0EA5E9)],
            ),
            _KpiCard(
              label: 'Low Stock Items'.tr,
              value: Formatters.number(c.lowStockCount),
              icon: Icons.warning_amber_outlined,
              gradient: c.lowStockCount > 0
                  ? const [Color(0xFFF87171), Color(0xFFEF4444)]
                  : const [Color(0xFF94A3B8), Color(0xFF64748B)],
            ),
          ],
        ),
        const SizedBox(height: 12),

        // --- Mini secondary figures ---
        _Grid(
          columns: kpiCols,
          aspectRatio: context.isWide ? 2.4 : 2.0,
          children: [
            _MiniCard(
                label: 'Total Sales'.tr,
                value: Formatters.money(c.totalSales, cur),
                sub: '{n} orders'.trWith({'n': Formatters.number(c.totalOrders)})),
            _MiniCard(
                label: 'Gross Profit'.tr,
                value: Formatters.money(c.grossProfit, cur),
                sub: 'revenue − cost'.tr,
                valueColor: AppColors.success),
            _MiniCard(
                label: 'Customers'.tr,
                value: Formatters.number(c.customerCount),
                sub: 'in your book'.tr),
            _MiniCard(
                label: 'Outstanding Debt'.tr,
                value: Formatters.money(c.totalDebt, cur),
                sub: 'owed by customers'.tr,
                valueColor: AppColors.danger),
          ],
        ),
        const SizedBox(height: 16),

        // --- Sales trend chart ---
        _ChartCard(
          icon: Icons.show_chart,
          title: 'Sales — last 14 days'.tr,
          child: SizedBox(
            height: 280,
            child: SalesTrendChart(trend: c.trend, currency: cur),
          ),
        ),
        const SizedBox(height: 16),

        // --- Payment mix + Top products ---
        _TwoColumn(
          left: _ChartCard(
            icon: Icons.account_balance_wallet_outlined,
            title: 'Payment Mix'.tr,
            child: PaymentMixChart(slices: c.paymentMix, currency: cur),
          ),
          right: _ChartCard(
            icon: Icons.fastfood_outlined,
            title: 'Top Products'.tr,
            child: _TopProducts(items: c.topProducts, currency: cur),
          ),
        ),
        const SizedBox(height: 16),

        // --- Recent sales ---
        _ChartCard(
          icon: Icons.receipt_long_outlined,
          title: 'Recent Sales'.tr,
          action: TextButton(
            onPressed: () => Get.toNamed(Routes.sales),
            child: Text('View all'.tr),
          ),
          child: _RecentSales(sales: c.recentSales),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------- KPI cards
class _KpiCard extends StatelessWidget {
  const _KpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.gradient,
  });

  final String label;
  final String value;
  final IconData icon;
  final List<Color> gradient;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: gradient,
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white.withValues(alpha: 0.9), size: 30),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.92),
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniCard extends StatelessWidget {
  const _MiniCard({
    required this.label,
    required this.value,
    required this.sub,
    this.valueColor,
  });

  final String label;
  final String value;
  final String sub;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall
                  ?.copyWith(color: AppColors.secondary, letterSpacing: 0.4)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value,
                style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: valueColor)),
          ),
          const SizedBox(height: 2),
          Text(sub,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------- card shells
class _ChartCard extends StatelessWidget {
  const _ChartCard({
    required this.icon,
    required this.title,
    required this.child,
    this.action,
  });

  final IconData icon;
  final String title;
  final Widget child;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(title,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                ),
                ?action,
              ],
            ),
            const SizedBox(height: 14),
            child,
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- top products
class _TopProducts extends StatelessWidget {
  const _TopProducts({required this.items, required this.currency});
  final List items;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child:
            Text('No sales recorded yet.'.tr, style: theme.textTheme.bodySmall),
      );
    }
    final top = items.take(5).toList();
    return Column(
      children: [
        for (var i = 0; i < top.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 11,
                  backgroundColor: i == 0
                      ? AppColors.warning
                      : AppColors.secondary.withValues(alpha: 0.4),
                  child: Text('${i + 1}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text('${(top[i] as Map)['name'] ?? ''}',
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                Text(
                  '{n} sold'.trWith({
                    'n': Formatters.number(
                        Formatters.asNum((top[i] as Map)['qty']))
                  }),
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(width: 12),
                Text(
                  Formatters.money(
                      Formatters.asNum((top[i] as Map)['revenue']), currency),
                  style: const TextStyle(
                      fontWeight: FontWeight.w700, color: AppColors.success),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

// ---------------------------------------------------------------- recent sales
class _RecentSales extends StatelessWidget {
  const _RecentSales({required this.sales});
  final List<Sale> sales;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (sales.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(
          'No sales yet. Head to the POS to make your first sale.'.tr,
          style: theme.textTheme.bodySmall,
        ),
      );
    }
    return Column(
      children: sales.map((s) {
        final color = statusColor(s.status);
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 7),
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.reference,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary)),
                    Text(s.customerName ?? 'Walk-in'.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  Formatters.money(s.total),
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(s.statusDisplay,
                    style: TextStyle(
                        color: color,
                        fontSize: 11,
                        fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// ---------------------------------------------------------------- layout utils
/// A responsive fixed-column grid that sizes its children by aspect ratio.
class _Grid extends StatelessWidget {
  const _Grid({
    required this.columns,
    required this.children,
    this.aspectRatio = 1.8,
  });

  final int columns;
  final List<Widget> children;
  final double aspectRatio;

  static const double gap = 12;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cellW = (constraints.maxWidth - gap * (columns - 1)) / columns;
        final cellH = cellW / aspectRatio;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: children
              .map((c) => SizedBox(width: cellW, height: cellH, child: c))
              .toList(),
        );
      },
    );
  }
}

/// Two cards side-by-side on wide screens, stacked on phones.
class _TwoColumn extends StatelessWidget {
  const _TwoColumn({required this.left, required this.right});
  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    if (context.isDesktopWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: left),
          const SizedBox(width: 16),
          Expanded(child: right),
        ],
      );
    }
    return Column(
      children: [left, const SizedBox(height: 16), right],
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 48, color: AppColors.secondary),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onRetry, child: Text('Go Back'.tr)),
          ],
        ),
      ),
    );
  }
}
