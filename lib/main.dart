import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import 'app/config/app_config.dart';
import 'app/config/app_theme.dart';
import 'app/config/initial_binding.dart';
import 'app/data/services/locale_service.dart';
import 'app/data/services/notification_service.dart';
import 'app/data/services/storage_service.dart';
import 'app/data/services/theme_service.dart';
import 'app/routes/app_pages.dart';
import 'app/translations/app_translations.dart';
import 'app/utils/formatters.dart';
import 'firebase_options.dart';

/// Background / terminated-state message handler. Must be a top-level function.
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  // The OS displays the notification automatically; nothing else needed here.
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Edge-to-edge: draw behind the (transparent) system bars for a full-screen
  // look. SafeArea in the header/bottom-nav keeps content clear of the bars.
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ),
  );

  // Storage must be ready before any service reads tokens / preferences.
  final storage = await StorageService().init();
  Get.put<StorageService>(storage, permanent: true);

  // Show amounts with the company's currency from the first frame (cached from
  // a previous session; refreshed from the profile on login).
  Formatters.currency = storage.currency ?? AppConfig.defaultCurrency;

  // Register the remaining long-lived services before the first build.
  InitialBinding().dependencies();

  // Firebase + push notifications. Guarded: if Firebase isn't configured for
  // this platform yet, the app still runs (push just stays disabled).
  await _initPush();

  runApp(const StockBirchApp());
}

Future<void> _initPush() async {
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    final service = await NotificationService().init();
    Get.put<NotificationService>(service, permanent: true);
  } catch (e) {
    debugPrint('Push notifications unavailable: $e');
  }
}

class StockBirchApp extends StatelessWidget {
  const StockBirchApp({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Get.find<ThemeService>();
    final locale = Get.find<LocaleService>();

    return GetMaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,

      // --- Theming (light / dark from the brand palette) ---
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: theme.themeMode,

      // --- i18n (GetX translations, `.tr`) ---
      translations: AppTranslations(),
      locale: locale.current,
      fallbackLocale: LocaleService.fallback,

      // --- Routing ---
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
    );
  }
}
