import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/catalog_model.dart';
import '../../data/models/product_model.dart';
import '../../data/providers/api_provider.dart';
import '../../data/repositories/base_repository.dart';
import '../../data/repositories/repositories.dart';
import '../../global_widgets/snackbars.dart';
import '../shared/paginated_list_controller.dart';

class ProductsController extends PaginatedListController<Product> {
  final ProductRepository _repo = ProductRepository();
  final CategoryRepository _categoryRepo = CategoryRepository();
  final TaxRepository _taxRepo = TaxRepository();

  @override
  BaseRepository<Product> get repository => _repo;

  /// Lookups used by the create/edit form.
  final categories = <Category>[].obs;
  final taxes = <Tax>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadLookups();
  }

  Future<void> _loadLookups() async {
    try {
      final c = await _categoryRepo.list(pageSize: 200);
      categories.assignAll(c.results);
      final t = await _taxRepo.list(pageSize: 200);
      taxes.assignAll(t.results);
    } catch (_) {
      // Non-fatal: the form still works without the dropdown options.
    }
  }

  Future<void> confirmDelete(Product p) async {
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: Text('Delete product "{name}"?'
            .replaceAll('{name}', p.name)),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text('No'.tr),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            child: Text('Remove'.tr),
          ),
        ],
      ),
    );
    if (ok == true) {
      final deleted = await deleteItem(p.id);
      if (!deleted) Snack.error('Could not delete product.'.tr);
    }
  }

  /// Create or update. Returns true on success (the form pops on true).
  Future<bool> save({
    Product? existing,
    required Map<String, dynamic> body,
  }) async {
    try {
      if (existing == null) {
        await _repo.create(body);
      } else {
        await _repo.update(existing.id, body);
      }
      await refreshList();
      return true;
    } on ApiException catch (e) {
      Snack.error(e.message);
      return false;
    } catch (_) {
      Snack.error('Could not save product.'.tr);
      return false;
    }
  }
}
