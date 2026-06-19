import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../../data/models/product_model.dart';
import '../../data/models/purchase_model.dart';
import '../../global_widgets/app_scaffold.dart';
import '../../global_widgets/list_widgets.dart';
import '../../global_widgets/snackbars.dart';
import '../../routes/app_pages.dart';
import '../../utils/formatters.dart';
import '../../utils/server_pdf.dart';
import 'purchases_controller.dart';

Color _statusColor(String status) {
  switch (status.toUpperCase()) {
    case 'APPROVED':
    case 'RECEIVED':
      return AppColors.success;
    case 'PENDING':
      return AppColors.warning;
    case 'REJECTED':
      return AppColors.danger;
    default:
      return AppColors.secondary;
  }
}

class PurchasesView extends GetView<PurchasesController> {
  const PurchasesView({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentRoute: Routes.purchases,
      title: 'Purchase Orders'.tr,
      showBack: true,
      showBottomNav: false,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreate(context),
        icon: const Icon(Icons.add),
        label: Text('New PO'.tr),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SearchField(
              hint: 'Search PO or supplier…'.tr,
              onChanged: controller.onSearchChanged,
            ),
          ),
          Expanded(
            child: PaginatedListView<Purchase>(
              controller: controller,
              emptyMessage: 'No purchase orders yet.'.tr,
              itemBuilder: (context, p) => Card(
                child: ListTile(
                  onTap: () => _showDetail(context, p),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(p.reference,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                      ),
                      Text(Formatters.money(p.total),
                          style:
                              const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(p.supplierName ?? '—',
                              maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                        _Chip(label: p.statusDisplay, color: _statusColor(p.status)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openCreate(BuildContext context) => Get.bottomSheet(
        const _CreatePoSheet(),
        isScrollControlled: true,
        backgroundColor: Theme.of(context).cardColor,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      );

  void _showDetail(BuildContext context, Purchase p) => Get.bottomSheet(
        _PoDetailSheet(purchase: p),
        isScrollControlled: true,
        backgroundColor: Theme.of(context).cardColor,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      );
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.color});
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(label,
            style: TextStyle(
                color: color, fontSize: 11, fontWeight: FontWeight.w700)),
      );
}

class _PoDetailSheet extends StatelessWidget {
  const _PoDetailSheet({required this.purchase});
  final Purchase purchase;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<PurchasesController>();
    final p = purchase;
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(p.reference,
                      style: Theme.of(context).textTheme.titleLarge),
                ),
                _Chip(label: p.statusDisplay, color: _statusColor(p.status)),
              ],
            ),
            const SizedBox(height: 4),
            Text('${p.supplierName ?? ''} · ${p.shopName ?? ''}',
                style: Theme.of(context).textTheme.bodySmall),
            if (p.currentLevelName != null)
              Text('${'Awaiting'.tr}: ${p.currentLevelName}',
                  style: Theme.of(context).textTheme.bodySmall),
            const Divider(height: 24),
            for (final it in p.items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Expanded(
                        child: Text(
                            '${it.name}  ×${Formatters.number(it.quantity)}')),
                    Text(Formatters.money(it.lineTotal)),
                  ],
                ),
              ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total'.tr,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(Formatters.money(p.total),
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => openServerPdf(
                '/purchases/${p.id}/pdf/',
                filename: 'po-${p.reference}.pdf',
              ),
              icon: const Icon(Icons.picture_as_pdf_outlined),
              label: Text('Purchase order PDF'.tr),
            ),
            if (p.approvals.isNotEmpty) ...[
              const Divider(height: 24),
              Text('Approvals'.tr,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              for (final a in p.approvals)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  leading: Icon(
                    a.action == 'APPROVE' ? Icons.check_circle : Icons.cancel,
                    color: a.action == 'APPROVE'
                        ? AppColors.success
                        : AppColors.danger,
                  ),
                  title: Text('${a.actionDisplay} · ${a.approverName ?? ''}'),
                  subtitle: (a.comment ?? '').isEmpty ? null : Text(a.comment!),
                ),
            ],
            if (p.canApprove) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Get.back();
                        controller.reject(p);
                      },
                      icon: const Icon(Icons.close, color: AppColors.danger),
                      label: Text('Reject'.tr,
                          style: const TextStyle(color: AppColors.danger)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Get.back();
                        controller.approve(p);
                      },
                      icon: const Icon(Icons.check),
                      label: Text('Approve'.tr),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Create a purchase order: supplier + shop + line items.
