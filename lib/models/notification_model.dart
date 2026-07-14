class NotificationModel {
  final String id;
  final String userId; // Người nhận thông báo
  final String title;
  final String message;
  final String type; // 'order_pending', 'order_approved', 'order_cancelled', 'order_completed', 'system'
  final String? relatedOrderId; // Liên kết tới đơn hàng liên quan (nếu có)
  final bool isRead;
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    this.relatedOrderId,
    this.isRead = false,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'message': message,
      'type': type,
      'relatedOrderId': relatedOrderId,
      'isRead': isRead,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      message: map['message'] ?? '',
      type: map['type'] ?? 'system',
      relatedOrderId: map['relatedOrderId'],
      isRead: map['isRead'] ?? false,
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  NotificationModel copyWith({bool? isRead}) {
    return NotificationModel(
      id: id,
      userId: userId,
      title: title,
      message: message,
      type: type,
      relatedOrderId: relatedOrderId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt,
    );
  }
}