import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'home/home_screen.dart';
import 'saved/saved_screen.dart';
import 'orders/orders_screen.dart';
import 'notifications/notification_screen.dart';
import 'profile/profile_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  // Danh sách 5 màn hình tương ứng với 5 tab điều hướng dưới chân trang
  final List<Widget> _screens = const [
    HomeScreen(),
    SavedScreen(),
    OrdersScreen(),
    NotificationScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final selectedIndex = authProvider.currentTabIndex;

    return Scaffold(
      extendBody: true, // Cho phép nội dung trang hiển thị tràn xuống dưới thanh điều hướng nổi
      // Sử dụng IndexedStack để giữ trạng thái cuộn/tìm kiếm của từng tab khi chuyển đổi qua lại
      body: IndexedStack(
        index: selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 16.0, left: 16.0, right: 16.0),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30), // Tạo hình dáng bo tròn "đảo nổi"
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(38), // Tăng độ đậm (khoảng 15% opacity)
                  blurRadius: 20, // Tăng độ mịn mờ
                  spreadRadius: 3, // Tăng độ rộng lan tỏa của bóng đổ
                  offset: const Offset(0, 2), // Bóng lan nhẹ lên cả phía trên
                )
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(30),
              child: BottomNavigationBar(
                currentIndex: selectedIndex,
                onTap: (index) {
                  authProvider.setTabIndex(index);
                },
                type: BottomNavigationBarType.fixed, // Đảm bảo hiển thị đầy đủ icon và nhãn cho 5 tab
                selectedItemColor: const Color(0xFF0F4C81), // Màu xanh Navy chủ đạo
                unselectedItemColor: Colors.grey.shade400,
                selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11),
                unselectedLabelStyle: const TextStyle(fontSize: 10),
                backgroundColor: Colors.white,
                elevation: 0,
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.home_outlined),
                    activeIcon: Icon(Icons.home),
                    label: 'Trang chủ',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.favorite_border),
                    activeIcon: Icon(Icons.favorite),
                    label: 'Đã lưu',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.directions_bike_outlined),
                    activeIcon: Icon(Icons.directions_bike),
                    label: 'Đơn thuê',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.notifications_outlined),
                    activeIcon: Icon(Icons.notifications),
                    label: 'Thông báo',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.person_outline),
                    activeIcon: Icon(Icons.person),
                    label: 'Tôi',
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
