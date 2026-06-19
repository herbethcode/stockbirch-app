import 'dart:convert';
import 'dart:typed_data';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import '../../config/app_config.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';

/// Thrown for any non-2xx API response. Carries the HTTP [status] and the
/// parsed error [data] (typically `{ "detail": "..." }` from DRF).
class ApiException implements Exception {
  final int status;
  final dynamic data;
  ApiException(this.status, this.data);

  /// Best-effort human message, matching the web admin's `ApiError`.
  String get message {
    final d = data;
    if (d is String && d.isNotEmpty) return d;
    if (d is Map) {
      if (d['detail'] is String) return d['detail'] as String;
      // DRF field errors -> "field: first error"
      for (final entry in d.entries) {
        final v = entry.value;
        if (v is List && v.isNotEmpty) return '${entry.key}: ${v.first}';
        if (v is String) return '${entry.key}: $v';
      }
    }
    return 'Request failed ($status)';
  }

  @override
  String toString() => 'ApiException($status): $message';
}

/// GetConnect-based HTTP client for the StockBirch backend.
///
/// Ported from `admin/src/services/api.js`:
///   * attaches `Authorization: Bearer <access>` to every authenticated call;
///   * on a `401`, transparently refreshes the access token **once** using the
///     stored refresh token, then retries the original request;
///   * never refreshes for the auth endpoints themselves (login / refresh),
///     where a 401 means "bad credentials", not "expired session".
class ApiProvider extends GetConnect {
  StorageService get _storage => Get.find<StorageService>();

  static const _authPaths = ['/auth/login/', '/auth/refresh/'];
  bool _isAuthPath(String url) => _authPaths.any(url.contains);

  @override
  void onInit() {
    httpClient.baseUrl = AppConfig.apiBaseUrl;
    httpClient.timeout = AppConfig.apiTimeout;
    httpClient.defaultContentType = 'application/json';
    httpClient.maxAuthRetries = 1;

    // Attach the bearer token to every outgoing request.
    httpClient.addRequestModifier<Object?>((request) {
      final token = _storage.accessToken;
      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }
      return request;
    });

    // Runs only on a 401. Refresh + re-attach token, then GetConnect retries.
    httpClient.addAuthenticator<Object?>((request) async {
      // Don't try to refresh for the auth endpoints, or with no refresh token.
      if (_isAuthPath(request.url.toString()) ||
          (_storage.refreshToken ?? '').isEmpty) {
        return request;
      }
      final ok = await _refreshAccessToken();
      if (ok) {
        request.headers['Authorization'] = 'Bearer ${_storage.accessToken}';
      }
      return request;
    });

    super.onInit();
  }

  /// Exchange the stored refresh token for a new access token.
  /// Clears the session on failure (matches the web admin behaviour).
  Future<bool> _refreshAccessToken() async {
    final refresh = _storage.refreshToken;
    if (refresh == null || refresh.isEmpty) {
      await _endSession();
      return false;
    }
    final res = await post('/auth/refresh/', {'refresh': refresh});
    if (res.statusCode == 200 && res.body is Map) {
      final body = res.body as Map;
      await _storage.saveTokens(
        access: body['access'] as String,
        refresh: body['refresh'] as String?,
      );
      return true;
    }
    // Refresh was rejected — the session is dead (expired, or the account /
    // company was disabled). Clear tokens and drive the app back to login.
    await _endSession();
    return false;
  }

  /// Clear stored tokens and notify the [AuthService] so the UI logs out.
  Future<void> _endSession() async {
    await _storage.clearAuth();
    if (Get.isRegistered<AuthService>()) {
      await Get.find<AuthService>().handleSessionExpired();
    }
  }

  // ----------------------------------------------------------- typed helpers
  // Each unwraps the Response, throwing [ApiException] on a non-2xx status and
  // returning the decoded JSON body otherwise.

  Future<dynamic> getJson(String path, {Map<String, dynamic>? query}) async =>
      _unwrap(await get(path, query: _stringify(query)));

  Future<dynamic> postJson(String path, dynamic body) async =>
      _unwrap(await post(path, body));

  Future<dynamic> putJson(String path, dynamic body) async =>
      _unwrap(await put(path, body));

  Future<dynamic> patchJson(String path, dynamic body) async =>
      _unwrap(await patch(path, body));

  Future<dynamic> deleteJson(String path) async => _unwrap(await delete(path));

  /// GET raw bytes (e.g. a server-generated PDF) with the bearer token.
  /// Refreshes the access token once on a 401, then retries. Uses `package:http`
  /// because GetConnect mangles binary bodies through its JSON decoder.
  Future<Uint8List> getBytes(String path) async {
    final uri = Uri.parse('${AppConfig.apiBaseUrl}$path');
    Future<http.Response> fetch() => http.get(uri, headers: {
          if ((_storage.accessToken ?? '').isNotEmpty)
            'Authorization': 'Bearer ${_storage.accessToken}',
        });

    var res = await fetch();
    if (res.statusCode == 401 && await _refreshAccessToken()) {
      res = await fetch();
    }
    if (res.statusCode >= 200 && res.statusCode < 300) return res.bodyBytes;
    throw ApiException(res.statusCode, res.body);
  }

  /// PATCH a multipart/form-data body (text [fields] + an optional file), used
  /// for avatar uploads. Refreshes the access token once on a 401, then retries.
  /// Uses `package:http` because GetConnect's multipart handling is limited.
  Future<dynamic> patchMultipart(
    String path, {
    Map<String, String> fields = const {},
    String? filePath,
    String fileField = 'avatar',
  }) async {
    final uri = Uri.parse('${AppConfig.apiBaseUrl}$path');

    Future<http.StreamedResponse> send() async {
      final req = http.MultipartRequest('PATCH', uri);
      if ((_storage.accessToken ?? '').isNotEmpty) {
        req.headers['Authorization'] = 'Bearer ${_storage.accessToken}';
      }
      req.fields.addAll(fields);
      if (filePath != null && filePath.isNotEmpty) {
        req.files.add(await http.MultipartFile.fromPath(fileField, filePath));
      }
      return req.send();
    }

    var streamed = await send();
    if (streamed.statusCode == 401 && await _refreshAccessToken()) {
      streamed = await send();
    }
    final res = await http.Response.fromStream(streamed);
    return _unwrap(Response(
      statusCode: res.statusCode,
      body: res.body.isEmpty ? null : jsonDecode(res.body),
      bodyString: res.body,
    ));
  }

  dynamic _unwrap(Response res) {
    final code = res.statusCode ?? 0;
    if (code >= 200 && code < 300) return res.body;
    if (res.hasError && code == 0) {
      // Network / timeout — no HTTP status.
      throw ApiException(0, res.statusText ?? 'Network error');
    }
    throw ApiException(code, res.body);
  }

  Map<String, String>? _stringify(Map<String, dynamic>? query) {
    if (query == null) return null;
    return query.map((k, v) => MapEntry(k, '$v'));
  }
}
