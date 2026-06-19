import 'package:get/get.dart';

import '../../data/models/notification_model.dart';
import '../../data/repositories/base_repository.dart';
import '../../data/repositories/repositories.dart';
import '../../global_widgets/snackbars.dart';
import '../shared/paginated_list_controller.dart';

class NotificationsController extends PaginatedListController<AppNotification> {
  final NotificationRepository _repo = NotificationRepository();

  @override
  BaseRepository<AppNotification> get repository => _repo;

  Future<void> markRead(AppNotification n) async {
    if (n.isRead) return;
    try {
      await _repo.markRead(n.id);
      await refreshList();
    } catch (_) {}
  }

  Future<void> markAllRead() async {
    try {
      await _repo.markAllRead();
      await refreshList();
      Snack.success('All marked as read.'.tr);
    } catch (_) {
      Snack.error('Could not update notifications.'.tr);
    }
  }
}
