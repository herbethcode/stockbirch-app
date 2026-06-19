import 'package:flutter/widgets.dart';

/// Layout breakpoints for the adaptive shell.
///
///  * compact (phone)   : < 720   — Drawer overlay, single column
///  * wide   (tablet)   : 720–1100 — persistent sidebar
///  * desktop           : ≥ 1100  — persistent sidebar + multi-pane POS
///
/// Names are deliberately distinct from GetX's own `ScreenType` / `isPhone`
/// helpers to avoid extension-method collisions.
class Breakpoints {
  Breakpoints._();
  static const double wide = 720;
  static const double desktop = 1100;
}

extension ResponsiveContext on BuildContext {
  double get sbWidth => MediaQuery.sizeOf(this).width;

  /// Phone-sized: use the Drawer + single column.
  bool get isCompact => sbWidth < Breakpoints.wide;

  /// Tablet or larger: pin the sidebar inline.
  bool get isWide => sbWidth >= Breakpoints.wide;

  /// Desktop: enable the multi-pane desk POS.
  bool get isDesktopWide => sbWidth >= Breakpoints.desktop;
}
