import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/models/company_model.dart';
import '../../global_widgets/app_scaffold.dart';
import '../../global_widgets/list_widgets.dart';
import '../../routes/app_pages.dart';
import 'company_settings_controller.dart';

/// Shared chrome for the company-settings forms. [builder] receives the loaded
/// company and returns the editable fields; [onSave] returns the patch body.
class _CompanySettingsScaffold extends StatelessWidget {
  const _CompanySettingsScaffold({
    required this.route,
    required this.title,
    required this.builder,
  });

  final String route;
  final String title;
  final Widget Function(BuildContext, Company) builder;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<CompanySettingsController>();
    return AppScaffold(
      currentRoute: route,
      title: title.tr,
      showBack: true,
      showBottomNav: false,
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.error.value != null) {
          return StatusPlaceholder(
            icon: Icons.cloud_off,
            message: controller.error.value!,
            retryLabel: 'Retry'.tr,
            onRetry: controller.load,
          );
        }
        final c = controller.company.value;
        if (c == null) return const SizedBox.shrink();
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [builder(context, c)],
        );
      }),
    );
  }
}

Widget _saveButton(CompanySettingsController controller, VoidCallback onTap) =>
    Obx(() => ElevatedButton(
          onPressed: controller.isSaving.value ? null : onTap,
          child: controller.isSaving.value
              ? const SizedBox(
                  height: 22,
                  width: 22,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.4, color: Colors.white))
              : Text('Save'.tr),
        ));

// --- Store settings --------------------------------------------------------
class StoreSettingsView extends StatelessWidget {
  const StoreSettingsView({super.key});
  @override
  Widget build(BuildContext context) => _CompanySettingsScaffold(
        route: Routes.storeSettings,
        title: 'Store Settings',
        builder: (context, c) => _StoreForm(company: c),
      );
}

class _StoreForm extends StatefulWidget {
  const _StoreForm({required this.company});
  final Company company;
  @override
  State<_StoreForm> createState() => _StoreFormState();
}

class _StoreFormState extends State<_StoreForm> {
  final controller = Get.find<CompanySettingsController>();
  late final _name = TextEditingController(text: widget.company.name);
  late final _legal = TextEditingController(text: widget.company.legalName ?? '');
  late final _email = TextEditingController(text: widget.company.email ?? '');
  late final _phone = TextEditingController(text: widget.company.phone ?? '');
  late final _address = TextEditingController(text: widget.company.address ?? '');
  late final _tin = TextEditingController(text: widget.company.tin ?? '');

  @override
  void dispose() {
    for (final c in [_name, _legal, _email, _phone, _address, _tin]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _field(_name, 'Business name'),
        _field(_legal, 'Legal name'),
        _field(_email, 'Email'),
        _field(_phone, 'Phone'),
        _field(_address, 'Address'),
        _field(_tin, 'Tax ID / TIN'),
        const SizedBox(height: 16),
        _saveButton(
          controller,
          () => controller.save({
            'name': _name.text.trim(),
            'legal_name': _legal.text.trim(),
            'email': _email.text.trim(),
            'phone': _phone.text.trim(),
            'address': _address.text.trim(),
            'tin': _tin.text.trim(),
          }),
        ),
      ],
    );
  }

  Widget _field(TextEditingController c, String label) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
            controller: c, decoration: InputDecoration(labelText: label.tr)),
      );
}

// --- Tax & currency --------------------------------------------------------
class TaxSettingsView extends StatelessWidget {
  const TaxSettingsView({super.key});
  @override
  Widget build(BuildContext context) => _CompanySettingsScaffold(
        route: Routes.taxSettings,
        title: 'Tax & Currency',
        builder: (context, c) => _TaxForm(company: c),
      );
}

class _TaxForm extends StatefulWidget {
  const _TaxForm({required this.company});
  final Company company;
  @override
  State<_TaxForm> createState() => _TaxFormState();
}

class _TaxFormState extends State<_TaxForm> {
  final controller = Get.find<CompanySettingsController>();
  late final _currency = TextEditingController(text: widget.company.currency);
  late final _rate =
      TextEditingController(text: '${widget.company.taxRate}');
  late bool _taxEnabled = widget.company.taxEnabled;

  @override
  void dispose() {
    _currency.dispose();
    _rate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _currency,
          decoration: InputDecoration(labelText: 'Currency code'.tr),
        ),
        const SizedBox(height: 12),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('Apply tax on sales'.tr),
          value: _taxEnabled,
          onChanged: (v) => setState(() => _taxEnabled = v),
        ),
        TextField(
          controller: _rate,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: 'Default tax rate (%)'.tr),
        ),
        const SizedBox(height: 16),
        _saveButton(
          controller,
          () => controller.save({
            'currency': _currency.text.trim(),
            'tax_enabled': _taxEnabled,
            'tax_rate': double.tryParse(_rate.text.trim()) ?? 0,
          }),
        ),
      ],
    );
  }
}

// --- Receipt ---------------------------------------------------------------
class ReceiptSettingsView extends StatelessWidget {
  const ReceiptSettingsView({super.key});
  @override
  Widget build(BuildContext context) => _CompanySettingsScaffold(
        route: Routes.receiptSettings,
        title: 'Receipt Settings',
        builder: (context, c) => _ReceiptForm(company: c),
      );
}

class _ReceiptForm extends StatefulWidget {
  const _ReceiptForm({required this.company});
  final Company company;
  @override
  State<_ReceiptForm> createState() => _ReceiptFormState();
}

class _ReceiptFormState extends State<_ReceiptForm> {
  final controller = Get.find<CompanySettingsController>();
  late final _header =
      TextEditingController(text: widget.company.receiptHeader ?? '');
  late final _footer =
      TextEditingController(text: widget.company.receiptFooter ?? '');

  @override
  void dispose() {
    _header.dispose();
    _footer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _header,
          maxLines: 2,
          decoration: InputDecoration(labelText: 'Receipt header'.tr),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _footer,
          maxLines: 2,
          decoration: InputDecoration(labelText: 'Receipt footer'.tr),
        ),
        const SizedBox(height: 16),
        _saveButton(
          controller,
          () => controller.save({
            'receipt_header': _header.text.trim(),
            'receipt_footer': _footer.text.trim(),
          }),
        ),
      ],
    );
  }
}

// --- Notifications ---------------------------------------------------------
class NotificationSettingsView extends StatelessWidget {
  const NotificationSettingsView({super.key});
  @override
  Widget build(BuildContext context) => _CompanySettingsScaffold(
        route: Routes.notificationSettings,
        title: 'Notifications',
        builder: (context, c) => _NotificationForm(company: c),
      );
}

class _NotificationForm extends StatefulWidget {
  const _NotificationForm({required this.company});
  final Company company;
  @override
  State<_NotificationForm> createState() => _NotificationFormState();
}

class _NotificationFormState extends State<_NotificationForm> {
  final controller = Get.find<CompanySettingsController>();
  late bool _notifyLowStock = widget.company.notifyLowStock;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text('Low-stock alerts'.tr),
          subtitle:
              Text('Notify when a product drops to its reorder level.'.tr),
          value: _notifyLowStock,
          onChanged: (v) => setState(() => _notifyLowStock = v),
        ),
        const SizedBox(height: 16),
        _saveButton(
          controller,
          () => controller.save({'notify_low_stock': _notifyLowStock}),
        ),
      ],
    );
  }
}
