import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../data/providers/api_provider.dart';
import '../../data/repositories/repositories.dart';

enum ReportKind { sales, advancedSales, inventory, profitLoss, customers }

/// Loads the JSON for one analytics screen. The matching view renders whichever
/// sections that report provides.
class ReportController extends GetxController {
  ReportController(this.kind);

  final ReportKind kind;
  final ReportRepository _repo = ReportRepository();

  final isLoading = false.obs;
  final error = RxnString();
  final data = Rxn<Map<String, dynamic>>();

  /// Selected date range. The inventory report is a point-in-time snapshot, so
  /// it ignores these.
  final from = Rxn<DateTime>();
  final to = Rxn<DateTime>();

  /// Only time-based reports support a date range.
  bool get supportsDateRange => kind != ReportKind.inventory;

  String? get _from =>
      from.value == null ? null : DateFormat('yyyy-MM-dd').format(from.value!);
  String? get _to =>
      to.value == null ? null : DateFormat('yyyy-MM-dd').format(to.value!);

  @override
  void onInit() {
    super.onInit();
    load();
  }

  void setRange(DateTime? f, DateTime? t) {
    from.value = f;
    to.value = t;
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    error.value = null;
    try {
      data.value = switch (kind) {
        ReportKind.sales || ReportKind.advancedSales =>
          await _repo.salesStats(from: _from, to: _to),
        ReportKind.inventory => await _repo.inventoryStats(),
        ReportKind.profitLoss => await _repo.statements(from: _from, to: _to),
        ReportKind.customers => await _repo.summary(from: _from, to: _to),
      };
    } on ApiException catch (e) {
      error.value = e.message;
    } catch (_) {
      error.value = 'Could not load the report.'.tr;
    } finally {
      isLoading.value = false;
    }
  }
}
