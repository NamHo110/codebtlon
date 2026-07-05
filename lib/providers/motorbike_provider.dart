import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/motorbike_model.dart';

class MotorbikeProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  List<MotorbikeModel> _motorbikes = [];
  bool _isLoading = false;

  List<MotorbikeModel> get motorbikes => _motorbikes;
  bool get isLoading => _isLoading;

  // Dữ liệu xe giả lập phong phú để giao diện hiển thị thật đẹp mắt ngay lập tức
  final List<MotorbikeModel> _mockMotorbikes = [
    MotorbikeModel(
      id: 'bike_1',
      ownerId: 'owner_101',
      name: 'Honda Vision 2023',
      description: 'Xe tay ga Vision đời mới, chạy êm ái, tiết kiệm xăng. Thích hợp đi trong nội thành TP.HCM. Bảo dưỡng định kỳ đầy đủ.',
      pricePerDay: 150000,
      location: 'Quận 1, TP. Hồ Chí Minh',
      imageUrls: ['https://images.unsplash.com/photo-1558981806-ec527fa84c39?auto=format&fit=crop&w=500&q=80'],
      isAvailable: true,
      category: 'Xe ga',
      rating: 4.8,
    ),
    MotorbikeModel(
      id: 'bike_2',
      ownerId: 'owner_102',
      name: 'Yamaha Exciter 150',
      description: 'Xe côn tay mạnh mẽ, máy bốc, phù hợp cho đi phượt hoặc các bạn trẻ cá tính. Có sẵn giá đỡ điện thoại và mũ bảo hiểm.',
      pricePerDay: 200000,
      location: 'Quận Bình Thạnh, TP. Hồ Chí Minh',
      imageUrls: ['https://images.unsplash.com/photo-1568772585407-9361f9bf3a87?auto=format&fit=crop&w=500&q=80'],
      isAvailable: true,
      category: 'Xe côn',
      rating: 4.9,
    ),
    MotorbikeModel(
      id: 'bike_3',
      ownerId: 'owner_103',
      name: 'Honda Wave Alpha 110',
      description: 'Xe số quốc dân cực bền bỉ, tiết kiệm nhiên liệu tối đa, di chuyển linh hoạt trên mọi cung đường nhỏ hẹp.',
      pricePerDay: 90000,
      location: 'Quận 3, TP. Hồ Chí Minh',
      imageUrls: ['https://images.unsplash.com/photo-1599819811279-d5ad9cccf838?auto=format&fit=crop&w=500&q=80'],
      isAvailable: true,
      category: 'Xe số',
      rating: 4.5,
    ),
    MotorbikeModel(
      id: 'bike_4',
      ownerId: 'owner_104',
      name: 'Vespa Sprint ABS 125',
      description: 'Xe tay ga Vespa Sprint sang trọng, lịch lãm. Xe mới cứng, màu sơn trắng xám bóng bẩy. Thích hợp đi tiệc, dạo phố.',
      pricePerDay: 300000,
      location: 'Quận 7, TP. Hồ Chí Minh',
      imageUrls: ['https://images.unsplash.com/photo-1449426468159-d96dbf08f19f?auto=format&fit=crop&w=500&q=80'],
      isAvailable: true,
      category: 'Xe ga',
      rating: 5.0,
    ),
    MotorbikeModel(
      id: 'bike_5',
      ownerId: 'owner_105',
      name: 'Yamaha Janus 2022',
      description: 'Yamaha Janus nhỏ gọn, thích hợp cho các bạn nữ. Xe chạy nhẹ nhàng, cốp rộng để đồ thoải mái.',
      pricePerDay: 120000,
      location: 'Quận Thủ Đức, TP. Hồ Chí Minh',
      imageUrls: ['https://images.unsplash.com/photo-1558981403-c5f9899a28bc?auto=format&fit=crop&w=500&q=80'],
      isAvailable: true,
      category: 'Xe ga',
      rating: 4.6,
    ),
  ];

  MotorbikeProvider() {
    // Khởi tạo danh sách xe bằng dữ liệu mock trước
    _motorbikes = List.from(_mockMotorbikes);
    // Sau đó gọi lấy dữ liệu từ Firebase
    fetchMotorbikes();
  }

  // Tải danh sách xe máy từ Firebase Firestore
  Future<void> fetchMotorbikes() async {
    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _firestore
          .collection('motorbikes')
          .where('isAvailable', isEqualTo: true)
          .get();
      
      if (snapshot.docs.isNotEmpty) {
        _motorbikes = snapshot.docs.map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          return MotorbikeModel.fromMap(data);
        }).toList();
        debugPrint("Tải danh sách xe từ Firestore thành công!");
      } else {
        // TỰ ĐỘNG ĐẨY DỮ LIỆU LÊN FIRESTORE NẾU DATABASE TRỐNG
        debugPrint("Firestore trống. Bắt đầu tự động tải dữ liệu xe mẫu lên Firebase...");
        for (var bike in _mockMotorbikes) {
          await _firestore.collection('motorbikes').doc(bike.id).set(bike.toMap());
        }
        _motorbikes = List.from(_mockMotorbikes);
        debugPrint("Đã tự động tải dữ liệu xe mẫu lên Firebase thành công!");
      }
    } catch (e) {
      // Khi không có kết nối internet hoặc chưa thiết lập xong Firebase, dùng dữ liệu mẫu
      debugPrint("Không kết nối được Firestore. Sử dụng dữ liệu Mock thay thế. Chi tiết: $e");
      _motorbikes = List.from(_mockMotorbikes);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Đăng tải xe máy mới lên Firestore
  Future<bool> addMotorbike(MotorbikeModel bike) async {
    try {
      final docRef = _firestore.collection('motorbikes').doc();
      final bikeWithId = MotorbikeModel(
        id: docRef.id,
        ownerId: bike.ownerId,
        name: bike.name,
        description: bike.description,
        pricePerDay: bike.pricePerDay,
        location: bike.location,
        imageUrls: bike.imageUrls,
        isAvailable: bike.isAvailable,
        category: bike.category,
        rating: bike.rating,
      );
      
      await docRef.set(bikeWithId.toMap());
      _motorbikes.insert(0, bikeWithId); // Đưa lên đầu danh sách hiển thị
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Lỗi khi tải dữ liệu đăng lên Firestore, lưu tạm cục bộ: $e");
      // Fallback lưu tạm vào bộ nhớ nếu offline
      _motorbikes.insert(0, bike);
      notifyListeners();
      return true;
    }
  }
}
