import 'package:get/get.dart';

import '../../global_widgets/snackbars.dart';
import '../../routes/app_pages.dart';
import '../../utils/formatters.dart';
import '../models/user_model.dart';
import '../providers/api_provider.dart';
import 'notification_service.dart';
import 'storage_service.dart';

/// Owns the authenticated session: login, logout, the current [UserModel] and
/// refreshing the profile from `/api/users/me/`.
class AuthService extends GetxService {
  final ApiProvider _api = Get.find<ApiProvider>();
  final StorageService _storage = Get.find<StorageService>();

  /// The signed-in user, observable so the UI reacts to login/logout.
  final Rxn<UserModel> currentUser = Rxn<UserModel>();

  bool get isLoggedIn => _storage.isLoggedIn && currentUser.value != null;

  /// Guards against firing the "session ended" flow more than once when several
  /// in-flight requests all fail to refresh at the same time.
  bool _sessionExpiredHandled = false;

  AuthService init() {
    currentUser.value = _storage.user; // hydrate from cache on startup
    if (isLoggedIn) {
      refreshCurrency(); // keep the currency code fresh
      _refreshProfileSilently(); // refresh menu permissions / profile on launch
    }
    return this;
  }

  /// Best-effort profile refresh so menu permissions (and other profile fields)
  /// reflect server-side changes on app launch. Never throws.
  Future<void> _refreshProfileSilently() async {
    try {
      await fetchProfile();
    } catch (_) {
      // Offline / transient — keep the cached profile.
    }
  }

  /// Pull the company's currency code from `/companies/me/` and cache it so all
  /// money values show the right code. Best-effort (e.g. Super Admins have no
  /// company → ignored).
  Future<void> refreshCurrency() async {
    try {
      final data = await _api.getJson('/companies/me/') as Map<String, dynamic>;
      final code = data['currency'] as String?;
      if (code != null && code.isNotEmpty) {
        Formatters.currency = code;
        await _storage.saveCurrency(code);
      }
    } catch (_) {
      // Non-fatal: fall back to the cached / default currency.
    }
  }

  /// POST /api/auth/login/ — stores tokens + the embedded user profile.
  ///
  /// The backend's `USERNAME_FIELD` is `email`, so the credential is always
  /// sent under the `email` key even though the UI labels it "Username".
  Future<UserModel> login(String username, String password) async {
    final data = await _api.postJson('/auth/login/', {
      'email': username,
      'password': password,
    }) as Map<String, dynamic>;
    return _applySession(data);
  }

  /// POST /api/auth/register/ — self-service signup. Creates the company + owner
  /// (inactive) and triggers the verification email. Returns the email to verify.
  Future<String> register({
    required String companyName,
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    final data = await _api.postJson('/auth/register/', {
      'company_name': companyName,
      'full_name': fullName,
      'email': email,
      'phone': phone,
      'password': password,
    }) as Map<String, dynamic>;
    return (data['email'] as String?) ?? email;
  }

  /// POST /api/auth/verify-otp/ — activate the account with the emailed code and
  /// sign the user in (stores tokens + profile, like [login]).
  Future<UserModel> verifyOtp(String email, String code) async {
    final data = await _api.postJson('/auth/verify-otp/', {
      'email': email,
      'code': code,
    }) as Map<String, dynamic>;
    return _applySession(data);
  }

  /// POST /api/auth/resend-otp/ — email a fresh verification code.
  Future<void> resendOtp(String email) async {
    await _api.postJson('/auth/resend-otp/', {'email': email});
  }

  /// Persist tokens + profile from an auth response and bring the session up.
  Future<UserModel> _applySession(Map<String, dynamic> data) async {
    await _storage.saveTokens(
      access: data['access'] as String,
      refresh: data['refresh'] as String?,
    );

    final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
    await _storage.saveUser(user);
    currentUser.value = user;
    _sessionExpiredHandled = false; // a fresh session can expire again later
    await refreshCurrency();

    // Attach this device's push token to the freshly logged-in user.
    if (Get.isRegistered<NotificationService>()) {
      await Get.find<NotificationService>().syncToken();
    }
    return user;
  }

  /// GET /api/users/me/ — refresh the cached profile (e.g. on app resume).
  Future<UserModel> fetchProfile() async {
    final data =
        await _api.getJson('/users/me/') as Map<String, dynamic>;
    final user = UserModel.fromJson(data);
    await _storage.saveUser(user);
    currentUser.value = user;
    return user;
  }

  /// PATCH /api/users/me/ — update the signed-in user's own profile (name,
  /// phone, password and/or avatar) and refresh the cached copy. Pass only the
  /// fields to change; supply [imagePath] to upload a new profile picture.
  Future<UserModel> updateProfile(
    Map<String, dynamic> body, {
    String? imagePath,
  }) async {
    final Map<String, dynamic> data;
    if (imagePath != null && imagePath.isNotEmpty) {
      data = await _api.patchMultipart(
        '/users/me/',
        fields: body.map((k, v) => MapEntry(k, '${v ?? ''}')),
        filePath: imagePath,
      ) as Map<String, dynamic>;
    } else {
      data = await _api.patchJson('/users/me/', body) as Map<String, dynamic>;
    }
    final user = UserModel.fromJson(data);
    await _storage.saveUser(user);
    currentUser.value = user;
    return user;
  }

  Future<void> logout() async {
    // Stop pushes to this device first (endpoint needs the session token).
    if (Get.isRegistered<NotificationService>()) {
      await Get.find<NotificationService>().clearToken();
    }
    await _storage.clearAuth();
    currentUser.value = null;
  }

  /// Tear down the session and return to login when the backend has invalidated
  /// us — i.e. the account was disabled or its company deactivated, so the
  /// transparent token refresh failed. Tokens are already cleared by the
  /// [ApiProvider]; here we reset the in-memory user and navigate.
  Future<void> handleSessionExpired() async {
    if (_sessionExpiredHandled) return;
    _sessionExpiredHandled = true;
    // The session token is already gone, so we can't deregister the push token
    // server-side; just drop the in-memory user and bounce to login.
    currentUser.value = null;
    Snack.error('Your session has ended. Please sign in again.'.tr);
    Get.offAllNamed(Routes.login);
  }
}
