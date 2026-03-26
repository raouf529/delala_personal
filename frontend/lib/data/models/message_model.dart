class Message {
  final dynamic messageId; // Can be int (local DB) or String (Firestore)
  final dynamic chatId; // Can be int (local DB) or String (Firestore)
  final int? senderId;
  final String? text;
  final String? messageType; // file, image, text
  final bool isRead;
  final String? filePath;
  final String? sentAt;

  Message({
    this.messageId,
    this.chatId,
    this.senderId,
    this.text,
    this.messageType,
    this.isRead = false,
    this.filePath,
    this.sentAt,
  });

  factory Message.fromMap(Map<String, dynamic> json) => Message(
        messageId: json['message_id'] ?? json['id'],
        chatId: json['chat_id'],
        senderId: json['sender_id'] is int ? json['sender_id'] : int.tryParse(json['sender_id']?.toString() ?? '0'),
        text: json['text'],
        messageType: json['message_type'],
        isRead: json['is_read'] is bool ? json['is_read'] : (json['is_read'] ?? 0) == 1 || json['is_read'] == true,
        filePath: json['file_path'],
        sentAt: json['sent_at'],
      );

  // For Firestore API response
  factory Message.fromFirestore(Map<String, dynamic> json) => Message(
        messageId: json['id'],
        chatId: json['chat_id'],
        senderId: json['sender_id'] is int ? json['sender_id'] : int.tryParse(json['sender_id']?.toString() ?? '0'),
        text: json['text'],
        messageType: json['message_type'] ?? 'text',
        isRead: json['is_read'] == true || json['is_read'] == 1,
        filePath: json['file_path'],
        sentAt: json['sent_at'],
      );

  Map<String, dynamic> toMap() => {
        if (messageId != null) 'message_id': messageId,
        'chat_id': chatId,
        'sender_id': senderId,
        'text': text,
        'message_type': messageType,
        'is_read': isRead ? 1 : 0,
        'file_path': filePath,
        'sent_at': sentAt,
      };

  Map<String, dynamic> toJson() => {
        if (messageId != null) 'id': messageId,
        'chat_id': chatId,
        'sender_id': senderId,
        'text': text,
        'message_type': messageType,
        'is_read': isRead,
        'file_path': filePath,
        'sent_at': sentAt,
      };
}
