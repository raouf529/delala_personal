class NotificationModel {
  final int? notificationId;
  final int? userId;
  final String? title;
  final String? body;
  final bool isRead;
  final String? createdAt;

  NotificationModel({
    this.notificationId,
    this.userId,
    this.title,
    this.body,
    this.isRead = false,
    this.createdAt,
  });

  factory NotificationModel.fromMap(Map<String, dynamic> json) =>
      NotificationModel(
        notificationId: json['notification_id'] as int?,
        userId: json['user_id'],
        title: json['title'],
        body: json['body'],
        isRead: (json['is_read'] ?? 0) == 1,
        createdAt: json['created_at'],
      );

  Map<String, dynamic> toMap() => {
        if (notificationId != null) 'notification_id': notificationId,
        'user_id': userId,
        'title': title,
        'body': body,
        'is_read': isRead ? 1 : 0,
        'created_at': createdAt,
      };
}
