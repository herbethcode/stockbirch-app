import 'package:get/get.dart';

import 'inventory_controller.dart';

/// Stock Levels & Stock Adjustments — full product list.
class StockBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<InventoryController>(() => InventoryController());
  }
}

/// Low Stock — products at/below reorder level.
class LowStockBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<InventoryController>(() => InventoryController(lowStock: true));
  }
}

class StockMovementsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<StockMovementsController>(() => StockMovementsController());
  }
}
