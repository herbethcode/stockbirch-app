import 'package:get/get.dart';

import '../../data/models/company_model.dart';
import '../../data/providers/api_provider.dart';
import '../../data/repositories/repositories.dart';
import '../../data/services/storage_service.dart';
import '../../global_widgets/snackbars.dart';
import '../../utils/formatters.dart';

/// Loads and saves the caller's own company (`/companies/me/`). Shared by the
/// Store, Tax & Currency, Receipt and Notification settings screens — each of
/// which edits a different subset of the same company record.
class CompanySettingsController extends GetxController {
  final CompanyRepository _repo = CompanyRepository();

  final StorageService _storage = Get.find<StorageService>();

  final isLoading = false.obs;
  final isSaving = false.obs;
  final error = RxnString();
  final company = Rxn<Company>();

  /// Cache the company's currency so amounts everywhere show the right code.
  void _applyCurrency(Company? c) {
    final code = c?.currency ?? '';
    if (code.isNotEmpty) {
      Formatters.currency = code;
      _storage.saveCurrency(code);
    }
  }

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    isLoading.value = true;
    error.value = null;
    try {
      company.value = await _repo.me();
      _applyCurrency(company.value);
    } on ApiException catch (e) {
      error.value = e.message;
    } catch (_) {
      error.value = 'Could not load company settings.'.tr;
    } finally {
      isLoading.value = false;
    }
  }

  Future<bool> save(Map<String, dynamic> body) async {
    isSaving.value = true;
    try {
      company.value = await _repo.updateMe(body);
      _applyCurrency(company.value);
      Snack.success('Settings saved.'.tr);
      return true;
    } on ApiException catch (e) {
      Snack.error(e.message);
      return false;
    } catch (_) {
      Snack.error('Could not save settings.'.tr);
      return false;
    } finally {
      isSaving.value = false;
    }
  }
}
