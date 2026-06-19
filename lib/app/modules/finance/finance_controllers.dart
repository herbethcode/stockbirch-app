import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/finance_model.dart';
import '../../data/providers/api_provider.dart';
import '../../data/repositories/base_repository.dart';
import '../../data/repositories/repositories.dart';
import '../../global_widgets/snackbars.dart';
import '../shared/paginated_list_controller.dart';

/// Chart of Accounts — list ledger accounts with their balances, plus CRUD.
class AccountsController extends PaginatedListController<Account> {
  final AccountRepository _repo = AccountRepository();

  @override
  BaseRepository<Account> get repository => _repo;

  Future<bool> save({Account? existing, required Map<String, dynamic> body}) async {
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
      Snack.error('Could not save account.'.tr);
      return false;
    }
  }

  Future<void> confirmDelete(Account a) async {
    if (a.isSystem) {
      Snack.error('System accounts cannot be deleted.'.tr);
      return;
    }
    final ok = await Get.dialog<bool>(
      AlertDialog(
        title: Text('Delete "{name}"?'.tr.replaceAll('{name}', a.name)),
        actions: [
          TextButton(
              onPressed: () => Get.back(result: false), child: Text('No'.tr)),
          TextButton(
              onPressed: () => Get.back(result: true), child: Text('Remove'.tr)),
        ],
      ),
    );
    if (ok == true && !await deleteItem(a.id)) {
      Snack.error('Could not delete account.'.tr);
    }
  }
}

/// Expenses — list and record expenses (Dr expense account, Cr cash/bank).
class ExpensesController extends PaginatedListController<Expense> {
  final ExpenseRepository _repo = ExpenseRepository();
  final AccountRepository _accountRepo = AccountRepository();

  @override
  BaseRepository<Expense> get repository => _repo;

  /// Expense-category accounts and cash/bank accounts for the form pickers.
  final expenseAccounts = <Account>[].obs;
  final cashAccounts = <Account>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadAccounts();
  }

  Future<void> _loadAccounts() async {
    try {
      final all = (await _accountRepo.list(pageSize: 300)).results;
      expenseAccounts.assignAll(all.where((a) => a.type == 'EXPENSE'));
      cashAccounts.assignAll(all.where((a) => a.isCash));
    } catch (_) {}
  }

  Future<bool> create(Map<String, dynamic> body) async {
    try {
      await _repo.create(body);
      await refreshList();
      return true;
    } on ApiException catch (e) {
      Snack.error(e.message);
      return false;
    } catch (_) {
      Snack.error('Could not save expense.'.tr);
      return false;
    }
  }
}

/// General Journal — read-only list of double-entry journal entries.
class JournalController extends PaginatedListController<JournalEntry> {
  final JournalRepository _repo = JournalRepository();

  @override
  BaseRepository<JournalEntry> get repository => _repo;
}

/// Financial Statements — trial balance, P&L and balance sheet for a period.
class StatementsController extends GetxController {
  final FinanceRepository _repo = FinanceRepository();

  final isLoading = false.obs;
  final error = RxnString();
  final data = Rxn<Map<String, dynamic>>();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load({String? from, String? to}) async {
    isLoading.value = true;
    error.value = null;
    try {
      data.value = await _repo.statements(from: from, to: to);
    } on ApiException catch (e) {
      error.value = e.message;
    } catch (_) {
      error.value = 'Could not load statements.'.tr;
    } finally {
      isLoading.value = false;
    }
  }
}

/// Opening Balances — set opening stock quantities/costs for a shop.
class OpeningBalancesController extends GetxController {
  final FinanceRepository _repo = FinanceRepository();
  final ShopRepository _shopRepo = ShopRepository();
  final ProductRepository _productRepo = ProductRepository();

  final shops = <dynamic>[].obs;
  final isSaving = false.obs;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    try {
      shops.assignAll((await _shopRepo.list(pageSize: 200)).results);
    } catch (_) {}
  }

  Future<List<dynamic>> searchProducts(String term) async {
    try {
      return (await _productRepo.list(search: term, pageSize: 20)).results;
    } catch (_) {
      return [];
    }
  }

  Future<bool> submit({
    required String shopId,
    required List<Map<String, dynamic>> items,
  }) async {
    if (items.isEmpty) {
      Snack.error('Add at least one product line.'.tr);
      return false;
    }
    isSaving.value = true;
    try {
      final res = await _repo.openingStock({'shop': shopId, 'items': items});
      Snack.success(
          '${'Updated'.tr}: ${res['updated'] ?? items.length} ${'products'.tr}');
      return true;
    } on ApiException catch (e) {
      Snack.error(e.message);
      return false;
    } catch (_) {
      Snack.error('Could not set opening balances.'.tr);
      return false;
    } finally {
      isSaving.value = false;
    }
  }
}
