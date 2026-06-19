import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../global_widgets/app_logo.dart';
import '../../global_widgets/language_theme_bar.dart';
import 'register_controller.dart';

class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text('Create account'.tr)),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Align(
                    alignment: Alignment.topRight,
                    child: LanguageThemeBar(),
                  ),
                  const SizedBox(height: 8),
                  const AppLogo(height: 56),
                  const SizedBox(height: 22),
                  Text(
                    'Create your account'.tr,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Start your StockBirch free trial'.tr,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: theme.hintColor),
                  ),
                  const SizedBox(height: 24),
                  Form(
                    key: controller.formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextFormField(
                          controller: controller.companyController,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: 'Business name'.tr,
                            prefixIcon: const Icon(Icons.storefront_outlined),
                          ),
                          validator: (v) =>
                              controller.required(v, 'Business name'.tr),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: controller.nameController,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: 'Full name'.tr,
                            prefixIcon: const Icon(Icons.person_outline),
                          ),
                          validator: (v) =>
                              controller.required(v, 'Full name'.tr),
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: controller.emailController,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          autocorrect: false,
                          decoration: InputDecoration(
                            labelText: 'Email'.tr,
                            prefixIcon: const Icon(Icons.email_outlined),
                          ),
                          validator: controller.validateEmail,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: controller.phoneController,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          decoration: InputDecoration(
                            labelText: 'Phone'.tr,
                            prefixIcon: const Icon(Icons.phone_outlined),
                          ),
                          validator: (v) => controller.required(v, 'Phone'.tr),
                        ),
                        const SizedBox(height: 16),
                        Obx(
                          () => TextFormField(
                            controller: controller.passwordController,
                            obscureText: controller.obscurePassword.value,
                            textInputAction: TextInputAction.done,
                            onFieldSubmitted: (_) => controller.submit(),
                            decoration: InputDecoration(
                              labelText: 'Password'.tr,
                              prefixIcon: const Icon(Icons.lock_outline),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  controller.obscurePassword.value
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                                onPressed: controller.toggleObscure,
                              ),
                            ),
                            validator: controller.validatePassword,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Obx(
                          () => ElevatedButton(
                            onPressed: controller.isLoading.value
                                ? null
                                : controller.submit,
                            child: controller.isLoading.value
                                ? const SizedBox(
                                    height: 22,
                                    width: 22,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.4,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text('Create account'.tr),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Already have an account?'.tr,
                          style: theme.textTheme.bodyMedium),
                      TextButton(
                        onPressed: () => Get.back(),
                        child: Text('Sign In'.tr),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
