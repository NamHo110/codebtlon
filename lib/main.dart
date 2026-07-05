import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'providers/motorbike_provider.dart';
import 'providers/order_provider.dart';
import 'providers/notification_provider.dart';
import 'screens/main_navigation_screen.dart';
// import 'firebase_options.dart'; // MỞ COMMENT dòng này sau khi chạy 'flutterfire configure'

void main() async {
  // Đảm bảo các dịch vụ hệ thống của Flutter được khởi tạo trước khi gọi Firebase
  WidgetsFlutterBinding.ensureInitialized();

  // Khởi tạo Firebase
  try {
    // 1. KHI CHƯA CHẠY LỆNH 'flutterfire configure':
    // Thử khởi tạo mặc định (sẽ hoạt động nếu bạn đã cấu hình thủ công file google-services.json trên Android)
    await Firebase.initializeApp();
    debugPrint("Khởi tạo Firebase thành công!");
  } catch (e) {
    debugPrint("Lưu ý: Firebase chưa được liên kết. Vui lòng làm theo hướng dẫn cấu hình chi tiết bên dưới.");
    // 2. KHI ĐÃ CHẠY LỆNH 'flutterfire configure':
    // Bạn hãy mở comment đoạn code dưới đây và xóa đoạn try-catch này đi:
    /*
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    */
  }

  runApp(
    // Sử dụng MultiProvider để quản lý trạng thái toàn cục theo hướng đối tượng (OOP)
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => MotorbikeProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App Thuê Xe Máy',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF0F4C81)), // Tông xanh Navy thanh lịch
        useMaterial3: true,
      ),
      // Chỉ định trang chính điều hướng (Ban đầu dẫn tới màn hình trống MainNavigationScreen)
      home: const MainNavigationScreen(),
    );
  }
}
