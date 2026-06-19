import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../../data/providers/api_provider.dart';
import '../../data/services/auth_service.dart';
import '../../routes/app_pages.dart';

class LoginController extends GetxController {
  final AuthService _auth = Get.find<AuthService>();

  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  final isLoading = false.obs;
  final obscurePassword = true.obs;

  void toggleObscure() => obscurePassword.toggle();

  String? validateUsername(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Username is required.'.tr : null;

  String? validatePassword(String? v) =>
      (v == null || v.isEmpty) ? 'Password'.tr : null;

  Future<void> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    isLoading.value = true;
    try {
      await _auth.login(usernameController.text.trim(), passwordController.text);
      Get.offAllNamed(Routes.dashboard);
    } on ApiException catch (e) {
      _snack('Sign In'.tr, e.status == 401 ? 'Invalid credentials'.tr : e.message);
    } catch (_) {
      _snack('Sign In'.tr, 'Failed to load dashboard.'.tr);
    } finally {
      isLoading.value = false;
    }
  }

  void _snack(String title, String message) => Get.snackbar(
        title,
        message,
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.danger,
        colorText: Colors.white,
        margin: const EdgeInsets.all(12),
      );

  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
