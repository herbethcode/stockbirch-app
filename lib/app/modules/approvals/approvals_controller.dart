import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/purchase_model.dart';
import '../../data/models/user_model.dart';
import '../../data/providers/api_provider.dart';
import '../../data/repositories/base_repository.dart';
import '../../data/repositories/repositories.dart';
import '../../global_widgets/snackbars.dart';
import '../shared/paginated_list_controller.dart';

/// Purchase approval chain — ordered levels, each with a set of approvers and a
/// minimum amount threshold.
class ApprovalsController extends PaginatedListController<ApprovalLevel> {
  final ApprovalLevelRepository _repo = ApprovalLevelRepository();
  final UserRepository _userRepo = UserRepository();

  @override
  BaseRepository<ApprovalLevel> get repository => _repo;

  final users = <UserModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadUsers();
  }

  Future<void> _loadUsers() async {
    try {
      users.assignAll((await _userRepo.list(pageSize: 200)).results);
    } catch (_) {}
  }

  String userName(String id) {
    final u = users.firstWhereOrNull((x) => x.id == id);
    return u == null ? id : (u.fullName.isNotEmpty ? u.fullName : u.email);
  }

  Future<bool> save({
    ApprovalLevel? existing,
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
      Snack.error('Could not save approval level.'.tr);
      return false;
    }
  }

  Future<void> confirmDelete(ApprovalLevel l) async {
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: Text('Delete "{name}"?'.tr.replaceAll('{name}', l.name)),
        actions: [
          TextButton(
              onPressed: () => Get.back(result: false), child: Text('No'.tr)),
          TextButton(
              onPressed: () => Get.back(result: true), child: Text('Remove'.tr)),
        ],
      ),
    );
    if (ok == true && !await deleteItem(l.id)) {
      Snack.error('Could not delete.'.tr);
    }
  }
}
