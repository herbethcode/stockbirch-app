import 'package:get/get.dart';

import '../../data/models/product_model.dart';
import '../../data/models/purchase_model.dart';
import '../../data/models/shop_model.dart';
import '../../data/models/supplier_model.dart';
import '../../data/providers/api_provider.dart';
import '../../data/repositories/base_repository.dart';
import '../../data/repositories/repositories.dart';
import '../../global_widgets/snackbars.dart';
import '../shared/paginated_list_controller.dart';

class PurchasesController extends PaginatedListController<Purchase> {
  final PurchaseRepository _repo = PurchaseRepository();
  final SupplierRepository _supplierRepo = SupplierRepository();
  final ShopRepository _shopRepo = ShopRepository();
  final ProductRepository _productRepo = ProductRepository();

  @override
  BaseRepository<Purchase> get repository => _repo;

  final suppliers = <Supplier>[].obs;
  final shops = <Shop>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadLookups();
  }

  Future<void> _loadLookups() async {
    try {
      suppliers.assignAll((await _supplierRepo.list(pageSize: 200)).results);
      shops.assignAll((await _shopRepo.list(pageSize: 200)).results);
    } catch (_) {}
  }

  Future<List<Product>> searchProducts(String term) async {
    try {
      return (await _productRepo.list(search: term, pageSize: 20)).results;
    } catch (_) {
      return [];
    }
  }

  Future<bool> create({
    required String shopId,
    required String supplierId,
    required String note,
    required List<Map<String, dynamic>> items,
  }) async {
    if (items.isEmpty) {
      Snack.error('Add at least one item.'.tr);
      return false;
    }
    try {
      await _repo.create({
        'shop': shopId,
        'supplier': supplierId,
        'note': note,
        'items': items,
      });
      await refreshList();
      return true;
    } on ApiException catch (e) {
      Snack.error(e.message);
      return false;
    } catch (_) {
      Snack.error('Could not create purchase order.'.tr);
      return false;
    }
  }

  Future<void> approve(Purchase p, {String comment = ''}) async {
    try {
      await _repo.approve(p.id, comment: comment);
      await refreshList();
      Snack.success('Approved.'.tr);
    } on ApiException catch (e) {
      Snack.error(e.message);
    }
  }

  Future<void> reject(Purchase p, {String comment = ''}) async {
    try {
      await _repo.reject(p.id, comment: comment);
      await refreshList();
      Snack.success('Rejected.'.tr);
    } on ApiException catch (e) {
      Snack.error(e.message);
    }
  }
}
