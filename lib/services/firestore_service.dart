import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Lấy toàn bộ document trong 1 collection, có thể lọc bằng [queryBuilder].
  /// [fromMap] chuyển Map dữ liệu (kèm 'id' đã gán) thành object model tương ứng.
  Future<List<T>> getCollection<T>({
    required String collection,
    required T Function(Map<String, dynamic> data) fromMap,
    Query<Map<String, dynamic>> Function(CollectionReference<Map<String, dynamic>> ref)? queryBuilder,
  }) async {
    try {
      Query<Map<String, dynamic>> ref = _firestore.collection(collection);
      if (queryBuilder != null) {
        ref = queryBuilder(_firestore.collection(collection));
      }
      final snapshot = await ref.get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return fromMap(data);
      }).toList();
    } catch (e) {
      debugPrint("Lỗi khi lấy dữ liệu collection '$collection': $e");
      return [];
    }
  }

  /// Lấy 1 document cụ thể theo id.
  Future<T?> getDocument<T>({
    required String collection,
    required String docId,
    required T Function(Map<String, dynamic> data) fromMap,
  }) async {
    try {
      final doc = await _firestore.collection(collection).doc(docId).get();
      if (!doc.exists || doc.data() == null) return null;
      final data = doc.data()!;
      data['id'] = doc.id;
      return fromMap(data);
    } catch (e) {
      debugPrint("Lỗi khi lấy document '$docId' trong '$collection': $e");
      return null;
    }
  }

  /// Tạo document mới với id tự sinh, trả về id vừa tạo hoặc null nếu lỗi.
  Future<String?> addDocument({
    required String collection,
    required Map<String, dynamic> data,
  }) async {
    try {
      final docRef = _firestore.collection(collection).doc();
      data['id'] = docRef.id;
      await docRef.set(data);
      return docRef.id;
    } catch (e) {
      debugPrint("Lỗi khi thêm document vào '$collection': $e");
      return null;
    }
  }

  /// Ghi đè toàn bộ document với id chỉ định (tạo mới nếu chưa tồn tại).
  Future<bool> setDocument({
    required String collection,
    required String docId,
    required Map<String, dynamic> data,
  }) async {
    try {
      await _firestore.collection(collection).doc(docId).set(data);
      return true;
    } catch (e) {
      debugPrint("Lỗi khi ghi document '$docId' vào '$collection': $e");
      return false;
    }
  }

  /// Cập nhật 1 phần dữ liệu của document đã tồn tại.
  Future<bool> updateDocument({
    required String collection,
    required String docId,
    required Map<String, dynamic> data,
  }) async {
    try {
      await _firestore.collection(collection).doc(docId).update(data);
      return true;
    } catch (e) {
      debugPrint("Lỗi khi cập nhật document '$docId' trong '$collection': $e");
      return false;
    }
  }

  /// Xóa 1 document.
  Future<bool> deleteDocument({
    required String collection,
    required String docId,
  }) async {
    try {
      await _firestore.collection(collection).doc(docId).delete();
      return true;
    } catch (e) {
      debugPrint("Lỗi khi xóa document '$docId' trong '$collection': $e");
      return false;
    }
  }

  /// Ghi nhiều document cùng lúc bằng batch (dùng khi seed dữ liệu mẫu).
  Future<bool> batchSet({
    required String collection,
    required Map<String, Map<String, dynamic>> docsData, // key: docId, value: data
  }) async {
    try {
      final batch = _firestore.batch();
      docsData.forEach((docId, data) {
        batch.set(_firestore.collection(collection).doc(docId), data);
      });
      await batch.commit();
      return true;
    } catch (e) {
      debugPrint("Lỗi khi batch set vào '$collection': $e");
      return false;
    }
  }
}

//file này viết ra để sẵn sàng dùng, nhưng các Provider hiện tại (MotorbikeProvider, OrderProvider)
// chưa được sửa để dùng nó — chúng vẫn đang gọi FirebaseFirestore.instance trực tiếp.
// Việc refactor lại toàn bộ Provider để dùng FirestoreService là thay đổi lớn hơn,
// có rủi ro phá vỡ code đang chạy tốt.