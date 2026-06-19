import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../config/app_colors.dart';
import '../../data/models/finance_model.dart';
import '../../global_widgets/app_scaffold.dart';
import '../../global_widgets/list_widgets.dart';
import '../../global_widgets/snackbars.dart';
import '../../routes/app_pages.dart';
import '../../utils/formatters.dart';
import 'finance_controllers.dart';

class ExpensesView extends GetView<ExpensesController> {
  const ExpensesView({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentRoute: Routes.expenses,
      title: 'Expenses'.tr,
      showBack: true,
      showBottomNav: false,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: Text('Add expense'.tr),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SearchField(
              hint: 'Search expense…'.tr,
              onChanged: controller.onSearchChanged,
            ),
          ),
          Expanded(
            child: PaginatedListView<Expense>(
              controller: controller,
              emptyMessage: 'No expenses recorded.'.tr,
              itemBuilder: (context, e) => Card(
                child: ListTile(
                  leading: const Icon(Icons.payments_outlined,
                      color: AppColors.danger),
                  title: Text(e.payee?.isNotEmpty == true
                      ? e.payee!
                      : e.accountName),
                  subtitle: Text([
                    e.accountName,
                    if (e.date != null) _date(e.date),
                  ].where((s) => s.isNotEmpty).join(' · ')),
                  trailing: Text(Formatters.money(e.amount),
                      style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.danger)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _date(String? iso) {
    final dt = iso == null ? null : DateTime.tryParse(iso);
    return dt == null ? '' : DateFormat('dd MMM yyyy').format(dt);
  }

  void _openForm(BuildContext context) => Get.bottomSheet(
        const _ExpenseForm(),
        isScrollControlled: true,
        backgroundColor: Theme.of(context).cardColor,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      );
}

class _ExpenseForm extends StatefulWidget {
  const _ExpenseForm();
  @override
  State<_ExpenseForm> createState() => _ExpenseFormState();
}

class _ExpenseFormState extends State<_ExpenseForm> {
  final controller = Get.find<ExpensesController>();
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _payee = TextEditingController();
  final _memo = TextEditingController();
  String? _accountId;
  String? _paidFromId;
  DateTime _date = DateTime.now();
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    _payee.dispose();
    _memo.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_accountId == null || _paidFromId == null) {
      Snack.error('Pick an expense category and a paid-from account.'.tr);
      return;
    }
    setState(() => _saving = true);
    final ok = await controller.create({
      'date': DateFormat('yyyy-MM-dd').format(_date),
      'account': _accountId,
      'paid_from': _paidFromId,
      'amount': double.tryParse(_amount.text.trim()) ?? 0,
      'payee': _payee.text.trim(),
      'memo': _memo.text.trim(),
    });
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      Snack.success('Expense saved.'.tr);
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
              Text('Add expense'.tr,
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              TextFormField(
                controller: _amount,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: 'Amount *'.tr),
                validator: (v) =>
                    (double.tryParse(v?.trim() ?? '') ?? 0) <= 0
                        ? 'Enter a valid amount.'.tr
                        : null,
              ),
              const SizedBox(height: 12),
              Obx(() => DropdownButtonFormField<String>(
                    initialValue: _accountId,
                    isExpanded: true,
                    decoration:
                        InputDecoration(labelText: 'Expense category *'.tr),
                    items: controller.expenseAccounts
                        .map((a) => DropdownMenuItem(
                            value: a.id, child: Text(a.name)))
                        .toList(),
                    onChanged: (v) => setState(() => _accountId = v),
                  )),
              const SizedBox(height: 12),
              Obx(() => DropdownButtonFormField<String>(
                    initialValue: _paidFromId,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: 'Paid from *'.tr),
                    items: controller.cashAccounts
                        .map((a) => DropdownMenuItem(
                            value: a.id, child: Text(a.name)))
                        .toList(),
                    onChanged: (v) => setState(() => _paidFromId = v),
                  )),
              const SizedBox(height: 12),
              TextFormField(
                controller: _payee,
                decoration: InputDecoration(labelText: 'Payee'.tr),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _memo,
                decoration: InputDecoration(labelText: 'Memo'.tr),
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Date'.tr),
                subtitle: Text(DateFormat('dd MMM yyyy').format(_date)),
                trailing: const Icon(Icons.calendar_today, size: 18),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _date,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) setState(() => _date = picked);
                },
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
