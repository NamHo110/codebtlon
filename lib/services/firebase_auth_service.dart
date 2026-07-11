import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/user_model.dart';

class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Lấy thông tin User hiện tại từ Firebase Auth & Firestore
  Future<UserModel?> getCurrentUser() async {
    try {
      final User? firebaseUser = _auth.currentUser;
      if (firebaseUser == null) return null;

      final doc = await _firestore.collection('users').doc(firebaseUser.uid).get();
      if (doc.exists && doc.data() != null) {
        return UserModel.fromMap(doc.data()!);
      } else {
        // Nếu đã xác thực nhưng chưa có document trong Firestore (do lỗi đồng bộ trước đó)
        // Tạo mặc định một document trống
        final newUser = UserModel(
          uid: firebaseUser.uid,
          name: firebaseUser.displayName ?? firebaseUser.email?.split('@').first ?? 'Người dùng',
          email: firebaseUser.email ?? '',
          phoneNumber: firebaseUser.phoneNumber ?? '',
          avatarUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=150&q=80',
          savedMotorbikeIds: [],
        );
        await _firestore.collection('users').doc(firebaseUser.uid).set(newUser.toMap());
        return newUser;
      }
    } catch (e) {
      debugPrint("Lỗi khi lấy thông tin người dùng từ Firestore: $e");
      return null;
    }
  }

  // Đăng nhập bằng Email và Password
  Future<UserModel?> signInWithEmailAndPassword(String email, String password) async {
    try {
      final UserCredential credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      if (credential.user != null) {
        return await getCurrentUser();
      }
    } catch (e) {
      debugPrint("Lỗi đăng nhập Firebase Auth: $e");
      rethrow;
    }
    return null;
  }

  // Đăng ký tài khoản mới và lưu User Profile vào Firestore
  Future<UserModel?> signUpWithEmailAndPassword({
    required String name,
    required String email,
    required String phoneNumber,
    required String password,
  }) async {
    try {
      // 1. Tạo tài khoản trên Firebase Auth
      final UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final User? firebaseUser = credential.user;
      if (firebaseUser != null) {
        // Cập nhật thông tin cơ bản trên Auth Profile
        await firebaseUser.updateDisplayName(name);

        // 2. Tạo đối tượng UserModel
        final newUser = UserModel(
          uid: firebaseUser.uid,
          name: name,
          email: email,
          phoneNumber: phoneNumber,
          avatarUrl: 'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?auto=format&fit=crop&w=150&q=80',
          savedMotorbikeIds: [],
        );

        // 3. Lưu vào Firestore
        await _firestore.collection('users').doc(firebaseUser.uid).set(newUser.toMap());
        return newUser;
      }
    } catch (e) {
      debugPrint("Lỗi đăng ký Firebase Auth: $e");
      rethrow;
    }
    return null;
  }

  // Đăng xuất
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      debugPrint("Lỗi đăng xuất Firebase Auth: $e");
      rethrow;
    }
  }

  // Cập nhật thông tin người dùng trong Firestore
  Future<void> updateUserProfile(UserModel user) async {
    try {
      await _firestore.collection('users').doc(user.uid).set(user.toMap());
    } catch (e) {
      debugPrint("Lỗi khi cập nhật Profile người dùng: $e");
      rethrow;
    }
  }
}
