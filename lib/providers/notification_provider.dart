import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/notification_model.dart';

class NotificationProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<NotificationModel> _notifications = [];
  bool _isLoading = false;

  List<NotificationModel> get notifications => _notifications;
  bool get isLoading => _isLoading;
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  bool get isFirebaseAvailable {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  // Dữ liệu mock để test offline
  List<NotificationModel> _mockNotifications(String userId) {
    return [
      NotificationModel(
        id: 'noti_1',
        userId: userId,
        title: 'Đơn thuê đã được duyệt',
        message: 'Yêu cầu thuê xe Honda Wave Alpha 110 của bạn đã được chủ xe chấp nhận.',
        type: 'order_approved',
        relatedOrderId: 'order_1',
        isRead: false,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      NotificationModel(
        id: 'noti_2',
        userId: userId,
        title: 'Có yêu cầu thuê xe mới',
        message: 'Bạn nhận được yêu cầu thuê xe Yamaha Exciter 150 từ một khách hàng mới.',
        type: 'order_pending',
        relatedOrderId: 'order_2',
        isRead: true,
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
      NotificationModel(
        id: 'noti_3',
        userId: userId,
        title: 'Chào mừng đến với Go Bike!',
        message: 'Cảm ơn bạn đã đăng ký tài khoản. Hãy khám phá các mẫu xe đang có sẵn ngay hôm nay.',
        type: 'system',
        isRead: true,
        createdAt: DateTime.now().subtract(const Duration(days: 3)),
      ),
    ];
  }

  // Tải danh sách thông báo của user hiện tại
  Future<void> fetchNotifications(String userId) async {
    if (userId.isEmpty) return;

    _isLoading = true;
    notifyListeners();

    try {
      if (isFirebaseAvailable) {
        final snapshot = await _firestore
            .collection('notifications')
            .where('userId', isEqualTo: userId)
            .orderBy('createdAt', descending: true)
            .get();

        if (snapshot.docs.isNotEmpty) {
          _notifications = snapshot.docs.map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return NotificationModel.fromMap(data);
          }).toList();
        } else {
          _notifications = _mockNotifications(userId);
        }
      } else {
        _notifications = _mockNotifications(userId);
      }
    } catch (e) {
      debugPrint("Lỗi nạp danh sách thông báo: $e. Sử dụng dữ liệu Mock.");
      _notifications = _mockNotifications(userId);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Đánh dấu 1 thông báo đã đọc
  Future<void> markAsRead(String notificationId) async {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index == -1 || _notifications[index].isRead) return;

    _notifications[index] = _notifications[index].copyWith(isRead: true);
    notifyListeners();

    if (isFirebaseAvailable) {
      try {
        await _firestore.collection('notifications').doc(notificationId).update({'isRead': true});
      } catch (e) {
        debugPrint("Lỗi khi cập nhật trạng thái đã đọc: $e");
      }
    }
  }

  // Đánh dấu tất cả đã đọc
  Future<void> markAllAsRead() async {
    _notifications = _notifications.map((n) => n.copyWith(isRead: true)).toList();
    notifyListeners();

    if (isFirebaseAvailable) {
      try {
        final batch = _firestore.batch();
        for (var n in _notifications) {
          batch.update(_firestore.collection('notifications').doc(n.id), {'isRead': true});
        }
        await batch.commit();
      } catch (e) {
        debugPrint("Lỗi khi đánh dấu tất cả đã đọc: $e");
      }
    }
  }
}