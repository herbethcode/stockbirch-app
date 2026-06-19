import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../config/app_colors.dart';
import '../../data/models/notification_model.dart';
import '../../global_widgets/app_scaffold.dart';
import '../../global_widgets/list_widgets.dart';
import '../../routes/app_pages.dart';
import 'notifications_controller.dart';

class NotificationsView extends GetView<NotificationsController> {
  const NotificationsView({super.key});

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentRoute: Routes.notifications,
      title: 'Notifications'.tr,
      showBack: true,
      showBottomNav: false,
      actions: [
        TextButton(
          onPressed: controller.markAllRead,
          child: Text('Mark all read'.tr),
        ),
      ],
      body: PaginatedListView<AppNotification>(
        controller: controller,
        emptyMessage: 'No notifications.'.tr,
        itemBuilder: (context, n) => Card(
          color: n.isRead ? null : AppColors.primary.withValues(alpha: 0.06),
          child: ListTile(
            onTap: () {
              controller.markRead(n);
              final route = n.route;
              if (route != null && route.isNotEmpty) Get.toNamed(route);
            },
            leading: CircleAvatar(
              backgroundColor: AppColors.primary.withValues(alpha: 0.14),
              child: Icon(_icon(n.category), color: AppColors.primary, size: 20),
            ),
            title: Text(
              n.title,
              style: TextStyle(
                  fontWeight:
                      n.isRead ? FontWeight.w500 : FontWeight.w700),
            ),
            subtitle: Text(
              [
                if (n.body.isNotEmpty) n.body,
                _date(n.createdAt),
              ].where((s) => s.isNotEmpty).join('\n'),
            ),
            isThreeLine: n.body.isNotEmpty,
            trailing: n.isRead
                ? null
                : const Icon(Icons.circle, size: 10, color: AppColors.primary),
          ),
        ),
      ),
    );
  }

  IconData _icon(String category) {
    switch (category.toUpperCase()) {
      case 'STOCK':
      case 'LOW_STOCK':
        return Icons.warehouse_outlined;
      case 'SALE':
        return Icons.sell_outlined;
      case 'PURCHASE':
        return Icons.local_shipping_outlined;
      case 'APPROVAL':
        return Icons.verified_outlined;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  String _date(String? iso) {
    final dt = iso == null ? null : DateTime.tryParse(iso);
    return dt == null
        ? ''
        : DateFormat('dd MMM yyyy · HH:mm').format(dt.toLocal());
  }
}
