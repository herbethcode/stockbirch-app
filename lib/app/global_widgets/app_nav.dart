import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';

import '../config/app_colors.dart';
import '../config/app_config.dart';
import '../config/nav_config.dart';
import '../data/services/auth_service.dart';
import '../routes/app_pages.dart';

/// The full StockBirch menu, rendered identically inside the phone [Drawer] and
/// the persistent tablet/desktop sidebar. Mirrors the web admin's `_nav.js`:
/// titled sections, collapsible groups, badges and role-based visibility.
class AppNav extends StatefulWidget {
  const AppNav({super.key, required this.currentRoute, this.onNavigate});

  final String currentRoute;

  /// Called after a destination is chosen (e.g. to close the Drawer on phone).
  final VoidCallback? onNavigate;

  @override
  State<AppNav> createState() => _AppNavState();
}

class _AppNavState extends State<AppNav> {
  final _expanded = <String>{};

  @override
  void initState() {
    super.initState();
    // Auto-expand the group that contains the current route.
    for (final section in NavConfig.sections) {
      for (final e in section.entries) {
        if (e.hasChildren &&
            e.children.any((c) => c.route == widget.currentRoute)) {
          _expanded.add(e.label);
        }
      }
    }
  }

  bool get _isSuperAdmin =>
      Get.find<AuthService>().currentUser.value?.isSuperAdmin ?? false;

  void _go(String? route, String label) {
    widget.onNavigate?.call();
    if (route == null) {
      Get.toNamed(Routes.comingSoon, arguments: label, preventDuplicates: false);
      return;
    }
    if (route == widget.currentRoute) return;
    if (route == Routes.dashboard) {
      Get.offAllNamed(route);
    } else {
      Get.toNamed(route);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = Get.find<AuthService>().currentUser.value;
    final theme = Theme.of(context);

    final visibleSections = NavConfig.sections.where((s) {
      if (s.superAdmin && !_isSuperAdmin) return false;
      if (s.tenantOnly && _isSuperAdmin) return false;
      return true;
    });

    // Menu permission gate: entries without a [perm] are always shown.
    bool canSee(NavEntry e) =>
        e.perm == null || (user?.can(e.perm!) ?? false);

    return Column(
      children: [
        // --- Brand + user header (gradient brand banner) ---
        Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primary, AppColors.dark],
            ),
          ),
          padding: EdgeInsets.fromLTRB(
              20, MediaQuery.of(context).padding.top + 20, 16, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SvgPicture.asset(
                AppConfig.logoFullDark,
                height: 30,
                semanticsLabel: AppConfig.appName,
              ),
              if (user != null) ...[
                const SizedBox(height: 20),
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.18),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        (user.firstName.isEmpty ? '?' : user.firstName[0])
                            .toUpperCase(),
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w800,
                          fontSize: 19,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.fullName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 15.5,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              user.companyName ?? user.roleDisplay,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),

        // --- Scrollable menu ---
        Expanded(
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 8),
            children: [
              for (final section in visibleSections)
                ...() {
                  final entries = section.entries.where(canSee).toList();
                  if (entries.isEmpty) return const <Widget>[];
                  return <Widget>[
                    if (section.title.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 14, 16, 6),
                        child: Text(
                          section.title.tr,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: AppColors.secondary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                    for (final entry in entries) _entry(entry, theme),
                  ];
                }(),
            ],
          ),
        ),

        // --- Logout ---
        const Divider(height: 1),
        ListTile(
          leading: const Icon(Icons.logout, color: AppColors.danger),
          title: Text('Logout'.tr,
              style: const TextStyle(
                  color: AppColors.danger, fontWeight: FontWeight.w600)),
          onTap: () async {
            widget.onNavigate?.call();
            await Get.find<AuthService>().logout();
            Get.offAllNamed(Routes.login);
          },
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _entry(NavEntry entry, ThemeData theme) {
    if (entry.hasChildren) return _group(entry, theme);

    final selected = entry.route != null && entry.route == widget.currentRoute;
    return _NavTile(
      label: entry.label.tr,
      icon: entry.icon,
      selected: selected,
      badge: entry.badge,
      badgeColor: entry.badgeColor,
      onTap: () => _go(entry.route, entry.label),
    );
  }

  Widget _group(NavEntry entry, ThemeData theme) {
    final isOpen = _expanded.contains(entry.label);
    final hasActiveChild =
        entry.children.any((c) => c.route == widget.currentRoute);

    return Column(
      children: [
        _NavTile(
          label: entry.label.tr,
          icon: entry.icon,
          selected: hasActiveChild && !isOpen,
          trailing: Icon(
            isOpen ? Icons.expand_less : Icons.expand_more,
            size: 20,
            color: AppColors.secondary,
          ),
          onTap: () => setState(() {
            if (isOpen) {
              _expanded.remove(entry.label);
            } else {
              _expanded.add(entry.label);
            }
          }),
        ),
        AnimatedCrossFade(
          duration: const Duration(milliseconds: 180),
          crossFadeState:
              isOpen ? CrossFadeState.showFirst : CrossFadeState.showSecond,
          firstChild: Column(
            children: entry.children
                .map((c) => _NavTile(
                      label: c.label.tr,
                      indented: true,
                      selected: c.route != null &&
                          c.route == widget.currentRoute,
                      badge: c.badge,
                      badgeColor: c.badgeColor,
                      onTap: () => _go(c.route, c.label),
                    ))
                .toList(),
          ),
          secondChild: const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.label,
    required this.onTap,
    this.icon,
    this.selected = false,
    this.indented = false,
    this.badge,
    this.badgeColor = AppColors.primary,
    this.trailing,
  });

  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool selected;
  final bool indented;
  final String? badge;
  final Color badgeColor;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.primary : null;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 1),
      child: Material(
        color: selected
            ? AppColors.primary.withValues(alpha: 0.10)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.fromLTRB(indented ? 44 : 14, 11, 12, 11),
            child: Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20, color: color),
                  const SizedBox(width: 14),
                ],
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: color,
                      fontWeight:
                          selected ? FontWeight.w700 : FontWeight.w500,
                      fontSize: indented ? 13.5 : 14.5,
                    ),
                  ),
                ),
                if (badge != null) _Badge(text: badge!, color: badgeColor),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text, required this.color});
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(
            color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700),
      ),
    );
  }
}
