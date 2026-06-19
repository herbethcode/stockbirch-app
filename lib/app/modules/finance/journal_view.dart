import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../data/models/finance_model.dart';
import '../../global_widgets/app_scaffold.dart';
import '../../global_widgets/list_widgets.dart';
import '../../routes/app_pages.dart';
import '../../utils/formatters.dart';
import 'finance_controllers.dart';

class JournalView extends GetView<JournalController> {
  const JournalView({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentRoute: Routes.generalJournal,
      title: 'General Journal'.tr,
      showBack: true,
      showBottomNav: false,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SearchField(
              hint: 'Search entry…'.tr,
              onChanged: controller.onSearchChanged,
            ),
          ),
          Expanded(
            child: PaginatedListView<JournalEntry>(
              controller: controller,
              emptyMessage: 'No journal entries yet.'.tr,
              itemBuilder: (context, e) => Card(
                child: ExpansionTile(
                  shape: const Border(),
                  title: Row(
                    children: [
                      Expanded(
                        child: Text(e.reference.isEmpty ? e.sourceDisplay : e.reference,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                      ),
                      Text(Formatters.money(e.total),
                          style:
                              const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  subtitle: Text([
                    e.sourceDisplay,
                    if (e.date != null)
                      DateFormat('dd MMM yyyy')
                          .format(DateTime.parse(e.date!)),
                    if ((e.memo ?? '').isNotEmpty) e.memo!,
                  ].where((s) => s.isNotEmpty).join(' · ')),
                  children: [
                    for (final l in e.lines)
                      ListTile(
                        dense: true,
                        title: Text('${l.accountCode}  ${l.accountName}'),
                        trailing: Text(
                          l.debit > 0
                              ? 'Dr ${Formatters.money(l.debit)}'
                              : 'Cr ${Formatters.money(l.credit)}',
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
