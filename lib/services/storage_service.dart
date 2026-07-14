import 'dart:io';
import 'dart:typed_data';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Upload ảnh từ File (Mobile/Desktop) lên Firebase Storage.
  /// [folder]: thư mục lưu trữ, ví dụ 'motorbikes' hoặc 'avatars'.
  /// [ownerId]: id của user/xe, dùng để đặt tên file tránh trùng lặp.
  /// Trả về download URL nếu thành công, null nếu thất bại.
  Future<String?> uploadImageFile({
    required File file,
    required String folder,
    required String ownerId,
  }) async {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_$ownerId.jpg';
      final ref = _storage.ref().child(folder).child(fileName);

      final uploadTask = await ref.putFile(file);
      final downloadUrl = await uploadTask.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      debugPrint("Lỗi khi upload ảnh (File): $e");
      return null;
    }
  }

  /// Upload ảnh từ bytes (dùng cho Web, nơi không có File thật).
  Future<String?> uploadImageBytes({
    required Uint8List bytes,
    required String folder,
    required String ownerId,
  }) async {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_$ownerId.jpg';
      final ref = _storage.ref().child(folder).child(fileName);

      final uploadTask = await ref.putData(
        bytes,
        SettableMetadata(contentType: 'image/jpeg'),
      );
      final downloadUrl = await uploadTask.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      debugPrint("Lỗi khi upload ảnh (Bytes): $e");
      return null;
    }
  }

  /// Upload nhiều ảnh cùng lúc (dùng cho danh sách imageUrls của MotorbikeModel).
  /// Trả về danh sách URL upload thành công (bỏ qua ảnh lỗi).
  Future<List<String>> uploadMultipleImageBytes({
    required List<Uint8List> imagesBytes,
    required String folder,
    required String ownerId,
  }) async {
    final List<String> urls = [];
    for (var i = 0; i < imagesBytes.length; i++) {
      final url = await uploadImageBytes(
        bytes: imagesBytes[i],
        folder: folder,
        ownerId: '${ownerId}_$i',
      );
      if (url != null) urls.add(url);
    }
    return urls;
  }

  /// Xóa 1 ảnh khỏi Storage dựa trên download URL đầy đủ.
  Future<bool> deleteImageByUrl(String downloadUrl) async {
    try {
      final ref = _storage.refFromURL(downloadUrl);
      await ref.delete();
      return true;
    } catch (e) {
      debugPrint("Lỗi khi xóa ảnh: $e");
      return false;
    }
  }
}