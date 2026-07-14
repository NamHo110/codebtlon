import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/notification_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final Color themeColor = const Color(0xFF0F4C81);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final uid = authProvider.currentUser?.uid;
      if (uid != null) {
        Provider.of<NotificationProvider>(context, listen: false).fetchNotifications(uid);
      }
    });
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'order_pending':
        return Icons.hourglass_top_outlined;
      case 'order_approved':
        return Icons.check_circle_outline;
      case 'order_cancelled':
        return Icons.cancel_outlined;
      case 'order_completed':
        return Icons.done_all;
      default:
        return Icons.notifications_none_outlined;
    }
  }

  Color _colorForType(String type) {
    switch (type) {
      case 'order_pending':
        return Colors.orange.shade700;
      case 'order_approved':
        return Colors.green.shade700;
      case 'order_cancelled':
        return Colors.red.shade700;
      case 'order_completed':
        return Colors.blue.shade700;
      default:
        return themeColor;
    }
  }

  String _formatTime(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inMinutes < 1) return 'Vừa xong';
    if (diff.inMinutes < 60) return '${diff.inMinutes} phút trước';
    if (diff.inHours < 24) return '${diff.inHours} giờ trước';
    if (diff.inDays < 7) return '${diff.inDays} ngày trước';
    return '${time.day}/${time.month}/${time.year}';
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final notificationProvider = Provider.of<NotificationProvider>(context);

    if (authProvider.currentUser == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Thông báo', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
          centerTitle: true,
          backgroundColor: themeColor,
        ),
        body: const Center(child: Text('Vui lòng đăng nhập để xem thông báo')),
      );
    }

    final notifications = notificationProvider.notifications;

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        title: const Text('Thông báo', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        centerTitle: true,
        backgroundColor: themeColor,
        elevation: 0,
        actions: [
          if (notificationProvider.unreadCount > 0)
            TextButton(
              onPressed: () => notificationProvider.markAllAsRead(),
              child: const Text('Đọc tất cả', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
        ],
      ),
      body: RefreshIndicator(
        color: themeColor,
        onRefresh: () => notificationProvider.fetchNotifications(authProvider.currentUser!.uid),
        child: notificationProvider.isLoading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFF0F4C81)))
            : notifications.isEmpty
            ? _buildEmptyState()
            : ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: notifications.length,
          itemBuilder: (context, index) {
            return _buildNotificationCard(notifications[index], notificationProvider);
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        height: MediaQuery.of(context).size.height - kToolbarHeight - kBottomNavigationBarHeight - 160,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(color: themeColor.withAlpha(15), shape: BoxShape.circle),
              child: Icon(Icons.notifications_none_outlined, color: themeColor.withAlpha(150), size: 72),
            ),
            const SizedBox(height: 24),
            Text('Chưa có thông báo nào', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey.shade800)),
            const SizedBox(height: 12),
            Text(
              'Các cập nhật về đơn thuê và hệ thống sẽ hiển thị tại đây.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade500, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationCard(NotificationModel noti, NotificationProvider provider) {
    final color = _colorForType(noti.type);

    return GestureDetector(
      onTap: () => provider.markAsRead(noti.id),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: noti.isRead ? Colors.white : themeColor.withAlpha(10),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withAlpha(26), shape: BoxShape.circle),
              child: Icon(_iconForType(noti.type), color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          noti.title,
                          style: TextStyle(
                            fontWeight: noti.isRead ? FontWeight.w600 : FontWeight.bold,
                            fontSize: 14,
                            color: const Color(0xFF1E1E1E),
                          ),
                        ),
                      ),
                      if (!noti.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.only(left: 6, top: 4),
                          decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    noti.message,
                    style: TextStyle(fontSize: 12.5, color: Colors.grey.shade600, height: 1.3),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _formatTime(noti.createdAt),
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}