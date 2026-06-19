import 'package:get/get.dart';

import '../../data/models/sale_model.dart';
import '../../data/repositories/base_repository.dart';
import '../../data/repositories/repositories.dart';
import '../shared/paginated_list_controller.dart';

class SalesController extends PaginatedListController<Sale> {
  final SaleRepository _repo = SaleRepository();
  final ReportRepository _reports = ReportRepository();

  @override
  BaseRepository<Sale> get repository => _repo;

  @override
  bool get supportsDateFilter => true;

  /// Aggregate sales stats for the header (totals + charts). Loaded on demand
  /// by the screen and kept in sync with the date range.
  final stats = Rxn<Map<String, dynamic>>();

  @override
  void onDateRangeChanged() => loadStats();

  Future<void> loadStats() async {
    try {
      stats.value = await _reports.salesStats(from: fromParam, to: toParam);
    } catch (_) {}
  }
}
