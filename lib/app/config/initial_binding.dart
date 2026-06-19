import 'package:get/get.dart';

import '../data/providers/api_provider.dart';
import '../data/services/auth_service.dart';
import '../data/services/locale_service.dart';
import '../data/services/printer_service.dart';
import '../data/services/storage_service.dart';
import '../data/services/theme_service.dart';

/// Registers the long-lived singletons the whole app depends on.
///
/// [StorageService] must already be initialised (async) in `main()` before this
/// runs, so it is injected here as an existing instance; everything else can be
/// constructed synchronously.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<ApiProvider>(ApiProvider(), permanent: true);
    Get.put<AuthService>(AuthService().init(), permanent: true);
    Get.put<ThemeService>(ThemeService().init(), permanent: true);
    Get.put<LocaleService>(LocaleService().init(), permanent: true);
    Get.put<PrinterService>(PrinterService().init(), permanent: true);
  }
}
