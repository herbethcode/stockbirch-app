import 'package:flutter/material.dart';

import '../routes/app_pages.dart';
import 'app_colors.dart';

/// A single navigation destination. [route] is null for screens not yet built —
/// the menu routes those to the "Coming Soon" placeholder.
class NavEntry {
  final String label;
  final IconData? icon;
  final String? route;
  final String? badge;
  final Color badgeColor;
  final List<NavEntry> children;

  /// Menu permission key required to see this entry (null = always visible).
  final String? perm;

  const NavEntry({
    required this.label,
    this.icon,
    this.route,
    this.badge,
    this.badgeColor = AppColors.primary,
    this.children = const [],
    this.perm,
  });

  bool get hasChildren => children.isNotEmpty;
}

/// A titled group of entries, with optional role visibility.
class NavSection {
  final String title; // '' = no header
  final List<NavEntry> entries;
  final bool superAdmin; // show only to platform super admins
  final bool tenantOnly; // hide from super admins

  const NavSection({
    this.title = '',
    required this.entries,
    this.superAdmin = false,
    this.tenantOnly = false,
  });
}

/// Full menu, mirroring the web admin's `src/_nav.js`.
class NavConfig {
  NavConfig._();

  static const List<NavSection> sections = [
    NavSection(
      entries: [
        NavEntry(
          label: 'Dashboard',
          icon: Icons.speed_outlined,
          route: Routes.dashboard,
          badge: 'POS',
        ),
      ],
    ),

    // --- Platform Super Admin only ---
    NavSection(
      title: 'PLATFORM ADMIN',
      superAdmin: true,
      entries: [
        NavEntry(
          label: 'Tenants',
          icon: Icons.apartment_outlined,
          children: [
            NavEntry(label: 'All Companies', route: Routes.companies),
            NavEntry(label: 'All Shops', route: Routes.shopsAdmin),
          ],
        ),
        NavEntry(
          label: 'Platform Settings',
          icon: Icons.tune_outlined,
          route: Routes.platformSettings,
        ),
      ],
    ),

    // --- Tenant users only ---
    NavSection(
      title: 'MY BUSINESS',
      tenantOnly: true,
      entries: [
        NavEntry(
            label: 'My Shops',
            icon: Icons.storefront_outlined,
            route: Routes.myShops,
            perm: 'shops'),
      ],
    ),

    NavSection(
      title: 'SALES',
      entries: [
        NavEntry(
          label: 'Point of Sale',
          icon: Icons.point_of_sale,
          route: Routes.pos,
          perm: 'pos',
        ),
        NavEntry(
          label: 'Sales',
          icon: Icons.sell_outlined,
          perm: 'sales',
          children: [
            NavEntry(label: 'All Sales', route: Routes.sales),
            NavEntry(label: 'Invoices', route: Routes.invoices),
            NavEntry(label: 'Returns & Refunds', route: Routes.returns),
          ],
        ),
      ],
    ),

    NavSection(
      title: 'INVENTORY',
      entries: [
        NavEntry(
          label: 'Products',
          icon: Icons.fastfood_outlined,
          perm: 'products',
          children: [
            NavEntry(label: 'All Products', route: Routes.products),
            NavEntry(label: 'Add Product', route: Routes.products),
            NavEntry(label: 'Categories', route: Routes.categories),
          ],
        ),
        NavEntry(
          label: 'Stock',
          icon: Icons.warehouse_outlined,
          perm: 'inventory',
          children: [
            NavEntry(label: 'Stock Levels', route: Routes.stockLevels),
            NavEntry(label: 'Stock Movements', route: Routes.stockMovements),
            NavEntry(label: 'Stock Adjustments', route: Routes.stockAdjustments),
            NavEntry(
              label: 'Low Stock Alerts',
              route: Routes.lowStock,
              badge: 'ALERT',
              badgeColor: AppColors.danger,
            ),
          ],
        ),
      ],
    ),

    NavSection(
      title: 'PURCHASING',
      entries: [
        NavEntry(
            label: 'Purchase Orders',
            icon: Icons.local_shipping_outlined,
            route: Routes.purchases,
            perm: 'purchases'),
        NavEntry(
            label: 'Suppliers',
            icon: Icons.factory_outlined,
            route: Routes.suppliers,
            perm: 'suppliers'),
        NavEntry(
            label: 'Approval Chain',
            icon: Icons.verified_outlined,
            route: Routes.approvalChain,
            perm: 'approvals'),
      ],
    ),

    NavSection(
      title: 'FINANCE',
      entries: [
        NavEntry(
            label: 'Chart of Accounts',
            icon: Icons.menu_book_outlined,
            route: Routes.chartOfAccounts,
            perm: 'finance'),
        NavEntry(
            label: 'Expenses',
            icon: Icons.payments_outlined,
            route: Routes.expenses,
            perm: 'finance'),
        NavEntry(
            label: 'Opening Balances',
            icon: Icons.balance_outlined,
            route: Routes.openingBalances,
            perm: 'finance'),
        NavEntry(
            label: 'Financial Statements',
            icon: Icons.description_outlined,
            route: Routes.financialStatements,
            perm: 'finance'),
        NavEntry(
            label: 'General Journal',
            icon: Icons.list_alt_outlined,
            route: Routes.generalJournal,
            perm: 'finance'),
      ],
    ),

    NavSection(
      title: 'PEOPLE',
      entries: [
        NavEntry(
            label: 'Customers',
            icon: Icons.people_alt_outlined,
            route: Routes.customers,
            perm: 'customers'),
        NavEntry(
            label: 'Staff',
            icon: Icons.badge_outlined,
            route: Routes.staff,
            perm: 'staff'),
      ],
    ),

    NavSection(
      title: 'REPORTS & ANALYTICS',
      entries: [
        NavEntry(
          label: 'Reports',
          icon: Icons.show_chart_outlined,
          perm: 'reports',
          children: [
            NavEntry(
                label: 'Advanced Sales',
                route: Routes.advancedSalesReport,
                badge: 'NEW',
                badgeColor: AppColors.info),
            NavEntry(label: 'Sales Report', route: Routes.salesReport),
            NavEntry(label: 'Inventory Report', route: Routes.inventoryReport),
            NavEntry(label: 'Profit & Loss', route: Routes.profitLoss),
            NavEntry(label: 'Customer Analytics', route: Routes.customerAnalytics),
          ],
        ),
      ],
    ),

    NavSection(
      title: 'SETTINGS',
      entries: [
        NavEntry(
          label: 'Settings',
          icon: Icons.settings_outlined,
          perm: 'settings',
          children: [
            NavEntry(label: 'Store Settings', route: Routes.storeSettings),
            NavEntry(label: 'Tax & Currency', route: Routes.taxSettings),
            NavEntry(label: 'Receipt Settings', route: Routes.receiptSettings),
            NavEntry(label: 'User Roles', route: Routes.staff),
            NavEntry(label: 'Notifications', route: Routes.notificationSettings),
          ],
        ),
      ],
    ),
  ];
}
