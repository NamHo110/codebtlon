import 'package:flutter/material.dart';

class NotificationScreen extends StatelessWidget {
  const NotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thông báo'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text('Danh sách thông báo của bạn sẽ hiển thị ở đây.'),
      ),
    );
  }
}
