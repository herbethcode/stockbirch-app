import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../config/app_colors.dart';
import '../../data/models/purchase_model.dart';
import '../../global_widgets/app_scaffold.dart';
import '../../global_widgets/list_widgets.dart';
import '../../global_widgets/snackbars.dart';
import '../../routes/app_pages.dart';
import '../../utils/formatters.dart';
import 'approvals_controller.dart';

class ApprovalsView extends GetView<ApprovalsController> {
  const ApprovalsView({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentRoute: Routes.approvalChain,
      title: 'Approval Chain'.tr,
      showBack: true,
      showBottomNav: false,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: Text('Add level'.tr),
      ),
      body: PaginatedListView<ApprovalLevel>(
        controller: controller,
        emptyMessage: 'No approval levels — purchases auto-approve.'.tr,
        itemBuilder: (context, l) => Card(
          child: ListTile(
            onTap: () => _openForm(context, level: l),
            onLongPress: () => controller.confirmDelete(l),
            leading: CircleAvatar(
              backgroundColor: AppColors.primary.withValues(alpha: 0.15),
              child: Text('${l.level}',
                  style: const TextStyle(
                      color: AppColors.primary, fontWeight: FontWeight.w700)),
            ),
            title: Text(l.name),
            subtitle: Text(
              '${'Min'.tr} ${Formatters.money(l.minAmount)} · ${l.approverNames.join(', ')}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }

  void _openForm(BuildContext context, {ApprovalLevel? level}) => Get.bottomSheet(
        _LevelForm(level: level),
        isScrollControlled: true,
        backgroundColor: Theme.of(context).cardColor,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      );
}

class _LevelForm extends StatefulWidget {
  const _LevelForm({this.level});
  final ApprovalLevel? level;
  @override
  State<_LevelForm> createState() => _LevelFormState();
}

class _LevelFormState extends State<_LevelForm> {
  final controller = Get.find<ApprovalsController>();
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.level?.name ?? '');
  late final _level =
      TextEditingController(text: '${widget.level?.level ?? 1}');
  late final _min =
      TextEditingController(text: Formatters.number(widget.level?.minAmount ?? 0));
  late final Set<String> _approvers = {...?widget.level?.approvers};
  late bool _active = widget.level?.isActive ?? true;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _level.dispose();
    _min.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final ok = await controller.save(
      existing: widget.level,
      body: {
        'name': _name.text.trim(),
        'level': int.tryParse(_level.text.trim()) ?? 1,
        'min_amount': double.tryParse(_min.text.trim()) ?? 0,
        'approvers': _approvers.toList(),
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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.level == null ? 'Add level'.tr : 'Edit level'.tr,
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              TextFormField(
                controller: _name,
                decoration: InputDecoration(labelText: 'Name *'.tr),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Name is required.'.tr
                    : null,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _level,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(labelText: 'Order'.tr),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _min,
                      keyboardType: const TextInputType.numberWithOptions(
                          decimal: true),
                      decoration:
                          InputDecoration(labelText: 'Min amount'.tr),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text('Approvers'.tr,
                  style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 8),
              Obx(
                () => Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: controller.users.map((u) {
                    final selected = _approvers.contains(u.id);
                    return FilterChip(
                      label: Text(u.fullName.isNotEmpty ? u.fullName : u.email),
                      selected: selected,
                      onSelected: (v) => setState(() {
                        v ? _approvers.add(u.id) : _approvers.remove(u.id);
                      }),
                    );
                  }).toList(),
                ),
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
