import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../../config/app_config.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/locale_service.dart';
import '../../data/services/theme_service.dart';
import '../../global_widgets/app_scaffold.dart';
import '../../routes/app_pages.dart';

/// Settings hub — the last item in the bottom "hot menu". Groups appearance,
/// language, the business settings sub-pages and the account actions.
class SettingsView extends StatelessWidget {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentRoute: Routes.settings,
      title: 'Settings'.tr,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          _Section(title: 'Appearance'.tr, children: const [_ThemeSelector()]),
          _Section(title: 'Language'.tr, children: const [_LanguageSelector()]),
          _Section(
            title: 'SETTINGS'.tr,
            children: [
              _RouteTile(
                  icon: Icons.store_mall_directory_outlined,
                  label: 'Store Settings'.tr,
                  route: Routes.storeSettings),
              _RouteTile(
                  icon: Icons.percent_outlined,
                  label: 'Tax & Currency'.tr,
                  route: Routes.taxSettings),
              _RouteTile(
                  icon: Icons.receipt_long_outlined,
                  label: 'Receipt Settings'.tr,
                  route: Routes.receiptSettings),
              ListTile(
                shape: _tileShape,
                leading: const Icon(Icons.print_outlined,
                    color: AppColors.primary),
                title: Text('Printers'.tr),
                subtitle: Text('Bluetooth, Wi-Fi or USB receipt printer'.tr),
                trailing: const Icon(Icons.chevron_right, size: 20),
                onTap: () => Get.toNamed(Routes.printers),
              ),
              _RouteTile(
                  icon: Icons.admin_panel_settings_outlined,
                  label: 'User Roles'.tr,
                  route: Routes.staff),
              _RouteTile(
                  icon: Icons.notifications_none_rounded,
                  label: 'Notifications'.tr,
                  route: Routes.notificationSettings),
            ],
          ),
          _Section(
            title: 'Account'.tr,
            children: [
              _RouteTile(
                  icon: Icons.person_outline,
                  label: 'Profile'.tr,
                  route: Routes.profile),
              ListTile(
                shape: _tileShape,
                leading: const Icon(Icons.logout, color: AppColors.danger),
                title: Text('Logout'.tr,
                    style: const TextStyle(
                        color: AppColors.danger, fontWeight: FontWeight.w600)),
                onTap: () async {
                  await Get.find<AuthService>().logout();
                  Get.offAllNamed(Routes.login);
                },
              ),
            ],
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              '${AppConfig.appName} · v1.0.0',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppColors.secondary),
            ),
          ),
        ],
      ),
    );
  }
}

final _tileShape =
    RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
          child: Text(
            title.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: AppColors.secondary,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.6,
            ),
          ),
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Column(children: children),
          ),
        ),
      ],
    );
  }
}

/// Navigates to a built route.
class _RouteTile extends StatelessWidget {
  const _RouteTile(
      {required this.icon, required this.label, required this.route});
  final IconData icon;
  final String label;
  final String route;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      shape: _tileShape,
      leading: Icon(icon, color: AppColors.primary),
      title: Text(label),
      trailing: const Icon(Icons.chevron_right, size: 20),
      onTap: () => Get.toNamed(route),
    );
  }
}

class _ThemeSelector extends StatelessWidget {
  const _ThemeSelector();

  @override
  Widget build(BuildContext context) {
    final service = Get.find<ThemeService>();
    final modes = {
      ThemeMode.system: ('Auto'.tr, Icons.brightness_auto_outlined),
      ThemeMode.light: ('Light'.tr, Icons.light_mode_outlined),
      ThemeMode.dark: ('Dark'.tr, Icons.dark_mode_outlined),
    };
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Obx(
        () => Row(
          children: modes.entries.map((e) {
            final selected = service.themeMode == e.key;
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => service.setMode(e.key),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: selected
                          ? AppColors.primary.withValues(alpha: 0.12)
                          : Colors.transparent,
                      border: Border.all(
                          color: selected
                              ? AppColors.primary
                              : Theme.of(context).dividerColor),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Icon(e.value.$2,
                            color: selected ? AppColors.primary : null),
                        const SizedBox(height: 6),
                        Text(e.value.$1,
                            style: TextStyle(
                                color: selected ? AppColors.primary : null,
                                fontWeight: FontWeight.w600,
                                fontSize: 13)),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _LanguageSelector extends StatelessWidget {
  const _LanguageSelector();

  @override
  Widget build(BuildContext context) {
    final service = Get.find<LocaleService>();
    return Column(
      children: LocaleService.supported.map((l) {
        return Obx(() {
          final selected = service.currentShortCode == l.shortCode;
          return ListTile(
            shape: _tileShape,
            leading: Text(l.flag, style: const TextStyle(fontSize: 22)),
            title: Text(l.label),
            trailing: selected
                ? const Icon(Icons.check_circle, color: AppColors.primary)
                : const Icon(Icons.circle_outlined, color: AppColors.secondary),
            onTap: () => service.setLocale(l.shortCode),
          );
        });
      }).toList(),
    );
  }
}
