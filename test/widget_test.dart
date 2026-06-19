// Smoke test: the app boots to the splash screen without crashing.

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'package:stockbirch/app/config/app_config.dart';
import 'package:stockbirch/app/config/initial_binding.dart';
import 'package:stockbirch/app/data/services/storage_service.dart';
import 'package:stockbirch/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // get_storage relies on path_provider, whose platform channel isn't available
  // in the headless test VM. Stub it to a temp path so storage can initialise.
  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (call) async => '.',
    );
  });

  setUp(() async {
    await GetStorage.init(AppConfig.storageContainer);
    Get.reset();
    Get.put<StorageService>(await StorageService().init(), permanent: true);
    InitialBinding().dependencies();
  });

  testWidgets('App boots to splash without crashing', (tester) async {
    await tester.pumpWidget(const StockBirchApp());
    // Let the splash delay elapse and settle the route transition to login.
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(find.byType(StockBirchApp), findsOneWidget);
  });
}
