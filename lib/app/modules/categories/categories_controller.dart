import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/catalog_model.dart';
import '../../data/providers/api_provider.dart';
import '../../data/repositories/base_repository.dart';
import '../../data/repositories/repositories.dart';
import '../../global_widgets/snackbars.dart';
import '../shared/paginated_list_controller.dart';

class CategoriesController extends PaginatedListController<Category> {
  final CategoryRepository _repo = CategoryRepository();

  @override
  BaseRepository<Category> get repository => _repo;

  Future<bool> save({
    Category? existing,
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
      Snack.error('Could not save category.'.tr);
      return false;
    }
  }

  Future<void> confirmDelete(Category c) async {
    if (c.isDefault) {
      Snack.error('The default category cannot be deleted.'.tr);
      return;
    }
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: Text('Delete "{name}"?'.tr.replaceAll('{name}', c.name)),
        actions: [
          TextButton(
              onPressed: () => Get.back(result: false), child: Text('No'.tr)),
          TextButton(
              onPressed: () => Get.back(result: true), child: Text('Remove'.tr)),
        ],
      ),
    );
    if (ok == true && !await deleteItem(c.id)) {
      Snack.error('Could not delete category.'.tr);
    }
  }
}
