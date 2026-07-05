import 'package:flutter/material.dart';
import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  // Dữ liệu User giả lập ban đầu để sinh viên test giao diện trước khi liên kết Firebase Auth
  UserModel? _currentUser = UserModel(
    uid: 'user_khach_123',
    name: 'Nguyễn Duy Khánh',
    email: 'duykhanh@gmail.com',
    phoneNumber: '0987654321',
    avatarUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=150&q=80', // Ảnh avatar mẫu
    savedMotorbikeIds: [],
  );

  UserModel? get currentUser => _currentUser;

  bool get isLoggedIn => _currentUser != null;

  // Cập nhật danh sách xe đã lưu (yêu thích)
  void toggleSaveMotorbike(String motorbikeId) {
    if (_currentUser == null) return;
    
    final currentSaved = List<String>.from(_currentUser!.savedMotorbikeIds);
    if (currentSaved.contains(motorbikeId)) {
      currentSaved.remove(motorbikeId);
    } else {
      currentSaved.add(motorbikeId);
    }
    
    _currentUser = _currentUser!.copyWith(savedMotorbikeIds: currentSaved);
    notifyListeners();
  }

  // Đăng xuất giả lập
  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  // Đăng nhập giả lập
  void loginMock() {
    _currentUser = UserModel(
      uid: 'user_khach_123',
      name: 'Nguyễn Duy Khánh',
      email: 'duykhanh@gmail.com',
      phoneNumber: '0987654321',
      avatarUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=150&q=80',
      savedMotorbikeIds: [],
    );
    notifyListeners();
  }
}
