import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../../data/models/finance_model.dart';
import '../../global_widgets/app_scaffold.dart';
import '../../global_widgets/list_widgets.dart';
import '../../global_widgets/snackbars.dart';
import '../../routes/app_pages.dart';
import '../../utils/formatters.dart';
import 'finance_controllers.dart';

const _accountTypes = <String, String>{
  'ASSET': 'Asset',
  'LIABILITY': 'Liability',
  'EQUITY': 'Equity',
  'INCOME': 'Income',
  'EXPENSE': 'Expense',
};

class AccountsView extends GetView<AccountsController> {
  const AccountsView({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentRoute: Routes.chartOfAccounts,
      title: 'Chart of Accounts'.tr,
      showBack: true,
      showBottomNav: false,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: Text('Add account'.tr),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SearchField(
              hint: 'Search account…'.tr,
              onChanged: controller.onSearchChanged,
            ),
          ),
          Expanded(
            child: PaginatedListView<Account>(
              controller: controller,
              emptyMessage: 'No accounts yet.'.tr,
              itemBuilder: (context, a) => Card(
                child: ListTile(
                  onTap: () => _openForm(context, account: a),
                  onLongPress: () => controller.confirmDelete(a),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                    child: Text(a.code.isEmpty ? '#' : a.code,
                        style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700)),
                  ),
                  title: Text(a.name),
                  subtitle: Text(a.typeDisplay),
                  trailing: Text(
                    Formatters.money(a.balance),
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openForm(BuildContext context, {Account? account}) => Get.bottomSheet(
        _AccountForm(account: account),
        isScrollControlled: true,
        backgroundColor: Theme.of(context).cardColor,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      );
}

class _AccountForm extends StatefulWidget {
  const _AccountForm({this.account});
  final Account? account;
  @override
  State<_AccountForm> createState() => _AccountFormState();
}

class _AccountFormState extends State<_AccountForm> {
  final controller = Get.find<AccountsController>();
  final _formKey = GlobalKey<FormState>();
  late final _code = TextEditingController(text: widget.account?.code ?? '');
  late final _name = TextEditingController(text: widget.account?.name ?? '');
  late final _desc =
      TextEditingController(text: widget.account?.description ?? '');
  late final _opening = TextEditingController(text: '0');
  late String _type = widget.account?.type ?? 'EXPENSE';
  late bool _isCash = widget.account?.isCash ?? false;
  late bool _active = widget.account?.isActive ?? true;
  bool _saving = false;

  bool get _isEdit => widget.account != null;

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    _desc.dispose();
    _opening.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final ok = await controller.save(
      existing: widget.account,
      body: {
        'code': _code.text.trim(),
        'name': _name.text.trim(),
        'type': _type,
        'is_cash': _isCash,
        'is_active': _active,
        'description': _desc.text.trim(),
        if (!_isEdit) 'opening_balance': double.tryParse(_opening.text.trim()) ?? 0,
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
              Text(_isEdit ? 'Edit account'.tr : 'Add account'.tr,
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _code,
                      decoration: InputDecoration(labelText: 'Code *'.tr),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Required'.tr
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _name,
                      decoration: InputDecoration(labelText: 'Name *'.tr),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Required'.tr
                          : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _type,
                decoration: InputDecoration(labelText: 'Type'.tr),
                items: _accountTypes.entries
                    .map((e) => DropdownMenuItem(
                        value: e.key, child: Text(e.value.tr)))
                    .toList(),
                onChanged: (v) => setState(() => _type = v ?? _type),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _desc,
                decoration: InputDecoration(labelText: 'Description'.tr),
              ),
              if (!_isEdit) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _opening,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: 'Opening balance'.tr),
                ),
              ],
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Cash / bank account'.tr),
                value: _isCash,
                onChanged: (v) => setState(() => _isCash = v),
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
      ),
    );
  }
}
