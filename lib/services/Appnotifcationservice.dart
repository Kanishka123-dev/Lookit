import 'package:hive/hive.dart';
import '../hive/app_notification.dart';

class AppNotificationService {
  static final Box<AppNotification> _box =
      Hive.box<AppNotification>('notifications');

  static Future<void> saveFromApi(List data) async {
    for (final item in data) {
      final notification = AppNotification.fromJson(item);
      if (!_box.containsKey(notification.id)) {
        await _box.put(notification.id, notification);
      }
    }
  }

  static Future<void> markAsRead(int id) async {
    final notification = _box.get(id);
    if (notification != null) {
      notification.isRead = true;
      await notification.save();
    }
  }

  static AppNotification? getNotification(int id) {
    return _box.get(id);
  }

  static Future<void> markAllAsRead() async {
    for (final notification in _box.values) {
      if (!notification.isRead) {
        notification.isRead = true;
        await notification.save();
      }
    }
  }

  static Future<void> markAsUnread(int id) async {
    final notification = _box.get(id);
    if (notification != null) {
      notification.isRead = false;
      await notification.save();
    }
  }

  static List<AppNotification> getAll() {
    final list = _box.values.toList();
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  static int unreadCount() {
    return _box.values.where((n) => !n.isRead).length;
  }

  static Future<void> delete(int id) async {
    await _box.delete(id);
  }

  static Future<void> clearAll() async {
    await _box.clear();
  }
}
