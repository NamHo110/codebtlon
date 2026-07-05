import 'package:flutter/material.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Đơn thuê'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text('Danh sách quản lý đơn đặt thuê xe sẽ hiển thị ở đây.'),
      ),
    );
  }
}
