import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/shop_model.dart';
import '../../data/models/user_model.dart';
import '../../data/providers/api_provider.dart';
import '../../data/repositories/base_repository.dart';
import '../../data/repositories/repositories.dart';
import '../../global_widgets/snackbars.dart';
import '../shared/paginated_list_controller.dart';

class StaffController extends PaginatedListController<UserModel> {
  final UserRepository _repo = UserRepository();
  final ShopRepository _shopRepo = ShopRepository();

  @override
  BaseRepository<UserModel> get repository => _repo;

  final shops = <Shop>[].obs;

  // Menu-permission catalog (loaded lazily for the staff editor).
  final permGroups = <Map<String, dynamic>>[].obs;
  final roleDefaults = <String, List<String>>{}.obs;

  @override
  void onInit() {
    super.onInit();
    _loadShops();
  }

  Future<void> _loadShops() async {
    try {
      shops.assignAll((await _shopRepo.list(pageSize: 200)).results);
    } catch (_) {}
  }

  /// Fetch the permission catalog once, for the editor's checkbox list.
  Future<void> loadPermissionCatalog() async {
    if (permGroups.isNotEmpty) return;
    try {
      final data = await Get.find<ApiProvider>()
          .getJson('/permissions/catalog/') as Map<String, dynamic>;
      permGroups.assignAll(
          ((data['groups'] as List?) ?? []).cast<Map<String, dynamic>>());
      final rd = (data['role_defaults'] as Map?) ?? {};
      roleDefaults.assignAll(rd.map((k, v) => MapEntry(
          k.toString(), ((v as List?) ?? []).map((e) => e.toString()).toList())));
    } catch (_) {}
  }

  Future<bool> save({UserModel? existing, required Map<String, dynamic> body}) async {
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
      Snack.error('Could not save staff member.'.tr);
      return false;
    }
  }

  Future<void> confirmDelete(UserModel u) async {
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: Text('Remove "{name}"?'
            .tr
            .replaceAll('{name}', u.fullName.isNotEmpty ? u.fullName : u.email)),
        actions: [
          TextButton(
              onPressed: () => Get.back(result: false), child: Text('No'.tr)),
          TextButton(
              onPressed: () => Get.back(result: true), child: Text('Remove'.tr)),
        ],
      ),
    );
    if (ok == true && !await deleteItem(u.id)) {
      Snack.error('Could not remove staff member.'.tr);
    }
  }
}
