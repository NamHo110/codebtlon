import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    // Lắng nghe trạng thái đăng nhập từ AuthProvider để lấy Avatar của người dùng
    final authProvider = Provider.of<AuthProvider>(context);
    final user = authProvider.currentUser;

    return AppBar(
      elevation: 0,
      backgroundColor: Colors.white,
      centerTitle: false,
      title: Row(
        children: [
          // Logo Xe máy bên góc trái
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF0F4C81).withAlpha(26),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.motorcycle,
              color: Color(0xFF0F4C81),
              size: 24,
            ),
          ),
          const SizedBox(width: 10),
          // Tên ứng dụng
          const Text(
            'APP Thuê Xe Máy',
            style: TextStyle(
              color: Color(0xFF0F4C81),
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ],
      ),
      actions: [
        // Avatar hình tròn của người dùng ở bên phải AppBar
        Padding(
          padding: const EdgeInsets.only(right: 16.0),
          child: GestureDetector(
            onTap: () {
              // Lớp điều hướng có thể gắn thêm sau để chuyển sang Tab Tôi
            },
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.grey.shade300, width: 1.5),
              ),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: Colors.grey.shade100,
                backgroundImage: (user != null && user.avatarUrl.isNotEmpty)
                    ? NetworkImage(user.avatarUrl)
                    : null,
                child: (user == null || user.avatarUrl.isEmpty)
                    ? const Icon(Icons.person, color: Colors.grey, size: 20)
                    : null,
              ),
            ),
          ),
        ),
      ],
      // Đường kẻ mỏng ở dưới AppBar để chia tách
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          color: Colors.grey.shade100,
          height: 1,
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
