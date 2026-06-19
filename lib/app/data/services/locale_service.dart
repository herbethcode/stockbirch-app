import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'storage_service.dart';

/// Supported app languages, mirroring the web admin's `LOCALES`.
class AppLocale {
  final String code; // GetX locale, e.g. 'en_US'
  final String shortCode; // persisted code, e.g. 'en'
  final String label;
  final String flag;
  const AppLocale(this.code, this.shortCode, this.label, this.flag);

  Locale get locale {
    final parts = code.split('_');
    return Locale(parts[0], parts.length > 1 ? parts[1] : null);
  }
}

/// Manages the active language and persists the choice.
class LocaleService extends GetxService {
  final StorageService _storage = Get.find<StorageService>();

  static const List<AppLocale> supported = [
    AppLocale('en_US', 'en', 'English', '🇬🇧'),
    AppLocale('sw_TZ', 'sw', 'Kiswahili', '🇹🇿'),
  ];

  static const Locale fallback = Locale('en', 'US');

  final Rx<Locale> _current = fallback.obs;
  Locale get current => _current.value;

  LocaleService init() {
    _current.value = _resolve(_storage.localeCode);
    return this;
  }

  void setLocale(String shortCode) {
    final loc = supported.firstWhere(
      (l) => l.shortCode == shortCode,
      orElse: () => supported.first,
    );
    _current.value = loc.locale;
    _storage.saveLocale(loc.shortCode);
    Get.updateLocale(loc.locale);
  }

  String get currentShortCode => _current.value.languageCode;

  Locale _resolve(String? shortCode) {
    final match = supported.firstWhere(
      (l) => l.shortCode == shortCode,
      orElse: () => supported.first,
    );
    return match.locale;
  }
}
