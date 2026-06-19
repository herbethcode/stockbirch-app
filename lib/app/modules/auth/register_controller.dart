import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/providers/api_provider.dart';
import '../../data/services/auth_service.dart';
import '../../global_widgets/snackbars.dart';
import '../../routes/app_pages.dart';

/// Self-service signup: collects the business + owner details, registers the
/// account and routes to OTP verification.
class RegisterController extends GetxController {
  final AuthService _auth = Get.find<AuthService>();

  final companyController = TextEditingController();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  final isLoading = false.obs;
  final obscurePassword = true.obs;

  void toggleObscure() => obscurePassword.toggle();

  String? required(String? v, String label) =>
      (v == null || v.trim().isEmpty) ? '@f is required.'.trParams({'f': label}) : null;

  String? validateEmail(String? v) {
    if (v == null || v.trim().isEmpty) return 'Email is required.'.tr;
    final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
    return ok ? null : 'Enter a valid email.'.tr;
  }

  String? validatePassword(String? v) =>
      (v == null || v.length < 8) ? 'Password must be at least 8 characters.'.tr : null;

  Future<void> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    isLoading.value = true;
    try {
      final email = await _auth.register(
        companyName: companyController.text.trim(),
        fullName: nameController.text.trim(),
        email: emailController.text.trim(),
        phone: phoneController.text.trim(),
        password: passwordController.text,
      );
      Get.toNamed(Routes.verifyOtp, arguments: email);
    } on ApiException catch (e) {
      Snack.error(e.message, title: 'Sign Up'.tr);
    } catch (_) {
      Snack.error('Could not create your account.'.tr, title: 'Sign Up'.tr);
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    companyController.dispose();
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
