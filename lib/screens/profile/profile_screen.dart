import 'package:flutter/material.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Trang cá nhân'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text('Thông tin cá nhân người dùng (Tôi) sẽ hiển thị ở đây.'),
      ),
    );
  }
}
