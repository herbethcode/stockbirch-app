import 'package:get/get.dart';

import '../../data/models/product_model.dart';
import '../../data/models/stock_movement_model.dart';
import '../../data/providers/api_provider.dart';
import '../../data/repositories/base_repository.dart';
import '../../data/repositories/repositories.dart';
import '../../global_widgets/snackbars.dart';
import '../shared/paginated_list_controller.dart';

/// Drives the Stock Levels, Stock Adjustments and Low Stock screens — all of
/// which are product lists. [lowStock] scopes to items at/below reorder level.
class InventoryController extends PaginatedListController<Product> {
  InventoryController({this.lowStock = false});

  final bool lowStock;
  final ProductRepository _repo = ProductRepository();
  final ReportRepository _reports = ReportRepository();

  @override
  BaseRepository<Product> get repository => _repo;

  @override
  Map<String, dynamic> get queryExtra => {if (lowStock) 'low_stock': '1'};

  /// Inventory stats for the Stock Levels header (totals + charts).
  final stats = Rxn<Map<String, dynamic>>();

  Future<void> loadStats() async {
    try {
      stats.value = await _reports.inventoryStats();
    } catch (_) {}
  }

  /// Set a product's company-wide stock quantity (the "adjustment" action).
  Future<bool> adjustStock(Product p, double newQty) async {
    try {
      await _repo.update(p.id, {'stock_quantity': newQty});
      await refreshList();
      return true;
    } on ApiException catch (e) {
      Snack.error(e.message);
      return false;
    } catch (_) {
      Snack.error('Could not update stock.'.tr);
      return false;
    }
  }
}

/// Read-only stock ledger (purchases, sales, returns, adjustments…).
class StockMovementsController extends PaginatedListController<StockMovement> {
  final StockMovementRepository _repo = StockMovementRepository();
  final ReportRepository _reports = ReportRepository();

  @override
  BaseRepository<StockMovement> get repository => _repo;

  @override
  bool get supportsDateFilter => true;

  /// Movement stats for the header (totals in/out + by-kind chart).
  final stats = Rxn<Map<String, dynamic>>();

  @override
  void onDateRangeChanged() => loadStats();

  Future<void> loadStats() async {
    try {
      stats.value = await _reports.movementStats(from: fromParam, to: toParam);
    } catch (_) {}
  }

  final kind = RxnString(); // null = all kinds

  @override
  Map<String, dynamic> get queryExtra => {if (kind.value != null) 'kind': kind.value};

  void setKind(String? k) {
    kind.value = k;
    refreshList();
  }
}
