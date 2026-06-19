import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'storage_service.dart';

/// Holds the active [ThemeMode] (light / dark / system) and persists the
/// choice. The app reads [themeMode] in `GetMaterialApp` and rebuilds via
/// `Get.changeThemeMode` whenever it changes.
class ThemeService extends GetxService {
  final StorageService _storage = Get.find<StorageService>();

  final Rx<ThemeMode> _mode = ThemeMode.system.obs;
  ThemeMode get themeMode => _mode.value;

  bool get isDark => _mode.value == ThemeMode.dark;

  ThemeService init() {
    _mode.value = _decode(_storage.themeMode);
    return this;
  }

  void setMode(ThemeMode mode) {
    _mode.value = mode;
    _storage.saveThemeMode(_encode(mode));
    Get.changeThemeMode(mode);
  }

  /// Convenience for a header/settings toggle: light <-> dark.
  void toggle() =>
      setMode(_mode.value == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);

  ThemeMode _decode(String value) => switch (value) {
        'light' => ThemeMode.light,
        'dark' => ThemeMode.dark,
        _ => ThemeMode.system,
      };

  String _encode(ThemeMode mode) => switch (mode) {
        ThemeMode.light => 'light',
        ThemeMode.dark => 'dark',
        ThemeMode.system => 'system',
      };
}
