import 'package:get/get.dart';

import 'reports_controller.dart';

class ReportBinding extends Bindings {
  ReportBinding(this.kind);
  final ReportKind kind;

  @override
  void dependencies() => Get.lazyPut(() => ReportController(kind));
}
