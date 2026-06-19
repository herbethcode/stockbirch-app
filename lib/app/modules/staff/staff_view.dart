import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../../data/models/user_model.dart';
import '../../global_widgets/app_scaffold.dart';
import '../../global_widgets/list_widgets.dart';
import '../../global_widgets/snackbars.dart';
import '../../routes/app_pages.dart';
import 'staff_controller.dart';

const _roles = <String, String>{
  'OWNER': 'Company Owner',
  'ADMIN': 'Company Admin',
  'MANAGER': 'Shop Manager',
  'CASHIER': 'Cashier',
};

class StaffView extends GetView<StaffController> {
  const StaffView({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentRoute: Routes.staff,
      title: 'Staff'.tr,
      showBack: true,
      showBottomNav: false,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.person_add_alt),
        label: Text('Add staff'.tr),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SearchField(
              hint: 'Search name or email…'.tr,
              onChanged: controller.onSearchChanged,
            ),
          ),
          Expanded(
            child: PaginatedListView<UserModel>(
              controller: controller,
              emptyMessage: 'No staff yet.'.tr,
              itemBuilder: (context, u) => Card(
                child: ListTile(
                  onTap: () => _openForm(context, user: u),
                  onLongPress: () => controller.confirmDelete(u),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.info.withValues(alpha: 0.15),
                    child: Text(
                      (u.fullName.isNotEmpty ? u.fullName : u.email)[0]
                          .toUpperCase(),
                      style: const TextStyle(
                          color: AppColors.info, fontWeight: FontWeight.w700),
                    ),
                  ),
                  title: Text(u.fullName.isNotEmpty ? u.fullName : u.email),
                  subtitle: Text(u.email),
                  trailing: Text(
                    u.roleDisplay.isNotEmpty
                        ? u.roleDisplay
                        : (_roles[u.role] ?? u.role),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openForm(BuildContext context, {UserModel? user}) => Get.bottomSheet(
        _StaffForm(user: user),
        isScrollControlled: true,
        backgroundColor: Theme.of(context).cardColor,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      );
}

class _StaffForm extends StatefulWidget {
  const _StaffForm({this.user});
  final UserModel? user;
  @override
  State<_StaffForm> createState() => _StaffFormState();
}

class _StaffFormState extends State<_StaffForm> {
  final controller = Get.find<StaffController>();
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.user?.fullName ?? '');
  late final _email = TextEditingController(text: widget.user?.email ?? '');
  late final _phone = TextEditingController(text: widget.user?.phone ?? '');
  final _password = TextEditingController();
  late String _role = widget.user?.role ?? 'CASHIER';
  late String? _shopId = widget.user?.shop;
  late bool _active = widget.user?.isActive ?? true;
  // Permissions: null override -> use role defaults.
  late bool _useDefaults = widget.user?.menuPermissions == null;
  late List<String> _perms =
      List<String>.of(widget.user?.menuPermissions ?? const []);
  bool _saving = false;

  bool get _isEdit => widget.user != null;

  @override
  void initState() {
    super.initState();
    controller.loadPermissionCatalog();
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final ok = await controller.save(
      existing: widget.user,
      body: {
        'email': _email.text.trim(),
        'full_name': _name.text.trim(),
        'phone': _phone.text.trim(),
        'role': _role,
        'shop': ?_shopId,
        'is_active': _active,
        'menu_permissions': _useDefaults ? null : _perms,
        if (_password.text.isNotEmpty) 'password': _password.text,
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
              Text(_isEdit ? 'Edit staff'.tr : 'Add staff'.tr,
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              TextFormField(
                controller: _name,
                decoration: InputDecoration(labelText: 'Full name'.tr),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email *'),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Email is required.'.tr
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(labelText: 'Phone'.tr),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _role,
                decoration: InputDecoration(labelText: 'Role'.tr),
                items: _roles.entries
                    .map((e) => DropdownMenuItem(
                        value: e.key, child: Text(e.value.tr)))
                    .toList(),
                onChanged: (v) => setState(() => _role = v ?? _role),
              ),
              const SizedBox(height: 12),
              Obx(() => DropdownButtonFormField<String>(
                    initialValue: _shopId,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: 'Shop'.tr),
                    items: [
                      DropdownMenuItem(value: null, child: Text('— none —'.tr)),
                      ...controller.shops.map((s) =>
                          DropdownMenuItem(value: s.id, child: Text(s.name))),
                    ],
                    onChanged: (v) => setState(() => _shopId = v),
                  )),
              const SizedBox(height: 12),
              TextFormField(
                controller: _password,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: _isEdit
                      ? 'New password (leave blank to keep)'.tr
                      : 'Password *'.tr,
                ),
                validator: (v) => (!_isEdit && (v == null || v.length < 8))
                    ? 'Min 8 characters.'.tr
                    : null,
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Active'.tr),
                value: _active,
                onChanged: (v) => setState(() => _active = v),
              ),
              const Divider(height: 24),
              Text('Menu permissions'.tr,
                  style: Theme.of(context).textTheme.titleSmall),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Use role defaults'.tr),
                subtitle: Text(_useDefaults
                    ? 'Default menus for this role.'.tr
                    : 'Custom menu access.'.tr),
                value: _useDefaults,
                onChanged: (v) => setState(() {
                  _useDefaults = v;
                  if (!v && _perms.isEmpty) {
                    _perms = List<String>.of(
                        controller.roleDefaults[_role] ?? const []);
                  }
                }),
              ),
              Obx(() {
                final shown = _useDefaults
                    ? (controller.roleDefaults[_role] ?? const <String>[])
                    : _perms;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final g in controller.permGroups) ...[
                      Padding(
                        padding: const EdgeInsets.only(top: 8, bottom: 2),
                        child: Text(
                          (g['group'] as String).tr,
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(
                                  color: AppColors.secondary,
                                  fontWeight: FontWeight.w700),
                        ),
                      ),
                      for (final item
                          in (g['items'] as List).cast<Map<String, dynamic>>())
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Text((item['label'] as String).tr),
                          value: shown.contains(item['key']),
                          onChanged: _useDefaults
                              ? null
                              : (v) => setState(() {
                                    final key = item['key'] as String;
                                    if (v == true) {
                                      if (!_perms.contains(key)) _perms.add(key);
                                    } else {
                                      _perms.remove(key);
                                    }
                                  }),
                        ),
                    ],
                  ],
                );
              }),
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
