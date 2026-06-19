import 'package:flutter/material.dart';

/// StockBirch brand palette (Indigo / Violet).
///
/// These tokens mirror the CoreUI Sass theme used by the web admin so the
/// Flutter POS shares one visual identity. See `admin/src/styles/style.scss`.
class AppColors {
  AppColors._();

  // --- Brand / semantic colors (shared by both themes) ---------------------
  static const Color primary = Color(0xFF4F46E5); // Indigo  — brand, buttons
  static const Color primaryHover = Color(0xFF4338CA); // Indigo (pressed)
  static const Color primaryLight = Color(0xFF7A73F0); // Indigo (dark surfaces)
  static const Color secondary = Color(0xFF6B7280); // Slate Gray — muted UI
  static const Color success = Color(0xFF16A34A); // Green  — positive
  static const Color info = Color(0xFF0EA5E9); // Sky    — info / data
  static const Color warning = Color(0xFFF59E0B); // Amber  — warnings
  static const Color danger = Color(0xFFE11D48); // Rose   — destructive
  static const Color light = Color(0xFFF5F5FB); // Soft Lilac — light surface
  static const Color dark = Color(0xFF1E1B3A); // Deep Indigo — dark surface

  // --- Light theme surfaces ------------------------------------------------
  static const Color lightBackground = Color(0xFFF5F5FB); // app scaffold
  static const Color lightSurface = Color(0xFFFFFFFF); // cards / sheets
  static const Color lightBorder = Color(0xFFE4E4ED);
  static const Color lightTextPrimary = Color(0xFF1E1B3A);
  static const Color lightTextSecondary = Color(0xFF6B7280);

  // --- Dark theme surfaces -------------------------------------------------
  static const Color darkBackground = Color(0xFF151331); // app scaffold
  static const Color darkSurface = Color(0xFF1E1B3A); // cards / sheets
  static const Color darkSurfaceAlt = Color(0xFF272350); // raised surfaces
  static const Color darkBorder = Color(0xFF353063);
  static const Color darkTextPrimary = Color(0xFFF5F5FB);
  static const Color darkTextSecondary = Color(0xFFA5A1C4);

  // --- Sidebar (Deep Indigo, same in both modes) ---------------------------
  static const Color sidebarBg = Color(0xFF1E1B3A);
  static const Color sidebarAccent = Color(0xFF4F46E5);
}
