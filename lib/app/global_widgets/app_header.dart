import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../config/app_colors.dart';
import '../config/app_config.dart';
import '../data/services/auth_service.dart';
import '../routes/app_pages.dart';

/// Top header used by [AppScaffold].
///
/// The global controls (notifications, language, theme, profile) live **only on
/// the Home screen** — set [showGlobalActions] there. Every other screen gets a
/// clean, focused bar: a back/menu button, its title and its own [actions].
class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.title,
    this.titleWidget,
    this.actions = const [],
    this.onMenu,
    this.onBack,
    this.showGlobalActions = false,
  });

  final String title;
  final Widget? titleWidget;

  /// Screen-specific actions (search, add, filters …).
  final List<Widget> actions;

  /// Phone hamburger that opens the menu drawer.
  final VoidCallback? onMenu;

  /// Back button for pushed screens (takes priority over [onMenu]).
  final VoidCallback? onBack;

  /// Show the global notification / language / theme / profile cluster.
  /// Reserved for the Home screen.
  final bool showGlobalActions;

  static const double height = 64;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget? leading;
    if (onBack != null) {
      leading = IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: onBack,
        tooltip: 'Go Back'.tr,
      );
    } else if (onMenu != null) {
      leading = IconButton(
        icon: const Icon(Icons.menu),
        onPressed: onMenu,
        tooltip: 'Menu',
      );
    }

    return Material(
      color: theme.cardColor,
      child: SafeArea(
        bottom: false,
        child: Container(
          height: height,
          padding: EdgeInsets.only(left: leading != null ? 4 : 20, right: 8),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: theme.dividerColor)),
          ),
          child: Row(
            children: [
              ?leading,
              Expanded(
                child:
                    titleWidget ??
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
              ),
              ...actions,
              if (showGlobalActions) ...[
                const _NotificationButton(),
                const SizedBox(width: 4),
                const _ProfileMenu(),
                const SizedBox(width: 4),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationButton extends StatelessWidget {
  const _NotificationButton();

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Notifications'.tr,
      onPressed: () => Get.toNamed(Routes.notifications),
      icon: Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(Icons.notifications_none_rounded),
          Positioned(
            right: -1,
            top: -1,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: AppColors.danger,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Theme.of(context).cardColor,
                  width: 1.4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileMenu extends StatelessWidget {
  const _ProfileMenu();

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthService>();
    final theme = Theme.of(context);

    return PopupMenuButton<String>(
      tooltip: 'Account'.tr,
      offset: const Offset(0, 48),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onSelected: (v) async {
        switch (v) {
          case 'profile':
            Get.toNamed(Routes.profile);
          case 'settings':
            Get.toNamed(Routes.settings);
          case 'logout':
            await auth.logout();
            Get.offAllNamed(Routes.login);
        }
      },
      itemBuilder: (_) {
        final user = auth.currentUser.value;
        return [
          PopupMenuItem<String>(
            enabled: false,
            child: Row(
              children: [
                _Avatar(
                  initial: _initial(user?.firstName),
                  radius: 18,
                  imageUrl: AppConfig.mediaUrl(user?.avatar),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?.fullName ?? '',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      if (user != null)
                        Text(
                          user.companyName ?? user.roleDisplay,
                          style: theme.textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const PopupMenuDivider(),
          PopupMenuItem<String>(
            value: 'profile',
            child: _row(Icons.person_outline, 'Profile'.tr),
          ),
          PopupMenuItem<String>(
            value: 'settings',
            child: _row(Icons.settings_outlined, 'Settings'.tr),
          ),
          const PopupMenuDivider(),
          PopupMenuItem<String>(
            value: 'logout',
            child: _row(Icons.logout, 'Logout'.tr, color: AppColors.danger),
          ),
        ];
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Obx(
          () => _Avatar(
            initial: _initial(auth.currentUser.value?.firstName),
            radius: 17,
            imageUrl: AppConfig.mediaUrl(auth.currentUser.value?.avatar),
          ),
        ),
      ),
    );
  }

  String _initial(String? name) =>
      (name == null || name.isEmpty) ? '?' : name[0].toUpperCase();

  Widget _row(IconData icon, String label, {Color? color}) => Row(
    children: [
      Icon(icon, size: 18, color: color),
      const SizedBox(width: 12),
      Text(label, style: TextStyle(color: color)),
    ],
  );
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.initial, this.radius = 17, this.imageUrl});
  final String initial;
  final double radius;
  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: const Color(0xFF4F46E5),
        backgroundImage: NetworkImage(imageUrl!),
      );
    }
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF6366F1), Color(0xFF4F46E5)],
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        initial,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: radius * 0.9,
        ),
      ),
    );
  }
}
