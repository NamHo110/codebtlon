import 'package:flutter/material.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Các xe đã lưu'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text('Danh sách xe máy bạn đã lưu sẽ hiển thị ở đây.'),
      ),
    );
  }
}
