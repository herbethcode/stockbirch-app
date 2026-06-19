import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../../data/models/product_model.dart';
import '../../global_widgets/app_scaffold.dart';
import '../../global_widgets/list_widgets.dart';
import '../../global_widgets/product_thumb.dart';
import '../../routes/app_pages.dart';
import '../../utils/formatters.dart';
import '../../utils/responsive.dart';
import 'pos_cart_panel.dart';
import 'pos_checkout_sheet.dart';
import 'pos_controller.dart';

class PosView extends GetView<PosController> {
  const PosView({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = context.isWide;

    return AppScaffold(
      currentRoute: Routes.pos,
      title: 'Point of Sale'.tr,
      actions: [_shopSelector(context)],
      bottomBar: wide ? null : const _CartBar(),
      body: wide
          ? Row(
              children: [
                const Expanded(child: _ProductsPane()),
                Container(
                  width: 380,
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    border: Border(
                      left: BorderSide(color: Theme.of(context).dividerColor),
                    ),
                  ),
                  child: const PosCartPanel(),
                ),
              ],
            )
          : const _ProductsPane(),
    );
  }

  Widget _shopSelector(BuildContext context) {
    return Obx(() {
      if (controller.shops.length < 2) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(right: 8),
        child: DropdownButton<String>(
          value: controller.selectedShopId.value,
          underline: const SizedBox.shrink(),
          icon: const Icon(Icons.store_mall_directory_outlined),
          hint: Text('Select shop…'.tr),
          items: controller.shops
              .map((s) => DropdownMenuItem(value: s.id, child: Text(s.name)))
              .toList(),
          onChanged: controller.changeShop,
        ),
      );
    });
  }
}

class _ProductsPane extends StatelessWidget {
  const _ProductsPane();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PosController>();
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: SearchField(
                  hint: 'Search product or scan SKU…'.tr,
                  onChanged: controller.onSearchChanged,
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                tooltip: 'Scan barcode'.tr,
                onPressed: controller.scanToCart,
                icon: const Icon(Icons.qr_code_scanner),
              ),
            ],
          ),
        ),
        Expanded(
          child: Obx(() {
            if (controller.isLoading.value) {
              return const Center(child: CircularProgressIndicator());
            }
            if (controller.error.value != null) {
              return StatusPlaceholder(
                icon: Icons.cloud_off,
                message: controller.error.value!,
                retryLabel: 'Search'.tr,
                onRetry: controller.loadProducts,
              );
            }
            if (controller.products.isEmpty) {
              return StatusPlaceholder(
                icon: Icons.inventory_2_outlined,
                message: 'No products match.'.tr,
              );
            }
            return GridView.builder(
              padding: EdgeInsets.fromLTRB(
                16,
                8,
                16,
                context.isCompact ? 100 : 16,
              ),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 180,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 0.82,
              ),
              itemCount: controller.products.length,
              itemBuilder: (context, i) =>
                  _ProductCard(product: controller.products[i]),
            );
          }),
        ),
      ],
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PosController>();
    final theme = Theme.of(context);
    final out = product.isOutOfStock;

    return Opacity(
      opacity: out ? 0.5 : 1,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: out ? null : () => controller.addToCart(product),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: ProductThumb(
                      image: product.image,
                      name: product.name,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      Formatters.money(product.price),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      out
                          ? 'Out'.tr
                          : Formatters.number(product.effectiveStock),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: out ? AppColors.danger : theme.hintColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Persistent bar (phone only) showing the running total + opening checkout.
class _CartBar extends StatelessWidget {
  const _CartBar();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PosController>();
    return Obx(() {
      if (controller.cart.isEmpty) return const SizedBox.shrink();
      return Material(
        color: AppColors.primary,
        child: InkWell(
          onTap: () => Get.bottomSheet(
            const PosCheckoutSheet(),
            isScrollControlled: true,
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: Colors.white,
                    child: Text(
                      '${controller.cart.length}',
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Current Sale'.tr,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    Formatters.money(controller.total),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.white,
                    size: 14,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }
}
