import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../config/app_colors.dart';
import '../data/services/auth_service.dart';
import '../routes/app_pages.dart';

class _Dest {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final String route;
  final String? perm; // menu permission key (null = always visible)
  const _Dest(this.label, this.icon, this.activeIcon, this.route, {this.perm});
}

/// The phone "hot menu": a quick bottom navigation bar to the most-used
/// destinations. Each destination is a full screen with its own app bar.
/// Settings is intentionally the last item.
class AppBottomNav extends StatelessWidget {
  const AppBottomNav({super.key, required this.currentRoute});

  final String currentRoute;

  static const _items = <_Dest>[
    _Dest(
      'Dashboard',
      Icons.space_dashboard_outlined,
      Icons.space_dashboard,
      Routes.dashboard,
    ),
    _Dest(
      'Point of Sale',
      Icons.point_of_sale_outlined,
      Icons.point_of_sale,
      Routes.pos,
      perm: 'pos',
    ),
    _Dest(
      'Sales',
      Icons.receipt_long_outlined,
      Icons.receipt_long,
      Routes.sales,
      perm: 'sales',
    ),
    _Dest(
      'Products',
      Icons.inventory_2_outlined,
      Icons.inventory_2,
      Routes.products,
      perm: 'products',
    ),
    _Dest('Settings', Icons.settings_outlined, Icons.settings, Routes.settings,
        perm: 'settings'),
  ];

  void _go(String route) {
    if (route == currentRoute) return;
    if (route == Routes.dashboard) {
      Get.offAllNamed(route);
    } else {
      Get.toNamed(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = Get.find<AuthService>().currentUser.value;
    final items = _items
        .where((d) => d.perm == null || (user?.can(d.perm!) ?? false))
        .toList();
    return Material(
      color: theme.cardColor,
      child: SafeArea(
        top: false,
        child: Container(
          height: 62,
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: theme.dividerColor)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: items.map((d) {
              final selected = d.route == currentRoute;
              return Expanded(
                child: InkWell(
                  onTap: () => _go(d.route),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        selected ? d.activeIcon : d.icon,
                        size: 23,
                        color: selected ? AppColors.primary : theme.hintColor,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        d.label.tr,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: selected ? AppColors.primary : theme.hintColor,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
