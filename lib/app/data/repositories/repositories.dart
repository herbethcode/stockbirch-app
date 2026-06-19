import 'package:get/get.dart';

import '../models/catalog_model.dart';
import '../models/company_model.dart';
import '../models/customer_model.dart';
import '../models/finance_model.dart';
import '../models/notification_model.dart';
import '../providers/api_provider.dart';
import '../models/product_model.dart';
import '../models/purchase_model.dart';
import '../models/sale_model.dart';
import '../models/shop_model.dart';
import '../models/stock_movement_model.dart';
import '../models/supplier_model.dart';
import '../models/user_model.dart';
import 'base_repository.dart';

class ProductRepository extends BaseRepository<Product> {
  @override
  String get path => '/products/';
  @override
  Product fromJson(Map<String, dynamic> json) => Product.fromJson(json);
}

class CustomerRepository extends BaseRepository<Customer> {
  @override
  String get path => '/customers/';
  @override
  Customer fromJson(Map<String, dynamic> json) => Customer.fromJson(json);
}

class SupplierRepository extends BaseRepository<Supplier> {
  @override
  String get path => '/suppliers/';
  @override
  Supplier fromJson(Map<String, dynamic> json) => Supplier.fromJson(json);
}

class SaleRepository extends BaseRepository<Sale> {
  @override
  String get path => '/sales/';
  @override
  Sale fromJson(Map<String, dynamic> json) => Sale.fromJson(json);

  /// POST /sales/ returns the full sale (with `push` info for mobile money).
  Future<Map<String, dynamic>> checkout(Map<String, dynamic> payload) async {
    final data = await api.postJson(path, payload);
    return (data as Map).cast<String, dynamic>();
  }
}

class SaleReturnRepository extends BaseRepository<SaleReturn> {
  @override
  String get path => '/sale-returns/';
  @override
  SaleReturn fromJson(Map<String, dynamic> json) => SaleReturn.fromJson(json);

  /// POST /sale-returns/ with `{sale, reason, items:[{product, quantity}]}`.
  Future<SaleReturn> createReturn(Map<String, dynamic> payload) async {
    final data = await api.postJson(path, payload);
    return SaleReturn.fromJson((data as Map).cast<String, dynamic>());
  }
}

class CategoryRepository extends BaseRepository<Category> {
  @override
  String get path => '/categories/';
  @override
  Category fromJson(Map<String, dynamic> json) => Category.fromJson(json);
}

class ShopRepository extends BaseRepository<Shop> {
  @override
  String get path => '/shops/';
  @override
  Shop fromJson(Map<String, dynamic> json) => Shop.fromJson(json);
}

class TaxRepository extends BaseRepository<Tax> {
  @override
  String get path => '/taxes/';
  @override
  Tax fromJson(Map<String, dynamic> json) => Tax.fromJson(json);
}

class UnitRepository extends BaseRepository<Unit> {
  @override
  String get path => '/units/';
  @override
  Unit fromJson(Map<String, dynamic> json) => Unit.fromJson(json);
}

class PurchaseRepository extends BaseRepository<Purchase> {
  @override
  String get path => '/purchases/';
  @override
  Purchase fromJson(Map<String, dynamic> json) => Purchase.fromJson(json);

  Future<void> approve(String id, {String comment = ''}) =>
      api.postJson('$path$id/approve/', {'comment': comment});

  Future<void> reject(String id, {String comment = ''}) =>
      api.postJson('$path$id/reject/', {'comment': comment});
}

class ApprovalLevelRepository extends BaseRepository<ApprovalLevel> {
  @override
  String get path => '/approval-levels/';
  @override
  ApprovalLevel fromJson(Map<String, dynamic> json) =>
      ApprovalLevel.fromJson(json);
}

class UserRepository extends BaseRepository<UserModel> {
  @override
  String get path => '/users/';
  @override
  UserModel fromJson(Map<String, dynamic> json) => UserModel.fromJson(json);
}

