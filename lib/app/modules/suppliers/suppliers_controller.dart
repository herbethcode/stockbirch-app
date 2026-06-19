import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/supplier_model.dart';
import '../../data/providers/api_provider.dart';
import '../../data/repositories/base_repository.dart';
import '../../data/repositories/repositories.dart';
import '../../global_widgets/snackbars.dart';
import '../shared/paginated_list_controller.dart';

class SuppliersController extends PaginatedListController<Supplier> {
  final SupplierRepository _repo = SupplierRepository();

  @override
  BaseRepository<Supplier> get repository => _repo;

  Future<void> confirmDelete(Supplier s) async {
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: Text('Delete supplier "{name}"?'.replaceAll('{name}', s.name)),
        actions: [
          TextButton(
              onPressed: () => Get.back(result: false), child: Text('No'.tr)),
          TextButton(
              onPressed: () => Get.back(result: true), child: Text('Remove'.tr)),
        ],
      ),
    );
    if (ok == true) {
      final deleted = await deleteItem(s.id);
      if (!deleted) Snack.error('Could not delete supplier.'.tr);
    }
  }

  Future<bool> save({Supplier? existing, required Map<String, dynamic> body}) async {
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
      Snack.error('Could not save supplier.'.tr);
      return false;
    }
  }
}
