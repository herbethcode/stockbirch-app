import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../global_widgets/app_scaffold.dart';
import '../../routes/app_pages.dart';
import 'platform_settings_controller.dart';

class PlatformSettingsView extends GetView<PlatformSettingsController> {
  const PlatformSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentRoute: Routes.platformSettings,
      title: 'Platform Settings'.tr,
      showBack: true,
      showBottomNav: false,
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Free trial'.tr,
                        style: const TextStyle(
                            fontWeight: FontWeight.w700, fontSize: 16)),
                    const SizedBox(height: 4),
                    Text(
                      'Applied to each new company when its owner verifies their email.'
                          .tr,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    Obx(() => SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text('Give new companies a free trial'.tr),
                          value: controller.trialEnabled.value,
                          onChanged: (v) => controller.trialEnabled.value = v,
                        )),
                    const SizedBox(height: 8),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextField(
                            controller: controller.lengthController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: InputDecoration(
                              labelText: 'Trial length'.tr,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Obx(() => DropdownButtonFormField<String>(
                                initialValue: controller.trialUnit.value,
                                decoration:
                                    InputDecoration(labelText: 'Unit'.tr),
                                items: [
                                  DropdownMenuItem(
                                      value: 'DAYS', child: Text('Days'.tr)),
                                  DropdownMenuItem(
                                      value: 'MONTHS',
                                      child: Text('Months'.tr)),
                                ],
                                onChanged: (v) => controller.trialUnit.value =
                                    v ?? 'DAYS',
                              )),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Obx(() => ElevatedButton(
                  onPressed:
                      controller.isSaving.value ? null : controller.save,
                  child: controller.isSaving.value
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.4, color: Colors.white),
                        )
                      : Text('Save Changes'.tr),
                )),
          ],
        );
      }),
    );
  }
}
