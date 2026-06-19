import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../config/app_colors.dart';

/// Consistent, brand-colored snackbars for success / error / info feedback.
class Snack {
  Snack._();

  static void success(String message, {String? title}) => _show(
        title ?? 'OK'.tr,
        message,
        AppColors.success,
        Icons.check_circle_outline,
      );

  static void error(String message, {String? title}) => _show(
        title ?? 'Failed'.tr,
        message,
        AppColors.danger,
        Icons.error_outline,
      );

  static void info(String message, {String? title}) => _show(
        title ?? '',
        message,
        AppColors.primary,
        Icons.info_outline,
      );

  static void _show(String title, String message, Color color, IconData icon) {
    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: color,
      colorText: Colors.white,
      icon: Icon(icon, color: Colors.white),
      margin: const EdgeInsets.all(12),
      borderRadius: 12,
      duration: const Duration(seconds: 3),
    );
  }
}
