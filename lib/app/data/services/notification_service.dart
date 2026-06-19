import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';

import '../../config/app_config.dart';
import '../repositories/fcm_repository.dart';
import 'storage_service.dart';

/// Owns Firebase Cloud Messaging: requests permission, obtains the device
/// token, registers it with the backend (on app open and on every refresh),
/// shows foreground notifications and routes notification taps.
///
/// Everything is guarded — if Firebase isn't configured for the current
/// platform yet, the service simply stays disabled and the app runs normally.
class NotificationService extends GetxService {
  final StorageService _storage = Get.find<StorageService>();
  final FcmRepository _repo = FcmRepository();
  final _local = FlutterLocalNotificationsPlugin();

  bool _enabled = false;
  String? _token;

  static const _androidChannel = AndroidNotificationChannel(
    'stockbirch_default',
    'StockBirch',
    description: 'Sales, stock and account alerts',
    importance: Importance.high,
  );

  /// Call once after `Firebase.initializeApp` has succeeded in `main()`.
  Future<NotificationService> init() async {
    try {
      final messaging = FirebaseMessaging.instance;

      await messaging.requestPermission(alert: true, badge: true, sound: true);

      if (!kIsWeb) await _setupLocalNotifications();

      // Foreground messages -> show a local notification (mobile/desktop).
      FirebaseMessaging.onMessage.listen(_onForegroundMessage);

      // Taps that opened/awoke the app.
      FirebaseMessaging.onMessageOpenedApp.listen(_onMessageOpened);
      final initial = await messaging.getInitialMessage();
      if (initial != null) _onMessageOpened(initial);

      // Keep the token fresh for the rest of the session.
      messaging.onTokenRefresh.listen((t) {
        _token = t;
        _registerIfPossible();
      });

      _enabled = true;

      // Token fetch is best-effort and must NOT disable the service if it fails
      // (e.g. web without a VAPID key) — we retry it on login.
      await _refreshToken();
      await _registerIfPossible(); // register if already logged in
    } catch (e) {
      _enabled = false;
      debugPrint('NotificationService disabled (Firebase not ready): $e');
    }
    return this;
  }

  /// Fetch the FCM token. Non-fatal; logs a clear hint when it can't.
  Future<void> _refreshToken() async {
    try {
      final messaging = FirebaseMessaging.instance;
      if (kIsWeb) {
        final key = AppConfig.fcmVapidKey;
        if (key.isEmpty) {
          debugPrint(
            'FCM web: no VAPID key set — getToken() will fail. Set '
            'AppConfig.fcmVapidKey to your Web Push certificate key pair.',
          );
        }
        _token = await messaging.getToken(vapidKey: key.isEmpty ? null : key);
      } else {
        _token = await messaging.getToken();
      }
      debugPrint('FCM token: ${_token ?? "(null)"}');
    } catch (e) {
      debugPrint('FCM getToken failed: $e');
    }
  }

  Future<void> _setupLocalNotifications() async {
    const initSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );
    await _local.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: (resp) => _routeFromData(
        resp.payload == null ? const {} : {'route': resp.payload!},
      ),
    );
    await _local
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(_androidChannel);
  }

  void _onForegroundMessage(RemoteMessage message) {
    final n = message.notification;
    if (n == null || kIsWeb) return; // web shows its own via the SW
    _local.show(
      id: n.hashCode,
      title: n.title,
      body: n.body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _androidChannel.id,
          _androidChannel.name,
          channelDescription: _androidChannel.description,
          icon: '@mipmap/ic_launcher',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      ),
      payload: message.data['route'] as String?,
    );
  }

  void _onMessageOpened(RemoteMessage message) => _routeFromData(message.data);

  void _routeFromData(Map<String, dynamic> data) {
    final route = data['route'] as String?;
    if (route != null && route.isNotEmpty) {
      Get.toNamed(route);
    }
  }

  /// Register the current token with the backend (requires an authed session).
  Future<void> _registerIfPossible() async {
    if (!_enabled || _token == null || !_storage.isLoggedIn) return;
    try {
      await _repo.registerToken(
        token: _token!,
        platform: _platform,
        appVersion: AppConfig.appName,
      );
      debugPrint('FCM token registered with server ($_platform).');
    } catch (e) {
      debugPrint('FCM token registration failed: $e');
    }
  }

  /// Call right after a successful login so the token is attached to the user.
  /// Retries the token fetch in case it wasn't available before login.
  Future<void> syncToken() async {
    if (_enabled && _token == null) await _refreshToken();
    await _registerIfPossible();
  }

  /// Call on logout to stop pushes to this device.
  Future<void> clearToken() async {
    if (!_enabled || _token == null) return;
    try {
      await _repo.deactivateToken(_token!);
    } catch (_) {}
  }

  String get _platform {
    if (kIsWeb) return 'web';
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return 'ios';
      case TargetPlatform.android:
        return 'android';
      default:
        return 'web';
    }
  }
}
