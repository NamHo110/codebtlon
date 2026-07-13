import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import '../models/user_model.dart';
import '../services/firebase_auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final FirebaseAuthService _authService = FirebaseAuthService();
  
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;
  int _currentTabIndex = 0;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isLoggedIn => _currentUser != null;
  int get currentTabIndex => _currentTabIndex;

  void setTabIndex(int index) {
    _currentTabIndex = index;
    notifyListeners();
  }

  // Xác định xem Firebase có khả dụng hay không
  bool get isFirebaseAvailable {
    try {
      return Firebase.apps.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  AuthProvider() {
    _initializeAuth();
  }

  // Khởi tạo và kiểm tra trạng thái đăng nhập
  Future<void> _initializeAuth() async {
    _isLoading = true;
    notifyListeners();

    if (isFirebaseAvailable) {
      try {
        _currentUser = await _authService.getCurrentUser();
      } catch (e) {
        debugPrint("Lỗi nạp người dùng từ Firebase: $e");
      }
    } else {
      // Chế độ Mock mặc định để giao diện có dữ liệu chạy thử ngay lập tức (không bắt đăng nhập lúc đầu)
      _currentUser = UserModel(
        uid: 'user_khach_123',
        name: 'Nguyễn Duy Khánh',
        email: 'duykhanh@gmail.com',
        phoneNumber: '0987654321',
        avatarUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=150&q=80',
        savedMotorbikeIds: [],
      );
    }

    _isLoading = false;
    notifyListeners();
  }

  // Đăng nhập
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (isFirebaseAvailable) {
        _currentUser = await _authService.signInWithEmailAndPassword(email, password);
      } else {
        // Mock Login
        await Future.delayed(const Duration(milliseconds: 800)); // Giả lập độ trễ mạng
        if (email.toLowerCase() == 'admin@gmail.com' && password == '123456') {
          _currentUser = UserModel(
            uid: 'admin_mock',
            name: 'Quản trị viên (Mock)',
            email: email,
            phoneNumber: '0123456789',
            avatarUrl: 'https://images.unsplash.com/photo-1472099645785-5658abf4ff4e?auto=format&fit=crop&w=150&q=80',
            savedMotorbikeIds: [],
          );
        } else {
          // Bất kỳ email/pass nào khác cũng cho đăng nhập với thông tin chung để dễ test
          _currentUser = UserModel(
            uid: 'user_mock_${email.hashCode}',
            name: email.split('@').first,
            email: email,
            phoneNumber: '0999888777',
            avatarUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=150&q=80',
            savedMotorbikeIds: [],
          );
        }
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Đăng nhập nhanh bằng chế độ Mock
  void loginMock() {
    _currentUser = UserModel(
      uid: 'user_khach_123',
      name: 'Nguyễn Duy Khánh (Mock)',
      email: 'duykhanh@gmail.com',
      phoneNumber: '0987654321',
      avatarUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=150&q=80',
      savedMotorbikeIds: [],
    );
    _errorMessage = null;
    notifyListeners();
  }

  // Đăng ký
  Future<bool> register({
    required String name,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      if (isFirebaseAvailable) {
        _currentUser = await _authService.signUpWithEmailAndPassword(
          name: name,
          email: email,
          phoneNumber: phoneNumber,
          password: password,
        );
      } else {
        // Mock Register
        await Future.delayed(const Duration(milliseconds: 800));
        _currentUser = UserModel(
          uid: 'user_mock_${email.hashCode}',
          name: name,
          email: email,
          phoneNumber: phoneNumber,
          avatarUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=150&q=80',
          savedMotorbikeIds: [],
        );
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Đăng xuất
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      if (isFirebaseAvailable) {
        await _authService.signOut();
      }
      _currentUser = null;
    } catch (e) {
      debugPrint("Lỗi đăng xuất: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Lưu/Bỏ lưu xe máy yêu thích (Đồng bộ Firestore nếu dùng Firebase)
  Future<void> toggleSaveMotorbike(String motorbikeId) async {
    if (_currentUser == null) return;
    
    final currentSaved = List<String>.from(_currentUser!.savedMotorbikeIds);
    if (currentSaved.contains(motorbikeId)) {
      currentSaved.remove(motorbikeId);
    } else {
      currentSaved.add(motorbikeId);
    }
    
    _currentUser = _currentUser!.copyWith(savedMotorbikeIds: currentSaved);
    notifyListeners();

    if (isFirebaseAvailable) {
      try {
        await _authService.updateUserProfile(_currentUser!);
      } catch (e) {
        debugPrint("Lỗi đồng bộ danh sách xe đã lưu lên Firestore: $e");
      }
    }
  }

  // Cập nhật thông tin tài khoản người dùng
  Future<void> updateProfile(UserModel updatedUser) async {
    _currentUser = updatedUser;
    notifyListeners();

    if (isFirebaseAvailable) {
      try {
        await _authService.updateUserProfile(updatedUser);
      } catch (e) {
        debugPrint("Lỗi khi cập nhật profile lên Firestore: $e");
      }
    }
  }
}
