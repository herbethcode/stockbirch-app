import 'package:barcode_widget/barcode_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

import '../../data/models/product_model.dart';
import '../../data/services/printer_service.dart';
import '../../global_widgets/snackbars.dart';
import '../../routes/app_pages.dart';
import 'products_controller.dart';

/// Create / edit a product. Reuses the already-registered [ProductsController]
/// (for the category & tax lookups and the save call).
class ProductFormView extends StatefulWidget {
  const ProductFormView({super.key, this.product});
  final Product? product;

  @override
  State<ProductFormView> createState() => _ProductFormViewState();
}

class _ProductFormViewState extends State<ProductFormView> {
  final ProductsController controller = Get.find<ProductsController>();
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _name;
  late final TextEditingController _sku;
  late final TextEditingController _price;
  late final TextEditingController _cost;
  late final TextEditingController _stock;
  late final TextEditingController _reorder;

  String? _categoryId;
  String? _taxId;
  bool _saving = false;

  bool get _isEdit => widget.product != null;

  @override
  void initState() {
    super.initState();
    final p = widget.product;
    _name = TextEditingController(text: p?.name ?? '');
    _sku = TextEditingController(text: p?.sku ?? '');
    _price = TextEditingController(text: p == null ? '' : _fmt(p.price));
    _cost = TextEditingController(text: p == null ? '' : _fmt(p.cost));
    _stock = TextEditingController(text: p == null ? '' : _fmt(p.stockQuantity));
    _reorder = TextEditingController(text: p == null ? '' : _fmt(p.reorderLevel));
    _categoryId = p?.category;
    _taxId = p?.tax;
  }

  String _fmt(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';

  @override
  void dispose() {
    _name.dispose();
    _sku.dispose();
    _price.dispose();
    _cost.dispose();
    _stock.dispose();
    _reorder.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      Snack.error('Please correct the highlighted fields.'.tr);
      return;
    }
    setState(() => _saving = true);

    final body = <String, dynamic>{
      'sku': _sku.text.trim(),
      'name': _name.text.trim(),
      'price': double.tryParse(_price.text.trim()) ?? 0,
      'cost': double.tryParse(_cost.text.trim()) ?? 0,
      'stock_quantity': double.tryParse(_stock.text.trim()) ?? 0,
      'reorder_level': double.tryParse(_reorder.text.trim()) ?? 0,
      if (_categoryId != null) 'category': _categoryId,
      if (_taxId != null) 'tax': _taxId,
    };

    final ok = await controller.save(existing: widget.product, body: body);
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      Snack.success('Save Changes'.tr);
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Product'.tr : 'Create Product'.tr),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _field(_name, 'Name *'.tr,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Name is required.'.tr : null),
            const SizedBox(height: 14),
            _field(_sku, 'SKU / Barcode *'.tr,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'SKU *'.tr : null),
            const SizedBox(height: 14),
            _barcodeCard(),
            const SizedBox(height: 14),
            Obx(() => _dropdown(
                  label: 'Categories'.tr,
                  value: _categoryId,
                  items: {
                    for (final c in controller.categories) c.id: c.name,
                  },
                  onChanged: (v) => setState(() => _categoryId = v),
                )),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: _numField(_price, 'Price'.tr)),
                const SizedBox(width: 12),
                Expanded(child: _numField(_cost, 'Cost price (per base unit)'.tr)),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                    child: _numField(
                        _stock, 'Stock quantity (base units)'.tr)),
                const SizedBox(width: 12),
                Expanded(child: _numField(_reorder, 'Reorder level'.tr)),
              ],
            ),
            const SizedBox(height: 14),
            Obx(() => _dropdown(
                  label: 'Tax'.tr,
                  value: _taxId,
                  items: {
                    for (final t in controller.taxes)
                      t.id: '${t.name} (${t.rate}%)',
                  },
                  onChanged: (v) => setState(() => _taxId = v),
                )),
            const SizedBox(height: 28),
            ElevatedButton(
              onPressed: _saving ? null : _submit,
              child: _saving
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.4, color: Colors.white),
                    )
                  : Text(_isEdit ? 'Save Changes'.tr : 'Create Product'.tr),
            ),
          ],
        ),
      ),
    );
  }

  /// Live barcode preview generated from the SKU, with a thermal-print action.
  /// The SKU doubles as the product's scannable barcode.
  Widget _barcodeCard() {
    return ListenableBuilder(
      listenable: _sku,
      builder: (context, _) {
        final code = _sku.text.trim();
        final valid = code.length >= 2;
        return Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Product barcode'.tr,
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, fontSize: 15)),
                const SizedBox(height: 2),
                Text('Generated from the SKU — print it and stick it on the product.'
                    .tr,
                    style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 12),
                if (!valid)
                  Text('Enter a SKU to generate a barcode.'.tr,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall
                          ?.copyWith(fontStyle: FontStyle.italic))
                else
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      color: Colors.white,
                      child: BarcodeWidget(
                        barcode: Barcode.code128(),
                        data: code,
                        width: 240,
                        height: 90,
                        drawText: true,
                        color: Colors.black,
                        errorBuilder: (context, error) => Text(
                          'This SKU can\'t be encoded as a barcode.'.tr,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: valid ? () => _printBarcode(code) : null,
                  icon: const Icon(Icons.print_outlined),
                  label: Text('Print barcode label'.tr),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _printBarcode(String sku) async {
    if (!Get.isRegistered<PrinterService>()) {
      Snack.error('No printer configured.'.tr);
      return;
    }
    final printer = Get.find<PrinterService>();
    if (printer.selected.value == null) {
      Snack.info('Set up a thermal printer first.'.tr, title: 'No printer'.tr);
      Get.toNamed(Routes.printers);
      return;
    }
    final ok = await printer.printBarcodeLabel(
      sku: sku,
      name: _name.text.trim().isEmpty ? null : _name.text.trim(),
      price: double.tryParse(_price.text.trim()),
    );
    ok
        ? Snack.success('Barcode sent to printer.'.tr)
        : Snack.error('Could not print the barcode.'.tr);
  }

  Widget _field(TextEditingController c, String label,
          {String? Function(String?)? validator}) =>
      TextFormField(
        controller: c,
        validator: validator,
        decoration: InputDecoration(labelText: label),
      );

  Widget _numField(TextEditingController c, String label) => TextFormField(
        controller: c,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
        ],
        decoration: InputDecoration(labelText: label),
      );

  Widget _dropdown({
    required String label,
    required String? value,
    required Map<String, String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      initialValue: items.containsKey(value) ? value : null,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        DropdownMenuItem<String>(value: null, child: Text('— None —'.tr)),
        ...items.entries.map(
          (e) => DropdownMenuItem<String>(value: e.key, child: Text(e.value)),
        ),
      ],
      onChanged: onChanged,
    );
  }
}
