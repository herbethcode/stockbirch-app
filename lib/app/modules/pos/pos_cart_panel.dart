import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../../data/models/customer_model.dart';
import '../../data/models/product_model.dart';
import '../../utils/formatters.dart';
import 'pos_controller.dart';

/// The "Current Sale" panel: cart lines, customer, payment method and totals.
///
/// Reused in two layouts:
///  * phone   — inside a modal bottom sheet ([PosCheckoutSheet]).
///  * desktop — pinned as the right-hand pane of the desk POS.
class PosCartPanel extends GetView<PosController> {
  const PosCartPanel({super.key, this.showHandle = false});

  /// Show a drag handle (used when presented as a bottom sheet).
  final bool showHandle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        if (showHandle)
          Container(
            margin: const EdgeInsets.only(top: 10, bottom: 4),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.dividerColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 12, 6),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Current Sale'.tr,
                  style: theme.textTheme.titleLarge,
                ),
              ),
              Obx(
                () => controller.cart.isEmpty
                    ? const SizedBox.shrink()
                    : TextButton.icon(
                        onPressed: controller.clearCart,
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: Text('Clear sale'.tr),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.danger,
                        ),
                      ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: Obx(
            () => controller.cart.isEmpty
                ? _emptyCart(theme)
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                    children: [
                      ...controller.cart.values.map(
                        (l) => _CartLineTile(productId: l.product.id),
                      ),
                      const Divider(height: 28),
                      Text('Customer'.tr, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Obx(() => _customerSelector(context)),
                      const SizedBox(height: 20),
                      Text('Payment'.tr, style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      Obx(() => _paymentSelector()),
                      Obx(
                        () =>
                            controller.paymentMethod.value ==
                                PaymentMethod.mobile
                            ? Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: TextField(
                                  keyboardType: TextInputType.phone,
                                  onChanged: (v) =>
                                      controller.mobilePhone.value = v,
                                  decoration: InputDecoration(
                                    labelText:
                                        'Pay by mobile — number to charge'.tr,
                                    hintText: 'e.g. 07XX XXX XXX'.tr,
                                    prefixIcon: const Icon(Icons.smartphone),
                                  ),
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
          ),
        ),
        _SummaryFooter(),
      ],
    );
  }

  Widget _emptyCart(ThemeData theme) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.shopping_cart_outlined, size: 44, color: theme.dividerColor),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Text(
            'Tap products to start a sale.'.tr,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor),
          ),
        ),
      ],
    ),
  );

  Widget _customerSelector(BuildContext context) {
    final selected = controller.selectedCustomer.value;
    return InkWell(
      onTap: () => _pickCustomer(context),
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: const InputDecoration(),
        child: Row(
          children: [
            const Icon(Icons.person_outline, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                selected?.name ?? 'Walk-in'.tr,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            if (selected != null)
              IconButton(
                icon: const Icon(Icons.close, size: 18),
                onPressed: () => controller.selectedCustomer.value = null,
              ),
            const Icon(Icons.expand_more),
          ],
        ),
      ),
    );
  }

  Widget _paymentSelector() {
    Widget chip(String value, String label, IconData icon) {
      final active = controller.paymentMethod.value == value;
      return Expanded(
        child: GestureDetector(
          onTap: () => controller.paymentMethod.value = value,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: active
                  ? AppColors.primary.withValues(alpha: 0.12)
                  : Colors.transparent,
              border: Border.all(
                color: active ? AppColors.primary : AppColors.secondary,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Icon(
                  icon,
                  color: active ? AppColors.primary : AppColors.secondary,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    color: active ? AppColors.primary : AppColors.secondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        chip(PaymentMethod.cash, 'Cash'.tr, Icons.payments_outlined),
        chip(PaymentMethod.credit, 'Credit'.tr, Icons.schedule),
        chip(PaymentMethod.mobile, 'Mobile'.tr, Icons.smartphone),
      ],
    );
  }

  void _pickCustomer(BuildContext context) {
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.7,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.directions_walk),
              title: Text('Walk-in'.tr),
              onTap: () {
                controller.selectedCustomer.value = null;
                Get.back();
              },
            ),
            const Divider(height: 1),
            Flexible(
              child: Obx(
                () => ListView.builder(
                  shrinkWrap: true,
                  itemCount: controller.customers.length,
                  itemBuilder: (_, i) {
                    final Customer c = controller.customers[i];
                    return ListTile(
                      title: Text(c.name),
                      subtitle: Text(c.phone ?? 'no phone'.tr),
                      onTap: () {
                        controller.selectedCustomer.value = c;
                        Get.back();
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }
}

class _CartLineTile extends StatelessWidget {
  const _CartLineTile({required this.productId});
  final String productId;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PosController>();
    final line = controller.cart[productId];
    if (line == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Row(
                  children: [
                    if (line.product.units.isNotEmpty) ...[
                      _UnitDropdown(line: line),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: Text(
                        '${Formatters.money(line.unitPrice)} ${'each'.tr}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          _QtyStepper(productId: productId, qty: line.qty),
          const SizedBox(width: 8),
          SizedBox(
            width: 78,
            child: Text(
              Formatters.money(line.lineTotal),
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// Lets the cashier switch a line between the base unit and the product's
/// extra wholesale units (dozen, crate…), re-pricing the line.
class _UnitDropdown extends StatelessWidget {
  const _UnitDropdown({required this.line});
  final CartLine line;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PosController>();
    String labelFor(ProductUnit? u) {
      if (u == null) {
        return line.product.baseUnitCode ?? line.product.unit ?? 'unit';
      }
      return u.unitCode.isNotEmpty ? u.unitCode : u.name;
    }

    return DropdownButtonHideUnderline(
      child: DropdownButton<String>(
        isDense: true,
        value: line.unit?.id ?? '',
        style: Theme.of(context).textTheme.bodySmall,
        items: line.unitOptions
            .map(
              (u) => DropdownMenuItem(
                value: u?.id ?? '',
                child: Text(labelFor(u)),
              ),
            )
            .toList(),
        onChanged: (id) {
          final unit = (id == null || id.isEmpty)
              ? null
              : line.product.units.firstWhere((u) => u.id == id);
          controller.changeLineUnit(line.product.id, unit);
        },
      ),
    );
  }
}

class _QtyStepper extends StatelessWidget {
  const _QtyStepper({required this.productId, required this.qty});
  final String productId;
  final double qty;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PosController>();
    return Row(
      children: [
        _btn(Icons.remove, () => controller.setQty(productId, qty - 1)),
        SizedBox(
          width: 32,
          child: Text(
            Formatters.number(qty),
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        _btn(Icons.add, () => controller.setQty(productId, qty + 1)),
      ],
    );
  }

  Widget _btn(IconData icon, VoidCallback onTap) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(8),
    child: Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.secondary),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, size: 16),
    ),
  );
}

class _SummaryFooter extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PosController>();
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(top: BorderSide(color: theme.dividerColor)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Obx(
            () => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _row('Subtotal'.tr, Formatters.money(controller.subtotal)),
                _DiscountRow(),
                if (controller.taxTotal > 0)
                  _row('Tax'.tr, Formatters.money(controller.taxTotal)),
                const SizedBox(height: 4),
                _row(
                  'Total'.tr,
                  Formatters.money(controller.total),
                  bold: true,
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed:
                      controller.cart.isEmpty || controller.isCheckingOut.value
                      ? null
                      : controller.checkout,
                  child: controller.isCheckingOut.value
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          'Charge {amount}'.tr.replaceAll(
                            '{amount}',
                            Formatters.money(controller.total),
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(String label, String value, {bool bold = false}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
            fontSize: bold ? 16 : 14,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            fontSize: bold ? 16 : 14,
          ),
        ),
      ],
    ),
  );
}

/// Editable discount line. Kept in sync with the controller so "Clear sale"
/// (which resets the discount to 0) also clears the field.
class _DiscountRow extends StatefulWidget {
  @override
  State<_DiscountRow> createState() => _DiscountRowState();
}

class _DiscountRowState extends State<_DiscountRow> {
  final controller = Get.find<PosController>();
  final _ctl = TextEditingController();
  final _focus = FocusNode();
  late final Worker _worker;

  @override
  void initState() {
    super.initState();
    // Reflect external resets (e.g. clearCart) back into the field — but never
    // while the cashier is typing, so partial input like "5." isn't clobbered.
    _worker = ever(controller.discount, (v) {
      if (_focus.hasFocus) return;
      final text = v == 0 ? '' : Formatters.number(v);
      if (_ctl.text != text) _ctl.text = text;
    });
  }

  @override
  void dispose() {
    _worker.dispose();
    _focus.dispose();
    _ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Discount'.tr, style: const TextStyle(fontSize: 14)),
          SizedBox(
            width: 100,
            height: 34,
            child: TextField(
              controller: _ctl,
              focusNode: _focus,
              textAlign: TextAlign.right,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                isDense: true,
                hintText: '0',
                contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              ),
              onChanged: (v) =>
                  controller.discount.value = double.tryParse(v.trim()) ?? 0,
            ),
          ),
        ],
      ),
    );
  }
}
