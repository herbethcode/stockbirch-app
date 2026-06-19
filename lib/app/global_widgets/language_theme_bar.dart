import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../data/services/locale_service.dart';
import '../data/services/theme_service.dart';

/// Compact control letting the user switch language and toggle light/dark.
/// Reused on the login screen and in the dashboard app bar.
class LanguageThemeBar extends StatelessWidget {
  const LanguageThemeBar({super.key});

  @override
  Widget build(BuildContext context) {
    final themeService = Get.find<ThemeService>();
    final localeService = Get.find<LocaleService>();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // --- Language picker ---
        PopupMenuButton<String>(
          tooltip: 'Language'.tr,
          icon: const Icon(Icons.translate),
          onSelected: localeService.setLocale,
          itemBuilder: (_) => LocaleService.supported
              .map(
                (l) => PopupMenuItem<String>(
                  value: l.shortCode,
                  child: Row(
                    children: [
                      Text(l.flag, style: const TextStyle(fontSize: 18)),
                      const SizedBox(width: 10),
                      Text(l.label),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
        // --- Theme toggle ---
        Obx(
          () => IconButton(
            tooltip: themeService.isDark ? 'Light'.tr : 'Dark'.tr,
            icon: Icon(
              themeService.isDark
                  ? Icons.light_mode_outlined
                  : Icons.dark_mode_outlined,
            ),
            onPressed: themeService.toggle,
          ),
        ),
      ],
    );
  }
}
