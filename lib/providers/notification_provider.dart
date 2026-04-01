import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../data/static_data.dart';

class NotificationProvider extends ChangeNotifier {
  List<NotificationModel> _notifications = [];
  bool _isLoading = false;

  List<NotificationModel> get notifications => _notifications;
  bool get isLoading => _isLoading;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  Future<void> loadNotifications() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 500));

    _notifications = List.from(StaticData.notifications);
    _notifications.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    _isLoading = false;
    notifyListeners();
  }

  Future<void> markAsRead(String notificationId) async {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      final staticIndex = StaticData.notifications.indexWhere((n) => n.id == notificationId);
      if (staticIndex != -1) {
        StaticData.notifications[staticIndex] = StaticData.notifications[staticIndex].copyWith(isRead: true);
      }
      notifyListeners();
    }
  }

  Future<void> markAllAsRead() async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 300));

    _notifications = _notifications.map((n) => n.copyWith(isRead: true)).toList();
    for (int i = 0; i < StaticData.notifications.length; i++) {
      StaticData.notifications[i] = StaticData.notifications[i].copyWith(isRead: true);
    }

    _isLoading = false;
    notifyListeners();
  }

  void addNotification(NotificationModel notification) {
    _notifications.insert(0, notification);
    StaticData.notifications.insert(0, notification);
    notifyListeners();
  }
}