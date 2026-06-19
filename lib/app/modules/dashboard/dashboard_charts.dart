import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../config/app_colors.dart';
import '../../utils/formatters.dart';
import 'dashboard_controller.dart';

/// Filled line chart of the last 14 days of sales — the Flutter counterpart of
/// the web admin's `SalesTrendChart.vue`.
class SalesTrendChart extends StatelessWidget {
  const SalesTrendChart({
    super.key,
    required this.trend,
    required this.currency,
  });

  final List<TrendPoint> trend;
  final String currency;

  String _compact(num v) =>
      NumberFormat.compact().format(v); // 12K, 1.2M …

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasData = trend.any((p) => p.total > 0);

    if (!hasData) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.show_chart, size: 40, color: theme.dividerColor),
            const SizedBox(height: 8),
            Text('No sales in the last 14 days yet.'.tr,
                style: theme.textTheme.bodySmall),
          ],
        ),
      );
    }

    final spots = [
      for (var i = 0; i < trend.length; i++)
        FlSpot(i.toDouble(), trend[i].total),
    ];
    final maxY = trend.map((p) => p.total).reduce((a, b) => a > b ? a : b);
    final niceMax = (maxY <= 0 ? 1 : maxY) * 1.2;
    final gridColor = theme.dividerColor;
    final labelStyle = theme.textTheme.bodySmall
        ?.copyWith(color: theme.hintColor, fontSize: 11);

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (trend.length - 1).toDouble(),
        minY: 0,
        maxY: niceMax,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: niceMax / 4,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: gridColor, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44,
              interval: niceMax / 4,
              getTitlesWidget: (value, _) => Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Text(_compact(value), style: labelStyle),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 26,
              interval: 1,
              getTitlesWidget: (value, _) {
                final i = value.round();
                // Show roughly every 3rd day to avoid crowding.
                if (i < 0 || i >= trend.length || i % 3 != 0) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(DateFormat('MMM d').format(trend[i].date),
                      style: labelStyle),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => AppColors.dark,
            getTooltipItems: (spots) => spots.map((s) {
              final p = trend[s.x.round()];
              return LineTooltipItem(
                '${DateFormat('MMM d').format(p.date)}\n',
                const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                    fontWeight: FontWeight.w400),
                children: [
                  TextSpan(
                    text: Formatters.money(p.total, currency),
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.32,
            color: AppColors.primary,
            barWidth: 2.5,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.primary.withValues(alpha: 0.28),
                  AppColors.primary.withValues(alpha: 0.02),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Donut chart + legend for the payment-method breakdown.
class PaymentMixChart extends StatelessWidget {
  const PaymentMixChart({
    super.key,
    required this.slices,
    required this.currency,
  });

  final List<PaymentSlice> slices;
  final String currency;

  static const _colors = {
    'CASH': AppColors.success,
    'MOBILE': AppColors.info,
    'CREDIT': AppColors.warning,
  };

  Color _colorFor(String method) => _colors[method] ?? AppColors.secondary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (slices.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 24),
        child: Text('No sales yet.'.tr, style: theme.textTheme.bodySmall),
      );
    }

    return Row(
      children: [
        SizedBox(
          width: 120,
          height: 120,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 34,
              sections: slices
                  .where((s) => s.total > 0)
                  .map(
                    (s) => PieChartSectionData(
                      value: s.total,
                      color: _colorFor(s.method),
                      title: '${s.pct.round()}%',
                      radius: 22,
                      titleStyle: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: slices
                .map(
                  (s) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: _colorFor(s.method),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(s.label,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600)),
                        ),
                        Text(
                          Formatters.money(s.total, currency),
                          style: theme.textTheme.bodySmall
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                )
                .toList(),
          ),
        ),
      ],
    );
  }
}
