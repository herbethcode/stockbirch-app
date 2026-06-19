import 'package:get/get.dart';

import '../modules/auth/auth_binding.dart';
import '../modules/auth/login_view.dart';
import '../modules/auth/otp_controller.dart';
import '../modules/auth/otp_view.dart';
import '../modules/auth/register_controller.dart';
import '../modules/auth/register_view.dart';
import '../modules/coming_soon/coming_soon_view.dart';
import '../modules/approvals/approvals_binding.dart';
import '../modules/approvals/approvals_view.dart';
import '../modules/categories/categories_binding.dart';
import '../modules/categories/categories_view.dart';
import '../modules/companies/companies_binding.dart';
import '../modules/companies/companies_view.dart';
import '../modules/finance/accounts_view.dart';
import '../modules/finance/expenses_view.dart';
import '../modules/finance/finance_binding.dart';
import '../modules/finance/journal_view.dart';
import '../modules/finance/opening_balances_view.dart';
import '../modules/finance/statements_view.dart';
import '../modules/inventory/inventory_binding.dart';
import '../modules/inventory/stock_list_view.dart';
import '../modules/inventory/stock_movements_view.dart';
import '../modules/customers/customers_binding.dart';
import '../modules/customers/customers_view.dart';
import '../modules/dashboard/dashboard_binding.dart';
import '../modules/dashboard/dashboard_view.dart';
import '../modules/onboarding/onboarding_view.dart';
import '../modules/pos/pos_binding.dart';
import '../modules/pos/pos_view.dart';
import '../modules/notifications/notifications_binding.dart';
import '../modules/notifications/notifications_view.dart';
import '../modules/products/products_binding.dart';
import '../modules/products/products_view.dart';
import '../modules/profile/profile_view.dart';
import '../modules/purchases/purchases_binding.dart';
import '../modules/purchases/purchases_view.dart';
import '../modules/reports/reports_binding.dart';
import '../modules/reports/reports_controller.dart';
import '../modules/reports/reports_view.dart';
import '../modules/returns/returns_binding.dart';
import '../modules/returns/returns_view.dart';
import '../modules/sales/sales_binding.dart';
import '../modules/sales/sales_view.dart';
import '../modules/settings/company_settings_binding.dart';
import '../modules/settings/company_settings_views.dart';
import '../modules/settings/platform_settings_controller.dart';
import '../modules/settings/platform_settings_view.dart';
import '../modules/settings/printers_view.dart';
import '../modules/settings/settings_view.dart';
import '../modules/staff/staff_binding.dart';
import '../modules/staff/staff_view.dart';
import '../modules/shops/shops_binding.dart';
import '../modules/shops/shops_view.dart';
import '../modules/splash/splash_view.dart';
import '../modules/suppliers/suppliers_binding.dart';
import '../modules/suppliers/suppliers_view.dart';

part 'app_routes.dart';

/// GetX route table. Each page declares its own [Bindings] so controllers are
/// created lazily on navigation and disposed when the route is popped.
///
/// The main shell screens use [Transition.noTransition] so the persistent
/// sidebar (on tablet/desktop) appears static while only the content swaps.
class AppPages {
  AppPages._();

  static const initial = Routes.splash;

