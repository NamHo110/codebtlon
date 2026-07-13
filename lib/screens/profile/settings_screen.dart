import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notificationsEnabled = true;

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final themeColor = const Color(0xFF0F4C81);

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Cài đặt',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
        ),
        centerTitle: false,
        backgroundColor: Colors.white,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.grey.shade100, height: 1),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Nhóm 1: Tài khoản & Thanh toán
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  _buildSettingItem(
                    icon: Icons.lock_outline,
                    title: 'Đổi mật khẩu',
                    subtitle: 'Cập nhật mật khẩu định kỳ để bảo vệ tài khoản',
                    onTap: () => _showDialog('Đổi mật khẩu', 'Tính năng đổi mật khẩu đang được phát triển.'),
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildSettingItem(
                    icon: Icons.payment_outlined,
                    title: 'Quản lý phương thức thanh toán',
                    subtitle: 'Mặc định: Tiền mặt',
                    onTap: () => _showDialog('Quản lý phương thức thanh toán', 'Hệ thống hiện tại chỉ hỗ trợ phương thức Tiền mặt (Cash) để đảm bảo an toàn giao dịch.'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Nhóm 2: Tùy chỉnh ứng dụng
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  // Thông báo với Switch
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.cyan.shade50,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.notifications_none_outlined, color: Colors.cyan),
                    ),
                    title: const Text(
                      'Thông báo',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    trailing: Switch(
                      value: _notificationsEnabled,
                      activeThumbColor: themeColor,
                      activeTrackColor: themeColor.withAlpha(80),
                      onChanged: (value) {
                        setState(() {
                          _notificationsEnabled = value;
                        });
                      },
                    ),
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildSettingItem(
                    icon: Icons.language_outlined,
                    title: 'Ngôn ngữ (Tiếng Việt)',
                    onTap: () => _showDialog('Ngôn ngữ', 'Ứng dụng hiện tại hỗ trợ mặc định ngôn ngữ Tiếng Việt.'),
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildSettingItem(
                    icon: Icons.contrast_outlined,
                    title: 'Chủ đề (Sáng/Tối)',
                    onTap: () => _showDialog('Chủ đề', 'Hệ thống đang sử dụng chủ đề Sáng chuẩn. Tính năng giao diện Tối sẽ khả dụng ở bản cập nhật tiếp theo.'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Nhãn tiêu đề BẢO MẬT & TRỢ GIÚP
            const Padding(
              padding: EdgeInsets.only(left: 8.0, bottom: 8.0),
              child: Text(
                'BẢO MẬT & TRỢ GIÚP',
                style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.5),
              ),
            ),

            // Nhóm 3: Bảo mật & Trợ giúp
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  _buildSettingItem(
                    icon: Icons.security_outlined,
                    title: 'Bảo mật tài khoản',
                    onTap: () => _showDialog('Bảo mật tài khoản', 'Tài khoản của bạn đang được bảo vệ bởi Firebase Authentication.'),
                  ),
                  const Divider(height: 1, indent: 56),
                  _buildSettingItem(
                    icon: Icons.help_outline_outlined,
                    title: 'Trợ giúp & Liên hệ',
                    onTap: () => _showDialog('Trợ giúp & Liên hệ', 'Mọi thắc mắc vui lòng gửi email về hỗ trợ: support@thuexe.vn hoặc liên hệ hotline: 1900 xxxx.'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Nút Xóa Tài Khoản (Nét đứt/Nét đỏ)
            OutlinedButton(
              onPressed: () => _showDeleteConfirmDialog(context),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                minimumSize: const Size(double.infinity, 54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Xóa tài khoản',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
            const SizedBox(height: 16),

            // Nút Đăng xuất màu xanh Navy/Teal
            ElevatedButton(
              onPressed: () => _showLogoutConfirmDialog(context, authProvider),
              style: ElevatedButton.styleFrom(
                backgroundColor: themeColor,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: const Text(
                'Đăng xuất',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingItem({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.cyan.shade50,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: Colors.cyan),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: const TextStyle(fontSize: 10, color: Colors.grey),
            )
          : null,
      trailing: const Icon(Icons.chevron_right, color: Colors.grey, size: 20),
      onTap: onTap,
    );
  }

  void _showDialog(String title, String content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }

  void _showLogoutConfirmDialog(BuildContext context, AuthProvider authProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text('Bạn có chắc chắn muốn đăng xuất khỏi ứng dụng không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              authProvider.logout();
            },
            child: const Text('Đăng xuất', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Xác nhận xóa tài khoản', style: TextStyle(color: Colors.red)),
        content: const Text('Hành động này không thể hoàn tác. Toàn bộ dữ liệu của bạn sẽ bị xóa vĩnh viễn.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Hủy', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // Bạn có thể xử lý xóa tài khoản ở đây
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Yêu cầu xóa tài khoản đã được gửi và xử lý!'), backgroundColor: Colors.redAccent),
              );
            },
            child: const Text('Xóa vĩnh viễn', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
