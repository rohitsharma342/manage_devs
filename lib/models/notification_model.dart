enum NotificationType { taskAssigned, taskUpdated, taskCompleted, mention, deadline }

class NotificationModel {
  final String id;
  final String title;
  final String message;
  final NotificationType type;
  final String? relatedTaskId;
  final String? relatedUserId;
  final DateTime timestamp;
  final bool isRead;

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    this.relatedTaskId,
    this.relatedUserId,
    required this.timestamp,
    required this.isRead,
  });

  NotificationModel copyWith({
    String? id,
    String? title,
    String? message,
    NotificationType? type,
    String? relatedTaskId,
    String? relatedUserId,
    DateTime? timestamp,
    bool? isRead,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      relatedTaskId: relatedTaskId ?? this.relatedTaskId,
      relatedUserId: relatedUserId ?? this.relatedUserId,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
    );
  }
}