  static final routes = <GetPage>[
    GetPage(
      name: Routes.splash,
      page: () => const SplashView(),
    ),
    GetPage(
      name: Routes.onboarding,
      page: () => const OnboardingView(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.login,
      page: () => const LoginView(),
      binding: AuthBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: Routes.register,
      page: () => const RegisterView(),
      binding: BindingsBuilder(
          () => Get.lazyPut<RegisterController>(() => RegisterController())),
    ),
    GetPage(
      name: Routes.verifyOtp,
      page: () => const OtpView(),
      binding: BindingsBuilder(
          () => Get.lazyPut<OtpController>(() => OtpController())),
    ),
    GetPage(
      name: Routes.dashboard,
      page: () => const DashboardView(),
      binding: DashboardBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.pos,
      page: () => const PosView(),
      binding: PosBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.products,
      page: () => const ProductsView(),
      binding: ProductsBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.customers,
      page: () => const CustomersView(),
      binding: CustomersBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.suppliers,
      page: () => const SuppliersView(),
      binding: SuppliersBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.sales,
      page: () => const SalesView(showStats: true),
      binding: SalesBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.invoices,
      page: () => const SalesView(
        route: Routes.invoices,
        title: 'Invoices',
        showStats: true,
        showBack: true,
      ),
      binding: SalesBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.returns,
      page: () => const ReturnsView(),
      binding: ReturnsBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.settings,
      page: () => const SettingsView(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.printers,
      page: () => const PrintersView(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.profile,
      page: () => const ProfileView(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.notifications,
      page: () => const NotificationsView(),
      binding: NotificationsBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.storeSettings,
      page: () => const StoreSettingsView(),
      binding: CompanySettingsBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.taxSettings,
      page: () => const TaxSettingsView(),
      binding: CompanySettingsBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.receiptSettings,
      page: () => const ReceiptSettingsView(),
      binding: CompanySettingsBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.platformSettings,
      page: () => const PlatformSettingsView(),
      binding: BindingsBuilder(() =>
          Get.lazyPut<PlatformSettingsController>(
              () => PlatformSettingsController())),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.notificationSettings,
      page: () => const NotificationSettingsView(),
      binding: CompanySettingsBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.companies,
      page: () => const CompaniesView(),
      binding: CompaniesBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.categories,
      page: () => const CategoriesView(),
      binding: CategoriesBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.stockLevels,
      page: () => const StockListView(
        route: Routes.stockLevels,
        title: 'Stock Levels',
        showStats: true,
      ),
      binding: StockBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.stockAdjustments,
      page: () => const StockListView(
        route: Routes.stockAdjustments,
        title: 'Stock Adjustments',
        editable: true,
      ),
      binding: StockBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.lowStock,
      page: () => const StockListView(
        route: Routes.lowStock,
        title: 'Low Stock Alerts',
        editable: true,
        emptyMessage: 'No low-stock items — you\'re well stocked.',
      ),
      binding: LowStockBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.stockMovements,
      page: () => const StockMovementsView(),
      binding: StockMovementsBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.purchases,
      page: () => const PurchasesView(),
      binding: PurchasesBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.approvalChain,
      page: () => const ApprovalsView(),
      binding: ApprovalsBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.chartOfAccounts,
      page: () => const AccountsView(),
      binding: AccountsBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.expenses,
      page: () => const ExpensesView(),
      binding: ExpensesBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.openingBalances,
      page: () => const OpeningBalancesView(),
      binding: OpeningBalancesBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.generalJournal,
      page: () => const JournalView(),
      binding: JournalBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.financialStatements,
      page: () => const StatementsView(),
      binding: StatementsBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.staff,
      page: () => const StaffView(),
      binding: StaffBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.advancedSalesReport,
      page: () => const ReportView(
        kind: ReportKind.advancedSales,
        route: Routes.advancedSalesReport,
        title: 'Advanced Sales',
      ),
      binding: ReportBinding(ReportKind.advancedSales),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.salesReport,
      page: () => const ReportView(
        kind: ReportKind.sales,
        route: Routes.salesReport,
        title: 'Sales Report',
      ),
      binding: ReportBinding(ReportKind.sales),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.inventoryReport,
      page: () => const ReportView(
        kind: ReportKind.inventory,
        route: Routes.inventoryReport,
        title: 'Inventory Report',
      ),
      binding: ReportBinding(ReportKind.inventory),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.profitLoss,
      page: () => const ReportView(
        kind: ReportKind.profitLoss,
        route: Routes.profitLoss,
        title: 'Profit & Loss',
      ),
      binding: ReportBinding(ReportKind.profitLoss),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.customerAnalytics,
      page: () => const ReportView(
        kind: ReportKind.customers,
        route: Routes.customerAnalytics,
        title: 'Customer Analytics',
      ),
      binding: ReportBinding(ReportKind.customers),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.shopsAdmin,
      page: () => const ShopsView(
        route: Routes.shopsAdmin,
        title: 'All Shops',
      ),
      binding: ShopsBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.myShops,
      page: () => const ShopsView(
        route: Routes.myShops,
        title: 'My Shops',
      ),
      binding: ShopsBinding(),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: Routes.comingSoon,
      page: () => const ComingSoonView(),
      transition: Transition.noTransition,
    ),
  ];
}