class _CreatePoSheet extends StatefulWidget {
  const _CreatePoSheet();
  @override
  State<_CreatePoSheet> createState() => _CreatePoSheetState();
}

class _PoLine {
  _PoLine(this.product, this.qty, this.cost);
  final Product product;
  double qty;
  double cost;
}

class _CreatePoSheetState extends State<_CreatePoSheet> {
  final controller = Get.find<PurchasesController>();
  final _note = TextEditingController();
  String? _supplierId;
  String? _shopId;
  final List<_PoLine> _lines = [];
  bool _saving = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  double get _total =>
      _lines.fold(0, (s, l) => s + l.qty * l.cost);

  Future<void> _addProduct() async {
    final ctl = TextEditingController();
    final picked = await Get.bottomSheet<Product>(
      Container(
        color: Theme.of(context).cardColor,
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom),
        child: _ProductSearch(controller: ctl, onSearch: controller.searchProducts),
      ),
      isScrollControlled: true,
    );
    if (picked != null) {
      setState(() => _lines.add(_PoLine(picked, 1, picked.cost)));
    }
  }

  Future<void> _submit() async {
    if (_supplierId == null || _shopId == null) {
      Snack.error('Select a supplier and shop.'.tr);
      return;
    }
    setState(() => _saving = true);
    final ok = await controller.create(
      shopId: _shopId!,
      supplierId: _supplierId!,
      note: _note.text.trim(),
      items: _lines
          .map((l) => {
                'product': l.product.id,
                'quantity': l.qty,
                'unit_cost': l.cost,
              })
          .toList(),
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      Snack.success('Purchase order created.'.tr);
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('New purchase order'.tr,
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Obx(() => DropdownButtonFormField<String>(
                  initialValue: _supplierId,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: 'Supplier *'.tr),
                  items: controller.suppliers
                      .map((s) =>
                          DropdownMenuItem(value: s.id, child: Text(s.name)))
                      .toList(),
                  onChanged: (v) => setState(() => _supplierId = v),
                )),
            const SizedBox(height: 12),
            Obx(() => DropdownButtonFormField<String>(
                  initialValue: _shopId,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: 'Receive into shop *'.tr),
                  items: controller.shops
                      .map((s) =>
                          DropdownMenuItem(value: s.id, child: Text(s.name)))
                      .toList(),
                  onChanged: (v) => setState(() => _shopId = v),
                )),
            const Divider(height: 28),
            for (final l in _lines) _lineRow(l),
            TextButton.icon(
              onPressed: _addProduct,
              icon: const Icon(Icons.add),
              label: Text('Add item'.tr),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _note,
              decoration: InputDecoration(labelText: 'Note'.tr),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total'.tr,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(Formatters.money(_total),
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _saving || _lines.isEmpty ? null : _submit,
              child: _saving
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.4, color: Colors.white))
                  : Text('Create order'.tr),
            ),
          ],
        ),
      ),
    );
  }

  Widget _lineRow(_PoLine l) => Padding(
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
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: 'Qty'.tr, isDense: true),
                onChanged: (v) => l.qty = double.tryParse(v) ?? 0,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: TextFormField(
                initialValue: Formatters.number(l.cost),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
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

/// A small product search used when adding a PO line; returns the picked one.
class _ProductSearch extends StatefulWidget {
  const _ProductSearch({required this.controller, required this.onSearch});
  final TextEditingController controller;
  final Future<List<Product>> Function(String) onSearch;
  @override
  State<_ProductSearch> createState() => _ProductSearchState();
}

class _ProductSearchState extends State<_ProductSearch> {
  List<Product> _results = [];
  bool _loading = false;

  Future<void> _run(String term) async {
    setState(() => _loading = true);
    final r = await widget.onSearch(term);
    if (!mounted) return;
    setState(() {
      _results = r;
      _loading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    _run('');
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
          if (_loading) const LinearProgressIndicator(),
          Expanded(
            child: ListView.builder(
              itemCount: _results.length,
              itemBuilder: (_, i) {
                final p = _results[i];
                return ListTile(
                  title: Text(p.name),
                  subtitle: Text(p.sku),
                  trailing: Text(Formatters.money(p.cost)),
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
