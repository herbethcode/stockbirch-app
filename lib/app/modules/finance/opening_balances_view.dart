import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/product_model.dart';
import '../../data/models/shop_model.dart';
import '../../global_widgets/app_scaffold.dart';
import '../../global_widgets/snackbars.dart';
import '../../routes/app_pages.dart';
import '../../utils/formatters.dart';
import 'finance_controllers.dart';

/// Set opening stock quantities (and unit costs) for a shop's products.
class OpeningBalancesView extends StatefulWidget {
  const OpeningBalancesView({super.key});

  @override
  State<OpeningBalancesView> createState() => _OpeningBalancesViewState();
}

class _OpeningLine {
  _OpeningLine(this.product, this.qty, this.cost);
  final Product product;
  double qty;
  double cost;
}

class _OpeningBalancesViewState extends State<OpeningBalancesView> {
  final controller = Get.find<OpeningBalancesController>();
  String? _shopId;
  final List<_OpeningLine> _lines = [];

  double get _totalValue => _lines.fold(0, (s, l) => s + l.qty * l.cost);

  Future<void> _addProduct() async {
    final picked = await Get.bottomSheet<Product>(
      _ProductPicker(onSearch: controller.searchProducts),
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
    );
    if (picked != null) {
      setState(() => _lines.add(_OpeningLine(picked, 0, picked.cost)));
    }
  }

  Future<void> _submit() async {
    if (_shopId == null) {
      Snack.error('Select a shop.'.tr);
      return;
    }
    final ok = await controller.submit(
      shopId: _shopId!,
      items: _lines
          .where((l) => l.qty > 0)
          .map((l) => {
                'product': l.product.id,
                'quantity': l.qty,
                'unit_cost': l.cost,
              })
          .toList(),
    );
    if (ok && mounted) Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentRoute: Routes.openingBalances,
      title: 'Opening Balances'.tr,
      showBack: true,
      showBottomNav: false,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Obx(() => DropdownButtonFormField<String>(
                initialValue: _shopId,
                isExpanded: true,
                decoration: InputDecoration(labelText: 'Shop *'.tr),
                items: controller.shops
                    .map<DropdownMenuItem<String>>((s) => DropdownMenuItem(
                        value: (s as Shop).id, child: Text(s.name)))
                    .toList(),
                onChanged: (v) => setState(() => _shopId = v),
              )),
          const SizedBox(height: 8),
          for (final l in _lines) _lineRow(l),
          TextButton.icon(
            onPressed: _addProduct,
            icon: const Icon(Icons.add),
            label: Text('Add product'.tr),
          ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Total value'.tr,
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(Formatters.money(_totalValue),
                  style: const TextStyle(fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 16),
          Obx(() => ElevatedButton(
                onPressed: controller.isSaving.value || _lines.isEmpty
                    ? null
                    : _submit,
                child: controller.isSaving.value
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.4, color: Colors.white))
                    : Text('Save opening balances'.tr),
              )),
        ],
      ),
    );
  }

  Widget _lineRow(_OpeningLine l) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: Text(l.product.name,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            Expanded(
              flex: 2,
              child: TextFormField(
                initialValue: Formatters.number(l.qty),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: 'Qty'.tr, isDense: true),
                onChanged: (v) => setState(() => l.qty = double.tryParse(v) ?? 0),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: TextFormField(
                initialValue: Formatters.number(l.cost),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: 'Cost'.tr, isDense: true),
                onChanged: (v) => l.cost = double.tryParse(v) ?? 0,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, size: 18),
              onPressed: () => setState(() => _lines.remove(l)),
            ),
          ],
        ),
      );
}

class _ProductPicker extends StatefulWidget {
  const _ProductPicker({required this.onSearch});
  final Future<List<dynamic>> Function(String) onSearch;
  @override
  State<_ProductPicker> createState() => _ProductPickerState();
}

class _ProductPickerState extends State<_ProductPicker> {
  List<dynamic> _results = [];

  @override
  void initState() {
    super.initState();
    _run('');
  }

  Future<void> _run(String t) async {
    final r = await widget.onSearch(t);
    if (mounted) setState(() => _results = r);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.7,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              autofocus: true,
              onChanged: _run,
              decoration: InputDecoration(
                hintText: 'Search product…'.tr,
                prefixIcon: const Icon(Icons.search),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _results.length,
              itemBuilder: (_, i) {
                final p = _results[i] as Product;
                return ListTile(
                  title: Text(p.name),
                  subtitle: Text(p.sku),
                  onTap: () => Get.back(result: p),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
