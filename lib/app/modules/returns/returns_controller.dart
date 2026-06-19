import 'package:get/get.dart';

import '../../data/models/sale_model.dart';
import '../../data/providers/api_provider.dart';
import '../../data/repositories/base_repository.dart';
import '../../data/repositories/repositories.dart';
import '../../global_widgets/snackbars.dart';
import '../shared/paginated_list_controller.dart';

/// Sale returns / refunds: list past returns and create new ones against an
/// existing sale.
class ReturnsController extends PaginatedListController<SaleReturn> {
  final SaleReturnRepository _repo = SaleReturnRepository();
  final SaleRepository _saleRepo = SaleRepository();

  final ReportRepository _reports = ReportRepository();

  @override
  BaseRepository<SaleReturn> get repository => _repo;

  @override
  bool get supportsDateFilter => true;

  /// Aggregate return stats for the header panel (totals + trend + reasons).
  final stats = Rxn<Map<String, dynamic>>();

  @override
  void onInit() {
    super.onInit();
    loadStats();
  }

  @override
  void onDateRangeChanged() => loadStats();

  Future<void> loadStats() async {
    try {
      stats.value = await _reports.returnStats(from: fromParam, to: toParam);
    } catch (_) {}
  }

  /// Find sales to return against (by reference or customer).
  Future<List<Sale>> searchSales(String term) async {
    if (term.trim().isEmpty) return [];
    try {
      final res = await _saleRepo.list(search: term, pageSize: 10);
      return res.results;
    } catch (_) {
      return [];
    }
  }

  /// Submit a return: `items` is `[{product, quantity}]`.
  Future<bool> submit({
    required String saleId,
    required String reason,
    required List<Map<String, dynamic>> items,
  }) async {
    if (items.isEmpty) {
      Snack.error('Enter a quantity for at least one item.'.tr);
      return false;
    }
    try {
      await _repo.createReturn({
        'sale': saleId,
        'reason': reason,
        'items': items,
      });
      await refreshList();
      await loadStats();
      return true;
    } on ApiException catch (e) {
      Snack.error(e.message);
      return false;
    } catch (_) {
      Snack.error('Could not process the return.'.tr);
      return false;
    }
  }
}
