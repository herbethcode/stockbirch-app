import 'dart:convert';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../../config/app_config.dart';
import '../models/user_model.dart';

/// Thin, typed wrapper around [GetStorage] for the values the app persists:
/// JWT tokens, the cached user profile, the chosen locale and theme mode.
///
/// Registered as a permanent GetX service in `main()`.
class StorageService extends GetxService {
  final GetStorage _box = GetStorage(AppConfig.storageContainer);

  Future<StorageService> init() async {
    await GetStorage.init(AppConfig.storageContainer);
    return this;
  }

  // --- Auth tokens ---------------------------------------------------------
  String? get accessToken => _box.read<String>(AppConfig.kAccessToken);
  String? get refreshToken => _box.read<String>(AppConfig.kRefreshToken);

  Future<void> saveTokens({required String access, String? refresh}) async {
    await _box.write(AppConfig.kAccessToken, access);
    if (refresh != null) await _box.write(AppConfig.kRefreshToken, refresh);
  }

  bool get isLoggedIn => (accessToken ?? '').isNotEmpty;

  // --- Cached user profile -------------------------------------------------
  UserModel? get user {
    final raw = _box.read<String>(AppConfig.kUser);
    if (raw == null || raw.isEmpty) return null;
    try {
      return UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveUser(UserModel user) =>
      _box.write(AppConfig.kUser, jsonEncode(user.toJson()));

  Future<void> clearAuth() async {
    await _box.remove(AppConfig.kAccessToken);
    await _box.remove(AppConfig.kRefreshToken);
    await _box.remove(AppConfig.kUser);
  }

  // --- Locale --------------------------------------------------------------
  String? get localeCode => _box.read<String>(AppConfig.kLocale);
  Future<void> saveLocale(String code) => _box.write(AppConfig.kLocale, code);

  // --- Theme mode ('light' | 'dark' | 'system') ----------------------------
  String get themeMode => _box.read<String>(AppConfig.kThemeMode) ?? 'system';
  Future<void> saveThemeMode(String mode) =>
      _box.write(AppConfig.kThemeMode, mode);

  // --- Onboarding (first-install intro slides) ------------------------------
  bool get onboardingSeen =>
      _box.read<bool>(AppConfig.kOnboardingSeen) ?? false;
  Future<void> markOnboardingSeen() =>
      _box.write(AppConfig.kOnboardingSeen, true);

  // --- Default receipt printer ---------------------------------------------
  /// The saved default printer as a `{name, address, connectionType}` map, so
  /// it can be re-matched against a fresh scan (BLE/USB) or re-opened by IP
  /// (network) on the next launch.
  Map<String, dynamic>? get printer {
    final raw = _box.read<String>(AppConfig.kPrinter);
    if (raw == null || raw.isEmpty) return null;
    try {
      return (jsonDecode(raw) as Map).cast<String, dynamic>();
    } catch (_) {
      return null;
    }
  }

  Future<void> savePrinter(Map<String, dynamic> printer) =>
      _box.write(AppConfig.kPrinter, jsonEncode(printer));

  Future<void> clearPrinter() => _box.remove(AppConfig.kPrinter);

  /// Receipt paper width in millimetres (58 or 80). Defaults to 80.
  int get paperSize => _box.read<int>(AppConfig.kPaperSize) ?? 80;
  Future<void> savePaperSize(int mm) => _box.write(AppConfig.kPaperSize, mm);

  // --- Company currency (cached so amounts show the right code at startup) --
  String? get currency => _box.read<String>(AppConfig.kCurrency);
  Future<void> saveCurrency(String code) =>
      _box.write(AppConfig.kCurrency, code);
}