class NotificationRepository extends BaseRepository<AppNotification> {
  @override
  String get path => '/notifications/';
  @override
  AppNotification fromJson(Map<String, dynamic> json) =>
      AppNotification.fromJson(json);

  Future<void> markRead(String id) => api.postJson('$path$id/read/', {});

  Future<void> markAllRead() => api.postJson('${path}read_all/', {});
}

class AccountRepository extends BaseRepository<Account> {
  @override
  String get path => '/accounts/';
  @override
  Account fromJson(Map<String, dynamic> json) => Account.fromJson(json);
}

class ExpenseRepository extends BaseRepository<Expense> {
  @override
  String get path => '/expenses/';
  @override
  Expense fromJson(Map<String, dynamic> json) => Expense.fromJson(json);
}

class JournalRepository extends BaseRepository<JournalEntry> {
  @override
  String get path => '/journal/';
  @override
  JournalEntry fromJson(Map<String, dynamic> json) =>
      JournalEntry.fromJson(json);
}

/// Read-only analytics endpoints used by the Reports screens.
class ReportRepository {
  final ApiProvider api = Get.find<ApiProvider>();

  Future<Map<String, dynamic>> _get(String path, {String? from, String? to}) async {
    final data = await api.getJson(path, query: {'from': ?from, 'to': ?to});
    return (data as Map).cast<String, dynamic>();
  }

  Future<Map<String, dynamic>> salesStats({String? from, String? to}) =>
      _get('/sales/stats/', from: from, to: to);

  Future<Map<String, dynamic>> inventoryStats() => _get('/products/stats/');

  Future<Map<String, dynamic>> returnStats({String? from, String? to}) =>
      _get('/sale-returns/stats/', from: from, to: to);

  Future<Map<String, dynamic>> movementStats({String? from, String? to}) =>
      _get('/stock-movements/stats/', from: from, to: to);

  Future<Map<String, dynamic>> summary({String? from, String? to}) =>
      _get('/reports/summary/', from: from, to: to);

  Future<Map<String, dynamic>> statements({String? from, String? to}) =>
      _get('/finance/statements/', from: from, to: to);
}

/// Non-CRUD finance endpoints (reports & opening balances).
class FinanceRepository {
  final ApiProvider api = Get.find<ApiProvider>();

  /// GET /finance/statements/?from=&to= — trial balance, P&L, balance sheet.
  Future<Map<String, dynamic>> statements({String? from, String? to}) async {
    final data = await api.getJson('/finance/statements/', query: {
      'from': ?from,
      'to': ?to,
    });
    return (data as Map).cast<String, dynamic>();
  }

  /// POST /finance/opening-stock/ — set opening stock for a shop.
  Future<Map<String, dynamic>> openingStock(Map<String, dynamic> body) async {
    final data = await api.postJson('/finance/opening-stock/', body);
    return (data as Map).cast<String, dynamic>();
  }
}

class StockMovementRepository extends BaseRepository<StockMovement> {
  @override
  String get path => '/stock-movements/';
  @override
  StockMovement fromJson(Map<String, dynamic> json) =>
      StockMovement.fromJson(json);
}

class CompanyRepository extends BaseRepository<Company> {
  @override
  String get path => '/companies/';
  @override
  Company fromJson(Map<String, dynamic> json) => Company.fromJson(json);

  /// Super-Admin onboarding: create a company together with its first Owner.
  Future<Company> provision(Map<String, dynamic> body) async {
    final data = await api.postJson('${path}provision/', body);
    return Company.fromJson((data as Map).cast<String, dynamic>());
  }

  /// GET/PATCH the caller's own company (`/companies/me/`).
  Future<Company> me() async {
    final data = await api.getJson('${path}me/');
    return Company.fromJson((data as Map).cast<String, dynamic>());
  }

  Future<Company> updateMe(Map<String, dynamic> body) async {
    final data = await api.patchJson('${path}me/', body);
    return Company.fromJson((data as Map).cast<String, dynamic>());
  }
}
