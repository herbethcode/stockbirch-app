import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/company_model.dart';
import '../../data/providers/api_provider.dart';
import '../../data/repositories/base_repository.dart';
import '../../data/repositories/repositories.dart';
import '../../global_widgets/snackbars.dart';
import '../shared/paginated_list_controller.dart';

/// Super-Admin: list every tenant company, provision new ones (company + first
/// Owner) and edit company details.
class CompaniesController extends PaginatedListController<Company> {
  final CompanyRepository _repo = CompanyRepository();

  @override
  BaseRepository<Company> get repository => _repo;

  Future<bool> save({
    Company? existing,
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
      Snack.error('Could not save.'.tr);
      return false;
    }
  }

  /// Provision a brand-new company together with its first Owner account.
  Future<bool> provision(Map<String, dynamic> body) async {
    try {
      await _repo.provision(body);
      await refreshList();
      return true;
    } on ApiException catch (e) {
      Snack.error(e.message);
      return false;
    } catch (_) {
      Snack.error('Could not create company.'.tr);
      return false;
    }
  }

  Future<void> confirmDelete(Company c) async {
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: Text('Delete "{name}"?'.tr.replaceAll('{name}', c.name)),
        content: Text(
            'This permanently removes the company and all its data.'.tr),
        actions: [
          TextButton(
              onPressed: () => Get.back(result: false), child: Text('No'.tr)),
          TextButton(
              onPressed: () => Get.back(result: true),
              child: Text('Remove'.tr)),
        ],
      ),
    );
    if (ok == true && !await deleteItem(c.id)) {
      Snack.error('Could not delete.'.tr);
    }
  }
}
