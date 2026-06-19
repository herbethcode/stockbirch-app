/// An in-app notification — mirrors `NotificationSerializer`.
class AppNotification {
  final String id;
  final String title;
  final String body;
  final String category;
  final Map<String, dynamic> data;
  final bool isRead;
  final String? createdAt;

  const AppNotification({
    required this.id,
    this.title = '',
    this.body = '',
    this.category = '',
    this.data = const {},
    this.isRead = false,
    this.createdAt,
  });

  /// A `route` deep-link the client can navigate to when tapped, if present.
  String? get route => data['route']?.toString();

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
        id: j['id']?.toString() ?? '',
        title: j['title'] as String? ?? '',
        body: j['body'] as String? ?? '',
        category: j['category'] as String? ?? '',
        data: (j['data'] as Map?)?.cast<String, dynamic>() ?? const {},
        isRead: j['is_read'] as bool? ?? false,
        createdAt: j['created_at'] as String?,
      );
}
