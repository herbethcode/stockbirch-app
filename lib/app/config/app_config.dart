/// App-wide constants: API endpoints, storage keys and brand assets.
class AppConfig {
  AppConfig._();

  static const String appName = 'StockBirch';

  /// Base URL of the Django REST backend (see `config/urls.py`).
  ///
  /// Override at build time with:
  ///   flutter run --dart-define=API_BASE_URL=https://api.example.com/api
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://192.168.1.129:8000/api',
  );

  static const Duration apiTimeout = Duration(seconds: 30);

  /// Origin that serves uploaded media (the API host, without the `/api` suffix).
  static String get mediaOrigin =>
      apiBaseUrl.replaceAll(RegExp(r'/api/?$'), '');

  /// Resolve an avatar/logo path returned by the API to an absolute URL.
  /// The backend normally returns an absolute URL already, but this guards
  /// against a root-relative path slipping through.
  static String mediaUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    return '$mediaOrigin${path.startsWith('/') ? '' : '/'}$path';
  }

  // --- get_storage keys (mirror the web admin's localStorage keys) ---------
  static const String storageContainer = 'stockbirch';
  static const String kAccessToken = 'sb_access';
  static const String kRefreshToken = 'sb_refresh';
  static const String kUser = 'sb_user';
  static const String kLocale = 'sb_locale';
  static const String kThemeMode = 'sb_theme';
  static const String kOnboardingSeen = 'sb_onboarding_seen';
  static const String kPrinter = 'sb_printer';
  static const String kPaperSize = 'sb_paper_size';
  static const String kCurrency = 'sb_currency';

  // --- Brand assets --------------------------------------------------------
  static const String logoMark = 'assets/logo/logo_mark.svg';
  static const String logoFullLight = 'assets/logo/logo_full_light.svg';
  static const String logoFullDark = 'assets/logo/logo_full_dark.svg';

  // --- Default formatting --------------------------------------------------
  static const String defaultCurrency = 'TZS';

  // --- Push notifications (FCM) --------------------------------------------
  /// Web Push certificate "key pair" — REQUIRED for FCM on the **web**.
  /// Without it `getToken()` fails on web, so no token reaches the server.
  ///
  /// Get it from: Firebase console → Project settings → Cloud Messaging →
  /// "Web Push certificates" → copy the "Key pair" string.
  ///
  /// Paste it as [_fcmVapidKeyDefault] below, OR pass it at build time with
  /// `--dart-define=FCM_VAPID_KEY=...`. Not needed on Android/iOS.
  static const String _fcmVapidKeyDefault =
      ''; // ⬅️ paste your Web Push certificate key pair here
  static const String fcmVapidKey = String.fromEnvironment(
    'FCM_VAPID_KEY',
    defaultValue: _fcmVapidKeyDefault,
  );
}
