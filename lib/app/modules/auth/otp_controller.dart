import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/providers/api_provider.dart';
import '../../data/services/auth_service.dart';
import '../../global_widgets/snackbars.dart';
import '../../routes/app_pages.dart';

/// Email verification: enter the 6-digit code emailed after registration to
/// activate the account and sign in.
class OtpController extends GetxController {
  final AuthService _auth = Get.find<AuthService>();

  /// The email being verified, passed via route arguments.
  late final String email = (Get.arguments as String?) ?? '';

  final codeController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  final isLoading = false.obs;
  final isResending = false.obs;
  final secondsLeft = 0.obs; // resend cooldown
  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    _startCooldown();
  }

  void _startCooldown() {
    secondsLeft.value = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (secondsLeft.value <= 1) {
        secondsLeft.value = 0;
        t.cancel();
      } else {
        secondsLeft.value--;
      }
    });
  }

  String? validateCode(String? v) {
    if (v == null || v.trim().length != 6) return 'Enter the 6-digit code.'.tr;
    return null;
  }

  Future<void> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    isLoading.value = true;
    try {
      await _auth.verifyOtp(email, codeController.text.trim());
      Get.offAllNamed(Routes.dashboard);
    } on ApiException catch (e) {
      Snack.error(e.message, title: 'Verify email'.tr);
    } catch (_) {
      Snack.error('Verification failed.'.tr, title: 'Verify email'.tr);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> resend() async {
    if (secondsLeft.value > 0 || isResending.value) return;
    isResending.value = true;
    try {
      await _auth.resendOtp(email);
      Snack.success('A new code has been sent to your email.'.tr);
      _startCooldown();
    } on ApiException catch (e) {
      Snack.error(e.message);
    } catch (_) {
      Snack.error('Could not resend the code.'.tr);
    } finally {
      isResending.value = false;
    }
  }

  @override
  void onClose() {
    _timer?.cancel();
    codeController.dispose();
    super.onClose();
  }
}
