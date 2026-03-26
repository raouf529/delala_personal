import '../models/notification_model.dart';
import '/database/dbhelper.dart';

class NotificationRepository {
  final DBHelper dbHelper = DBHelper.instance;

  Future<int> insertNotification(NotificationModel notification) async {
    final db = await dbHelper.database;
    return await db.insert('notifications', notification.toMap());
  }

  Future<List<NotificationModel>> getNotificationsByUserId(int userId) async {
    final db = await dbHelper.database;
    final result =
        await db.query('notifications', where: 'user_id = ?', whereArgs: [userId]);
    return result.map((map) => NotificationModel.fromMap(map)).toList();
  }

  Future<int> markAsRead(int notificationId) async {
    final db = await dbHelper.database;
    return await db.update('notifications', {'is_read': 1},
        where: 'notification_id = ?', whereArgs: [notificationId]);
  }
}
