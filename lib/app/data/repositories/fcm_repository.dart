import 'package:get/get.dart';

import '../providers/api_provider.dart';

/// Talks to the backend `apps.notifications` FCM endpoints.
class FcmRepository {
  final ApiProvider _api = Get.find<ApiProvider>();

  /// Register / refresh this device's token. Safe to call on every app open and
  /// on every token refresh — the backend upserts by token.
  Future<void> registerToken({
    required String token,
    required String platform,
    String? deviceId,
    String? appVersion,
  }) async {
    await _api.postJson('/fcm/devices/', {
      'token': token,
      'platform': platform,
      'device_id': ?deviceId,
      'app_version': ?appVersion,
    });
  }

  /// Deactivate a token server-side (call on logout).
  Future<void> deactivateToken(String token) async {
    await _api.postJson('/fcm/devices/deactivate/', {'token': token});
  }
}
