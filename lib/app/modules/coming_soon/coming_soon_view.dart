import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../../global_widgets/app_scaffold.dart';
import '../../routes/app_pages.dart';

/// Placeholder for menu destinations whose screens are not built yet. The
/// page name is passed via `Get.toNamed(..., arguments: label)`.
class ComingSoonView extends StatelessWidget {
  const ComingSoonView({super.key});

  @override
  Widget build(BuildContext context) {
    final label = (Get.arguments as String?) ?? 'Coming Soon';
    final theme = Theme.of(context);

    return AppScaffold(
      currentRoute: Routes.comingSoon,
      title: label.tr,
      showBack: true,
      showBottomNav: false,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.10),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.rocket_launch_outlined,
                    size: 48, color: AppColors.primary),
              ),
              const SizedBox(height: 20),
              Text(
                label.tr,
                style: theme.textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Coming Soon'.tr,
                style: theme.textTheme.titleMedium
                    ?.copyWith(color: AppColors.primary),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Text(
                  'This feature is under development and will be available soon.'
                      .tr,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium
                      ?.copyWith(color: theme.hintColor),
                ),
              ),
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () => Get.back(),
                icon: const Icon(Icons.arrow_back),
                label: Text('Go Back'.tr),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
