import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../../data/models/product_model.dart';
import '../../global_widgets/app_scaffold.dart';
import '../../global_widgets/list_widgets.dart';
import '../../global_widgets/product_thumb.dart';
import '../../routes/app_pages.dart';
import '../../utils/formatters.dart';
import 'product_form_view.dart';
import 'products_controller.dart';

class ProductsView extends GetView<ProductsController> {
  const ProductsView({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentRoute: Routes.products,
      title: 'Products'.tr,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.to(() => const ProductFormView()),
        icon: const Icon(Icons.add),
        label: Text('New Product'.tr),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SearchField(
              hint: 'Search name or SKU…'.tr,
              onChanged: controller.onSearchChanged,
            ),
          ),
          Expanded(
            child: PaginatedListView<Product>(
              controller: controller,
              emptyMessage: 'No products yet — add some under Products.'.tr,
              itemBuilder: (context, p) => _ProductTile(product: p),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProductsController>();
    final theme = Theme.of(context);
    final lowOrOut = product.isOutOfStock || product.isLowStock;

    return Card(
      child: ListTile(
        onTap: () => Get.to(() => ProductFormView(product: product)),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: ProductThumb(
            image: product.image,
            name: product.name,
            size: 44,
            fontSize: 18,
          ),
        ),
        title: Text(product.name,
            maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text('${'SKU'.tr}: ${product.sku}',
            style: theme.textTheme.bodySmall),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(Formatters.money(product.price),
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(
              product.isOutOfStock
                  ? 'Out'.tr
                  : '${Formatters.number(product.effectiveStock)} ${'In stock'.tr}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: lowOrOut ? AppColors.warning : AppColors.success,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        onLongPress: () => controller.confirmDelete(product),
      ),
    );
  }
}
