import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/providers/api_provider.dart';
import '../../global_widgets/snackbars.dart';

/// Super-admin global settings — currently the default free-trial length applied
/// to every new company when its owner verifies their email.
class PlatformSettingsController extends GetxController {
  final ApiProvider _api = Get.find<ApiProvider>();

  static const path = '/platform-settings/';

  final isLoading = true.obs;
  final isSaving = false.obs;

  final trialEnabled = true.obs;
  final trialUnit = 'DAYS'.obs; // DAYS | MONTHS
  final lengthController = TextEditingController(text: '14');

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    try {
      final data = await _api.getJson(path) as Map<String, dynamic>;
      trialEnabled.value = data['trial_enabled'] as bool? ?? true;
      trialUnit.value = data['trial_unit'] as String? ?? 'DAYS';
      lengthController.text = '${data['trial_length'] ?? 14}';
    } on ApiException catch (e) {
      Snack.error(e.message);
    } catch (_) {
      Snack.error('Could not load settings.'.tr);
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> save() async {
    final length = int.tryParse(lengthController.text.trim()) ?? 0;
    if (length < 1) {
      Snack.error('Trial length must be at least 1.'.tr);
      return;
    }
    isSaving.value = true;
    try {
      await _api.patchJson(path, {
        'trial_enabled': trialEnabled.value,
        'trial_length': length,
        'trial_unit': trialUnit.value,
      });
      Snack.success('Settings saved.'.tr);
    } on ApiException catch (e) {
      Snack.error(e.message);
    } catch (_) {
      Snack.error('Could not save settings.'.tr);
    } finally {
      isSaving.value = false;
    }
  }

  @override
  void onClose() {
    lengthController.dispose();
    super.onClose();
  }
}
