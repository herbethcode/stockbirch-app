import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../../data/models/company_model.dart';
import '../../global_widgets/app_scaffold.dart';
import '../../global_widgets/list_widgets.dart';
import '../../global_widgets/snackbars.dart';
import '../../routes/app_pages.dart';
import 'companies_controller.dart';

/// Super-Admin: all tenant companies.
class CompaniesView extends GetView<CompaniesController> {
  const CompaniesView({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentRoute: Routes.companies,
      title: 'All Companies'.tr,
      showBack: true,
      showBottomNav: false,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openProvision(context),
        icon: const Icon(Icons.add_business),
        label: Text('New company'.tr),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SearchField(
              hint: 'Search company…'.tr,
              onChanged: controller.onSearchChanged,
            ),
          ),
          Expanded(
            child: PaginatedListView<Company>(
              controller: controller,
              emptyMessage: 'No companies yet.'.tr,
              itemBuilder: (context, c) => Card(
                child: ListTile(
                  onTap: () => _openEdit(context, c),
                  onLongPress: () => controller.confirmDelete(c),
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                    child: Text(
                      c.name.isEmpty ? '?' : c.name[0].toUpperCase(),
                      style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700),
                    ),
                  ),
                  title: Text(c.name,
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(
                    '${c.shopCount} ${'shops'.tr} · ${c.userCount} ${'users'.tr}',
                  ),
                  trailing: _StatusChip(active: c.isActive),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openEdit(BuildContext context, Company c) => Get.bottomSheet(
        _CompanyForm(company: c),
        isScrollControlled: true,
        backgroundColor: Theme.of(context).cardColor,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      );

  void _openProvision(BuildContext context) => Get.bottomSheet(
        const _ProvisionForm(),
        isScrollControlled: true,
        backgroundColor: Theme.of(context).cardColor,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      );
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.active});
  final bool active;
  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.success : AppColors.secondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(active ? 'Active'.tr : 'Inactive'.tr,
          style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

/// Edit an existing company's core details.
class _CompanyForm extends StatefulWidget {
  const _CompanyForm({required this.company});
  final Company company;
  @override
  State<_CompanyForm> createState() => _CompanyFormState();
}

class _CompanyFormState extends State<_CompanyForm> {
  final controller = Get.find<CompaniesController>();
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.company.name);
  late final _legal = TextEditingController(text: widget.company.legalName ?? '');
  late final _email = TextEditingController(text: widget.company.email ?? '');
  late final _phone = TextEditingController(text: widget.company.phone ?? '');
  late final _currency = TextEditingController(text: widget.company.currency);
  late bool _active = widget.company.isActive;
  late String _subscriptionStatus = widget.company.subscriptionStatus;
  late DateTime? _trialEndsAt = widget.company.trialEndsAt == null
      ? null
      : DateTime.tryParse(widget.company.trialEndsAt!)?.toLocal();
  late bool _mobilePaymentEnabled = widget.company.mobilePaymentEnabled;
  late final _pgClient =
      TextEditingController(text: widget.company.paygalaClient ?? '');
  late final _pgPublic =
      TextEditingController(text: widget.company.paygalaPublicKey ?? '');
  final _pgSecret = TextEditingController(); // blank = keep existing
  bool _saving = false;

  static const _statusOptions = {
    'TRIAL': 'Trial',
    'ACTIVE': 'Active (paid)',
    'EXPIRED': 'Expired',
  };

  Future<void> _pickTrialEnd() async {
    final now = DateTime.now();
    final base = _trialEndsAt ?? now;
    final date = await showDatePicker(
      context: context,
      initialDate: base,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
    );
    if (date == null) return;
    if (!mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(base),
    );
    setState(() => _trialEndsAt = DateTime(
          date.year,
          date.month,
          date.day,
          time?.hour ?? 0,
          time?.minute ?? 0,
        ));
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _legal,
      _email,
      _phone,
      _currency,
      _pgClient,
      _pgPublic,
      _pgSecret,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final ok = await controller.save(
      existing: widget.company,
      body: {
        'name': _name.text.trim(),
        'legal_name': _legal.text.trim(),
        'email': _email.text.trim(),
        'phone': _phone.text.trim(),
        'currency': _currency.text.trim(),
        'is_active': _active,
        'subscription_status': _subscriptionStatus,
        'trial_ends_at': _trialEndsAt?.toUtc().toIso8601String(),
        'mobile_payment_enabled': _mobilePaymentEnabled,
        'paygala_client': _pgClient.text.trim(),
        'paygala_public_key': _pgPublic.text.trim(),
        if (_pgSecret.text.isNotEmpty) 'paygala_secret_key': _pgSecret.text.trim(),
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
    return _SheetForm(
      formKey: _formKey,
      title: 'Edit company'.tr,
      saving: _saving,
      onSubmit: _submit,
      children: [
        TextFormField(
          controller: _name,
          decoration: InputDecoration(labelText: 'Name *'.tr),
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Name is required.'.tr : null,
        ),
        TextFormField(
            controller: _legal,
            decoration: InputDecoration(labelText: 'Legal name'.tr)),
        TextFormField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email')),
        TextFormField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(labelText: 'Phone'.tr)),
        TextFormField(
            controller: _currency,
            decoration: InputDecoration(labelText: 'Currency'.tr)),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('Active'.tr),
          value: _active,
          onChanged: (v) => setState(() => _active = v),
        ),
        const Divider(height: 28),
        Text('Subscription'.tr,
            style: Theme.of(context).textTheme.titleSmall),
        DropdownButtonFormField<String>(
          initialValue: _subscriptionStatus,
          decoration: InputDecoration(labelText: 'Status'.tr),
          items: [
            for (final e in _statusOptions.entries)
              DropdownMenuItem(value: e.key, child: Text(e.value.tr)),
          ],
          onChanged: (v) =>
              setState(() => _subscriptionStatus = v ?? _subscriptionStatus),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('Subscription / trial ends'.tr),
          subtitle: Text(_trialEndsAt == null
              ? 'No expiry'.tr
              : _trialEndsAt!.toLocal().toString().split('.').first),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_trialEndsAt != null)
                IconButton(
                  icon: const Icon(Icons.clear),
                  tooltip: 'Clear'.tr,
                  onPressed: () => setState(() => _trialEndsAt = null),
                ),
              IconButton(
                icon: const Icon(Icons.event),
                tooltip: 'Pick date'.tr,
                onPressed: _pickTrialEnd,
              ),
            ],
          ),
        ),
        const Divider(height: 28),
        Text('Mobile payment (PayGala)'.tr,
            style: Theme.of(context).textTheme.titleSmall),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text("Use this company's own PayGala account".tr),
          subtitle: Text(_mobilePaymentEnabled
              ? 'Charges use the keys below.'.tr
              : 'Uses the platform-wide account.'.tr),
          value: _mobilePaymentEnabled,
          onChanged: (v) => setState(() => _mobilePaymentEnabled = v),
        ),
        if (_mobilePaymentEnabled) ...[
          TextFormField(
            controller: _pgClient,
            decoration: InputDecoration(
                labelText: 'PayGala client'.tr, hintText: 'meetgala'),
          ),
          TextFormField(
            controller: _pgPublic,
            decoration: InputDecoration(labelText: 'Public key'.tr),
          ),
          TextFormField(
            controller: _pgSecret,
            obscureText: true,
            decoration: InputDecoration(
              labelText: 'Secret key'.tr,
              hintText: widget.company.paygalaSecretSet
                  ? '•••••• (leave blank to keep)'.tr
                  : null,
            ),
          ),
        ],
      ],
    );
  }
}

