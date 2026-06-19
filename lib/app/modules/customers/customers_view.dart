import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../../data/models/customer_model.dart';
import '../../global_widgets/app_scaffold.dart';
import '../../global_widgets/list_widgets.dart';
import '../../global_widgets/snackbars.dart';
import '../../routes/app_pages.dart';
import '../../utils/formatters.dart';
import 'customers_controller.dart';

class CustomersView extends GetView<CustomersController> {
  const CustomersView({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentRoute: Routes.customers,
      title: 'Customers'.tr,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.person_add_alt),
        label: Text('Add new customer'.tr),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SearchField(
              hint: 'Search name or phone…'.tr,
              onChanged: controller.onSearchChanged,
            ),
          ),
          Expanded(
            child: PaginatedListView<Customer>(
              controller: controller,
              emptyMessage: 'No match.'.tr,
              itemBuilder: (context, c) => Card(
                child: ListTile(
                  onTap: () => _openForm(context, customer: c),
                  onLongPress: () => controller.confirmDelete(c),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.info.withValues(alpha: 0.15),
                    child: Text(
                      c.name.isEmpty ? '?' : c.name[0].toUpperCase(),
                      style: const TextStyle(
                          color: AppColors.info, fontWeight: FontWeight.w700),
                    ),
                  ),
                  title: Text(c.name,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(c.phone?.isNotEmpty == true
                      ? c.phone!
                      : 'no phone'.tr),
                  trailing: c.hasDebt
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(Formatters.money(c.balance),
                                style: const TextStyle(
                                    color: AppColors.danger,
                                    fontWeight: FontWeight.w700)),
                            Text('debt'.tr,
                                style: Theme.of(context).textTheme.bodySmall),
                          ],
                        )
                      : null,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openForm(BuildContext context, {Customer? customer}) {
    Get.bottomSheet(
      _CustomerForm(customer: customer),
      isScrollControlled: true,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    );
  }
}

class _CustomerForm extends StatefulWidget {
  const _CustomerForm({this.customer});
  final Customer? customer;

  @override
  State<_CustomerForm> createState() => _CustomerFormState();
}

class _CustomerFormState extends State<_CustomerForm> {
  final controller = Get.find<CustomersController>();
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  late final TextEditingController _address;
  bool _saving = false;

  bool get _isEdit => widget.customer != null;

  @override
  void initState() {
    super.initState();
    final c = widget.customer;
    _name = TextEditingController(text: c?.name ?? '');
    _phone = TextEditingController(text: c?.phone ?? '');
    _email = TextEditingController(text: c?.email ?? '');
    _address = TextEditingController(text: c?.address ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _email.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final ok = await controller.save(
      existing: widget.customer,
      body: {
        'name': _name.text.trim(),
        'phone': _phone.text.trim(),
        'email': _email.text.trim(),
        'address': _address.text.trim(),
      },
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      Snack.success('Save Changes'.tr);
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
            Text(
              _isEdit ? 'Edit Category'.tr.replaceAll('Category', 'Customer')
                  : 'Add new customer'.tr,
              style: Theme.of(context).textTheme.titleLarge,
            ),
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
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(labelText: 'Phone'.tr),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _address,
              decoration: InputDecoration(labelText: 'Address'.tr),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _saving ? null : _submit,
              child: _saving
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                          strokeWidth: 2.4, color: Colors.white),
                    )
                  : Text('Save'.tr),
            ),
          ],
        ),
      ),
    );
  }
}
