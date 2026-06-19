import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../utils/responsive.dart';
import 'app_bottom_nav.dart';
import 'app_header.dart';
import 'app_nav.dart';

/// Adaptive page shell shared by every main screen.
///
///  * **Phone** — the [AppHeader] shows a hamburger (or back arrow) and the menu
///    [Drawer]; a bottom "hot menu" links the top destinations.
///  * **Tablet / Desktop** — a persistent sidebar is pinned beside the content.
///
/// The global controls (notifications, language, theme, profile) appear only
/// when [showGlobalActions] is set — that is reserved for the Home screen.
/// Every other screen gets a clean bar with just its title and [actions].
class AppScaffold extends StatelessWidget {
  AppScaffold({
    super.key,
    required this.currentRoute,
    required this.title,
    required this.body,
    this.actions = const [],
    this.floatingActionButton,
    this.bottomBar,
    this.titleWidget,
    this.showBottomNav = true,
    this.showGlobalActions = false,
    this.showBack = false,
  });

  final String currentRoute;
  final String title;
  final Widget body;
  final List<Widget> actions;
  final Widget? floatingActionButton;
  final Widget? bottomBar;
  final Widget? titleWidget;

  /// Show the phone "hot menu" bottom navigation. Disable on focused screens.
  final bool showBottomNav;

  /// Show the global cluster (notifications/language/theme/profile). Home only.
  final bool showGlobalActions;

  /// Show a back arrow instead of the menu button (for pushed screens).
  final bool showBack;

  static const double _sidebarWidth = 274;
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (context.isWide) {
      // --- Persistent sidebar layout (tablet / desktop) ---
      return Scaffold(
        floatingActionButton: floatingActionButton,
        bottomSheet: bottomBar,
        body: Row(
          children: [
            Container(
              width: _sidebarWidth,
              decoration: BoxDecoration(
                color: theme.cardColor,
                border: Border(right: BorderSide(color: theme.dividerColor)),
              ),
              child: SafeArea(
                right: false,
                child: AppNav(currentRoute: currentRoute),
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  AppHeader(
                    title: title,
                    titleWidget: titleWidget,
                    actions: actions,
                    onBack: showBack ? Get.back : null,
                    showGlobalActions: showGlobalActions,
                  ),
                  Expanded(child: body),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // --- Drawer layout (phone) ---
    return Scaffold(
      key: _scaffoldKey,
      drawer: Drawer(
        child: AppNav(
          currentRoute: currentRoute,
          onNavigate: () => _scaffoldKey.currentState?.closeDrawer(),
        ),
      ),
      floatingActionButton: floatingActionButton,
      bottomSheet: bottomBar,
      bottomNavigationBar: showBottomNav
          ? AppBottomNav(currentRoute: currentRoute)
          : null,
      body: Column(
        children: [
          AppHeader(
            title: title,
            titleWidget: titleWidget,
            actions: actions,
            onBack: showBack ? Get.back : null,
            onMenu: showBack
                ? null
                : () => _scaffoldKey.currentState?.openDrawer(),
            showGlobalActions: showGlobalActions,
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}