/// Provision a new company + its first Owner account.
class _ProvisionForm extends StatefulWidget {
  const _ProvisionForm();
  @override
  State<_ProvisionForm> createState() => _ProvisionFormState();
}

class _ProvisionFormState extends State<_ProvisionForm> {
  final controller = Get.find<CompaniesController>();
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _currency = TextEditingController(text: 'TZS');
  final _ownerName = TextEditingController();
  final _ownerEmail = TextEditingController();
  final _ownerPass = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    for (final c in [_name, _currency, _ownerName, _ownerEmail, _ownerPass]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final ok = await controller.provision({
      'name': _name.text.trim(),
      'currency': _currency.text.trim(),
      'owner_full_name': _ownerName.text.trim(),
      'owner_email': _ownerEmail.text.trim(),
      'owner_password': _ownerPass.text,
    });
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      Snack.success('Company created.'.tr);
      Get.back();
    }
  }

  @override
  Widget build(BuildContext context) {
    return _SheetForm(
      formKey: _formKey,
      title: 'New company'.tr,
      saving: _saving,
      onSubmit: _submit,
      children: [
        TextFormField(
          controller: _name,
          decoration: InputDecoration(labelText: 'Company name *'.tr),
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Name is required.'.tr : null,
        ),
        TextFormField(
            controller: _currency,
            decoration: InputDecoration(labelText: 'Currency'.tr)),
        const Divider(height: 28),
        Text('First owner account'.tr,
            style: Theme.of(context).textTheme.titleSmall),
        TextFormField(
            controller: _ownerName,
            decoration: InputDecoration(labelText: 'Owner name'.tr)),
        TextFormField(
          controller: _ownerEmail,
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Owner email *'),
          validator: (v) =>
              (v == null || v.trim().isEmpty) ? 'Email is required.'.tr : null,
        ),
        TextFormField(
          controller: _ownerPass,
          obscureText: true,
          decoration: InputDecoration(labelText: 'Owner password *'.tr),
          validator: (v) =>
              (v == null || v.length < 8) ? 'Min 8 characters.'.tr : null,
        ),
      ],
    );
  }
}

/// Shared bottom-sheet form chrome (title, scrollable body, save button).
class _SheetForm extends StatelessWidget {
  const _SheetForm({
    required this.formKey,
    required this.title,
    required this.saving,
    required this.onSubmit,
    required this.children,
  });
  final GlobalKey<FormState> formKey;
  final String title;
  final bool saving;
  final VoidCallback onSubmit;
  final List<Widget> children;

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
        key: formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleLarge),
              for (final w in children) ...[const SizedBox(height: 12), w],
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: saving ? null : onSubmit,
                child: saving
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
