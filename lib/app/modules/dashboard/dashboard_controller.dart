import 'package:get/get.dart';

import '../../config/app_config.dart';
import '../../data/models/sale_model.dart';
import '../../data/models/user_model.dart';
import '../../data/providers/api_provider.dart';
import '../../data/repositories/repositories.dart';
import '../../data/services/auth_service.dart';
import '../../routes/app_pages.dart';
import '../../utils/formatters.dart';

/// One point on the 14-day sales trend line.
class TrendPoint {
  final DateTime date;
  final double total;
  final int count;
  const TrendPoint(this.date, this.total, this.count);
}

/// One slice of the payment-method breakdown.
class PaymentSlice {
  final String method; // CASH / CREDIT / MOBILE
  final String label;
  final double total;
  final int count;
  final double pct; // 0..100 of overall sales
  const PaymentSlice(this.method, this.label, this.total, this.count, this.pct);
}

class DashboardController extends GetxController {
  final AuthService _auth = Get.find<AuthService>();
  final ApiProvider _api = Get.find<ApiProvider>();
  final SaleRepository _saleRepo = SaleRepository();

  final isLoading = false.obs;
  final error = RxnString();
  final summary = Rxn<Map<String, dynamic>>();
  final recentSales = <Sale>[].obs;

  UserModel? get user => _auth.currentUser.value;

  String get currency {
    final c = (summary.value?['currency'] as String?)?.trim();
    return (c == null || c.isEmpty) ? AppConfig.defaultCurrency : c;
  }

  Map _sales() => (summary.value?['sales'] as Map?) ?? const {};
  Map get inventory => (summary.value?['inventory'] as Map?) ?? const {};
  Map get profit => (summary.value?['profit'] as Map?) ?? const {};
  Map get customers => (summary.value?['customers'] as Map?) ?? const {};
  List get topProducts => (summary.value?['top_products'] as List?) ?? const [];

  double get todayRevenue => Formatters.asNum(_sales()['today_total']).toDouble();
  int get todayOrders => Formatters.asNum(_sales()['today_count']).toInt();
  double get totalSales => Formatters.asNum(_sales()['total']).toDouble();
  int get totalOrders => Formatters.asNum(_sales()['count']).toInt();
  double get stockValue => Formatters.asNum(inventory['stock_value']).toDouble();
  int get lowStockCount => Formatters.asNum(inventory['low_stock_count']).toInt();
  double get grossProfit => Formatters.asNum(profit['gross_profit']).toDouble();
  int get customerCount => Formatters.asNum(customers['count']).toInt();
  double get totalDebt => Formatters.asNum(customers['total_debt']).toDouble();

  /// Parsed 14-day trend (chronological).
  List<TrendPoint> get trend {
    final raw = (_sales()['trend'] as List?) ?? const [];
    return raw.map((e) {
      final m = (e as Map);
      return TrendPoint(
        DateTime.tryParse('${m['date']}') ?? DateTime.now(),
        Formatters.asNum(m['total']).toDouble(),
        Formatters.asNum(m['count']).toInt(),
      );
    }).toList();
  }

  bool get trendHasData => trend.any((p) => p.total > 0);

  /// Payment mix slices with computed percentages.
  List<PaymentSlice> get paymentMix {
    final total = totalSales;
    final raw = (_sales()['by_method'] as List?) ?? const [];
    return raw.map((e) {
      final m = (e as Map);
      final method = '${m['method']}'.toUpperCase();
      final amount = Formatters.asNum(m['total']).toDouble();
      const labels = {'CASH': 'Cash', 'CREDIT': 'Credit', 'MOBILE': 'Mobile'};
      return PaymentSlice(
        method,
        (labels[method] ?? method).tr,
        amount,
        Formatters.asNum(m['count']).toInt(),
        total > 0 ? (amount / total * 100) : 0,
      );
    }).toList();
  }

  @override
  void onInit() {
    super.onInit();
    loadSummary();
  }

  Future<void> loadSummary() async {
    isLoading.value = true;
    error.value = null;
    try {
      final data = await _api.getJson('/reports/summary/');
      summary.value = (data as Map).cast<String, dynamic>();
      // Recent sales for the activity table (best-effort).
      try {
        final res = await _saleRepo.list(pageSize: 6);
        recentSales.assignAll(res.results);
      } catch (_) {}
    } on ApiException catch (e) {
      error.value = e.message;
    } catch (_) {
      error.value = 'Failed to load dashboard.'.tr;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> logout() async {
    await _auth.logout();
    Get.offAllNamed(Routes.login);
  }
}
