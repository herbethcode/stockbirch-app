import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../../data/models/catalog_model.dart';
import '../../global_widgets/app_scaffold.dart';
import '../../global_widgets/list_widgets.dart';
import '../../global_widgets/snackbars.dart';
import '../../routes/app_pages.dart';
import 'categories_controller.dart';

class CategoriesView extends GetView<CategoriesController> {
  const CategoriesView({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentRoute: Routes.categories,
      title: 'Categories'.tr,
      showBack: true,
      showBottomNav: false,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: Text('Add category'.tr),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SearchField(
              hint: 'Search category…'.tr,
              onChanged: controller.onSearchChanged,
            ),
          ),
          Expanded(
            child: PaginatedListView<Category>(
              controller: controller,
              emptyMessage: 'No categories yet.'.tr,
              itemBuilder: (context, c) => Card(
                child: ListTile(
                  onTap: () => _openForm(context, category: c),
                  onLongPress: () => controller.confirmDelete(c),
                  leading: const Icon(Icons.label_outline,
                      color: AppColors.primary),
                  title: Text(c.name),
                  subtitle: (c.description ?? '').isEmpty
                      ? null
                      : Text(c.description!,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                  trailing: c.isDefault
                      ? Chip(
                          label: Text('Default'.tr,
                              style: const TextStyle(fontSize: 11)),
                          visualDensity: VisualDensity.compact,
                        )
                      : const Icon(Icons.chevron_right, size: 20),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openForm(BuildContext context, {Category? category}) => Get.bottomSheet(
        _CategoryForm(category: category),
        isScrollControlled: true,
        backgroundColor: Theme.of(context).cardColor,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      );
}

class _CategoryForm extends StatefulWidget {
  const _CategoryForm({this.category});
  final Category? category;
  @override
  State<_CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends State<_CategoryForm> {
  final controller = Get.find<CategoriesController>();
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.category?.name ?? '');
  late final _desc =
      TextEditingController(text: widget.category?.description ?? '');
  late bool _active = widget.category?.isActive ?? true;
  bool _saving = false;

  bool get _isEdit => widget.category != null;

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final ok = await controller.save(
      existing: widget.category,
      body: {
        'name': _name.text.trim(),
        'description': _desc.text.trim(),
        'is_active': _active,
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(_isEdit ? 'Edit category'.tr : 'Add category'.tr,
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            TextFormField(
              controller: _name,
              decoration: InputDecoration(labelText: 'Name *'.tr),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Name is required.'.tr
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _desc,
              decoration: InputDecoration(labelText: 'Description'.tr),
              maxLines: 2,
            ),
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
    );
  }
}
