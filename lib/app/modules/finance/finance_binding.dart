import 'package:get/get.dart';

import 'finance_controllers.dart';

class AccountsBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => AccountsController());
}

class ExpensesBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => ExpensesController());
}

class JournalBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => JournalController());
}

class StatementsBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => StatementsController());
}

class OpeningBalancesBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => OpeningBalancesController());
}
