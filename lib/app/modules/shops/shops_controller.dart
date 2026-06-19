import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/company_model.dart';
import '../../data/models/shop_model.dart';
import '../../data/providers/api_provider.dart';
import '../../data/repositories/base_repository.dart';
import '../../data/repositories/repositories.dart';
import '../../data/services/auth_service.dart';
import '../../global_widgets/snackbars.dart';
import '../shared/paginated_list_controller.dart';

/// Shops list — serves both the Super-Admin "All Shops" screen (every company's
/// shops) and a tenant's own "My Shops" (the backend scopes by role).
class ShopsController extends PaginatedListController<Shop> {
  final ShopRepository _repo = ShopRepository();
  final CompanyRepository _companyRepo = CompanyRepository();
  final AuthService _auth = Get.find<AuthService>();

  @override
  BaseRepository<Shop> get repository => _repo;

  bool get isSuperAdmin => _auth.currentUser.value?.isSuperAdmin ?? false;

  /// Tenants may create only their first shop; the Super Admin adds any more.
  bool get canAddShop => isSuperAdmin || totalCount.value == 0;

  /// Companies for the Super-Admin shop form's picker (loaded on demand).
  final companies = <Company>[].obs;

  Future<void> ensureCompanies() async {
    if (companies.isNotEmpty || !isSuperAdmin) return;
    try {
      final res = await _companyRepo.list(pageSize: 200);
      companies.assignAll(res.results);
    } catch (_) {}
  }

  Future<bool> save({Shop? existing, required Map<String, dynamic> body}) async {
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
      Snack.error('Could not save shop.'.tr);
      return false;
    }
  }

  Future<void> confirmDelete(Shop s) async {
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: Text('Delete "{name}"?'.tr.replaceAll('{name}', s.name)),
        actions: [
          TextButton(
              onPressed: () => Get.back(result: false), child: Text('No'.tr)),
          TextButton(
              onPressed: () => Get.back(result: true), child: Text('Remove'.tr)),
        ],
      ),
    );
    if (ok == true && !await deleteItem(s.id)) {
      Snack.error('Could not delete shop.'.tr);
    }
  }
}
