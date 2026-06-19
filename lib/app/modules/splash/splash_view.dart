import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/services/auth_service.dart';
import '../../data/services/storage_service.dart';
import '../../global_widgets/app_logo.dart';
import '../../routes/app_pages.dart';

/// Brief splash that decides the first destination: the intro slides on a fresh
/// install, otherwise the dashboard (if signed in) or the login screen.
class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _decide());
  }

  Future<void> _decide() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!Get.find<StorageService>().onboardingSeen) {
      Get.offAllNamed(Routes.onboarding);
      return;
    }
    final loggedIn = Get.find<AuthService>().isLoggedIn;
    Get.offAllNamed(loggedIn ? Routes.dashboard : Routes.login);
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(child: AppLogo(height: 72)),
    );
  }
}
