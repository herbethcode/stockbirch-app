import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../../data/models/shop_model.dart';
import '../../global_widgets/app_scaffold.dart';
import '../../global_widgets/list_widgets.dart';
import '../../global_widgets/snackbars.dart';
import 'shops_controller.dart';

/// Shops list. Used for both the Super-Admin "All Shops" and the tenant's own
/// "My Shops" — [route] and [title] differ, the data source is the same.
class ShopsView extends StatelessWidget {
  const ShopsView({super.key, required this.route, required this.title});

  final String route;
  final String title;

  ShopsController get controller => Get.find<ShopsController>();

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentRoute: route,
      title: title.tr,
      showBack: true,
      showBottomNav: false,
      floatingActionButton: Obx(
        () => controller.canAddShop
            ? FloatingActionButton.extended(
                onPressed: () => _openForm(context),
                icon: const Icon(Icons.add_business),
                label: Text('Add shop'.tr),
              )
            : const SizedBox.shrink(),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SearchField(
              hint: 'Search shop…'.tr,
              onChanged: controller.onSearchChanged,
            ),
          ),
          Expanded(
            child: PaginatedListView<Shop>(
              controller: controller,
              emptyMessage: 'No shops yet.'.tr,
              itemBuilder: (context, s) => Card(
                child: ListTile(
                  onTap: () => _openForm(context, shop: s),
                  onLongPress: () => controller.confirmDelete(s),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                    child: const Icon(Icons.storefront_outlined,
                        color: AppColors.primary),
                  ),
                  title: Text(s.name,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text([
                    if ((s.code ?? '').isNotEmpty) s.code!,
                    if ((s.phone ?? '').isNotEmpty) s.phone!,
                  ].join(' · ')),
                  trailing: Icon(
                    s.isActive ? Icons.check_circle : Icons.cancel,
                    color: s.isActive ? AppColors.success : AppColors.secondary,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openForm(BuildContext context, {Shop? shop}) {
    controller.ensureCompanies();
    Get.bottomSheet(
      _ShopForm(shop: shop),
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    );
  }
}

class _ShopForm extends StatefulWidget {
  const _ShopForm({this.shop});
  final Shop? shop;
  @override
  State<_ShopForm> createState() => _ShopFormState();
}

class _ShopFormState extends State<_ShopForm> {
  final controller = Get.find<ShopsController>();
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.shop?.name ?? '');
  late final _code = TextEditingController(text: widget.shop?.code ?? '');
  late final _phone = TextEditingController(text: widget.shop?.phone ?? '');
  late final _address = TextEditingController(text: widget.shop?.address ?? '');
  late bool _active = widget.shop?.isActive ?? true;
  late String? _companyId = widget.shop?.company;
  bool _saving = false;

  bool get _isEdit => widget.shop != null;

  @override
  void dispose() {
    for (final c in [_name, _code, _phone, _address]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final ok = await controller.save(
      existing: widget.shop,
      body: {
        'name': _name.text.trim(),
        'code': _code.text.trim(),
        'phone': _phone.text.trim(),
        'address': _address.text.trim(),
        'is_active': _active,
        if (controller.isSuperAdmin && _companyId != null)
          'company': _companyId,
      },
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      Snack.success('Saved.'.tr);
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
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(_isEdit ? 'Edit shop'.tr : 'Add shop'.tr,
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              if (controller.isSuperAdmin) ...[
                Obx(
                  () => DropdownButtonFormField<String>(
                    initialValue: _companyId,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: 'Company *'.tr),
                    items: controller.companies
                        .map((c) => DropdownMenuItem(
                            value: c.id, child: Text(c.name)))
                        .toList(),
                    onChanged: (v) => setState(() => _companyId = v),
                    validator: (v) => (v == null || v.isEmpty)
                        ? 'Company is required.'.tr
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
              ],
              TextFormField(
                controller: _name,
                decoration: InputDecoration(labelText: 'Name *'.tr),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Name is required.'.tr
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _code,
                decoration: InputDecoration(labelText: 'Branch code *'.tr),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Code is required.'.tr
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(labelText: 'Phone'.tr)),
              const SizedBox(height: 12),
              TextFormField(
                  controller: _address,
                  decoration: InputDecoration(labelText: 'Address'.tr)),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Active'.tr),
                value: _active,
                onChanged: (v) => setState(() => _active = v),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _saving ? null : _submit,
                child: _saving
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                            strokeWidth: 2.4, color: Colors.white))
                    : Text('Save'.tr),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
