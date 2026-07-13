import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/order_model.dart';

class OrderProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<OrderModel> _orders = [];
  bool _isLoading = false;
  int _selectedSubTabIndex = 0;

  List<OrderModel> get orders => _orders;
  bool get isLoading => _isLoading;
  int get selectedSubTabIndex => _selectedSubTabIndex;

  void setSelectedSubTabIndex(int index) {
    _selectedSubTabIndex = index;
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

  // Danh sách đơn đặt xe giả lập để test offline ban đầu
  final List<OrderModel> _mockOrders = [
    OrderModel(
      id: 'order_1',
      renterId: 'user_khach_123',
      lenderId: 'owner_101',
      motorbikeId: 'bike_1',
      motorbikeName: 'Honda Vision 2023',
      motorbikeImageUrl: 'https://images.unsplash.com/photo-1558981806-ec527fa84c39?auto=format&fit=crop&w=500&q=80',
      pricePerDay: 150000,
      startDate: DateTime.now().add(const Duration(days: 1)),
      endDate: DateTime.now().add(const Duration(days: 3)),
      totalPrice: 300000,
      status: 'pending',
      paymentMethod: 'Tiền mặt',
      createdAt: DateTime.now().subtract(const Duration(hours: 5)),
    ),
    OrderModel(
      id: 'order_2',
      renterId: 'another_user',
      lenderId: 'user_khach_123', // Đơn thuê xe khác đặt của xe user đang cho thuê
      motorbikeId: 'bike_3',
      motorbikeName: 'Honda Wave Alpha 110',
      motorbikeImageUrl: 'https://images.unsplash.com/photo-1599819811279-d5ad9cccf838?auto=format&fit=crop&w=500&q=80',
      pricePerDay: 90000,
      startDate: DateTime.now().add(const Duration(days: 2)),
      endDate: DateTime.now().add(const Duration(days: 4)),
      totalPrice: 180000,
      status: 'approved',
      paymentMethod: 'Tiền mặt',
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
    ),
  ];

  OrderProvider() {
    _orders = List.from(_mockOrders);
    fetchOrders();
  }

  // Lấy danh sách đơn đặt xe từ Firestore
  Future<void> fetchOrders() async {
    if (!isFirebaseAvailable) return;

    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _firestore.collection('orders').orderBy('createdAt', descending: true).get();
      if (snapshot.docs.isNotEmpty) {
        _orders = snapshot.docs.map((doc) {
          final data = doc.data();
          data['id'] = doc.id;
          return OrderModel.fromMap(data);
        }).toList();
      } else {
        // Tải đơn mẫu lên Firestore nếu database trống
        for (var order in _mockOrders) {
          await _firestore.collection('orders').doc(order.id).set(order.toMap());
        }
        _orders = List.from(_mockOrders);
      }
    } catch (e) {
      debugPrint("Lỗi nạp danh sách đơn thuê từ Firestore: $e. Sử dụng dữ liệu Mock.");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Tạo đơn đặt xe mới
  Future<bool> createOrder(OrderModel order) async {
    _isLoading = true;
    notifyListeners();

    try {
      if (isFirebaseAvailable) {
        final docRef = _firestore.collection('orders').doc();
        final orderWithId = OrderModel(
          id: docRef.id,
          renterId: order.renterId,
          lenderId: order.lenderId,
          motorbikeId: order.motorbikeId,
          motorbikeName: order.motorbikeName,
          motorbikeImageUrl: order.motorbikeImageUrl,
          pricePerDay: order.pricePerDay,
          startDate: order.startDate,
          endDate: order.endDate,
          totalPrice: order.totalPrice,
          status: order.status,
          paymentMethod: order.paymentMethod,
          createdAt: order.createdAt,
        );

        await docRef.set(orderWithId.toMap());
        _orders.insert(0, orderWithId);
      } else {
        // Mock save
        final mockId = 'order_mock_${DateTime.now().millisecondsSinceEpoch}';
        final mockOrder = OrderModel(
          id: mockId,
          renterId: order.renterId,
          lenderId: order.lenderId,
          motorbikeId: order.motorbikeId,
          motorbikeName: order.motorbikeName,
          motorbikeImageUrl: order.motorbikeImageUrl,
          pricePerDay: order.pricePerDay,
          startDate: order.startDate,
          endDate: order.endDate,
          totalPrice: order.totalPrice,
          status: order.status,
          paymentMethod: order.paymentMethod,
          createdAt: order.createdAt,
        );
        _orders.insert(0, mockOrder);
      }
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Lỗi khi đặt thuê xe: $e");
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Cập nhật trạng thái đơn đặt xe (Dành cho Chủ xe duyệt hoặc Khách hủy)
  Future<bool> updateOrderStatus(String orderId, String newStatus) async {
    try {
      final index = _orders.indexWhere((o) => o.id == orderId);
      if (index != -1) {
        final updatedOrder = OrderModel(
          id: _orders[index].id,
          renterId: _orders[index].renterId,
          lenderId: _orders[index].lenderId,
          motorbikeId: _orders[index].motorbikeId,
          motorbikeName: _orders[index].motorbikeName,
          motorbikeImageUrl: _orders[index].motorbikeImageUrl,
          pricePerDay: _orders[index].pricePerDay,
          startDate: _orders[index].startDate,
          endDate: _orders[index].endDate,
          totalPrice: _orders[index].totalPrice,
          status: newStatus,
          paymentMethod: _orders[index].paymentMethod,
          createdAt: _orders[index].createdAt,
        );
        
        _orders[index] = updatedOrder;
        notifyListeners();

        if (isFirebaseAvailable) {
          await _firestore.collection('orders').doc(orderId).update({'status': newStatus});
        }
        return true;
      }
    } catch (e) {
      debugPrint("Lỗi khi cập nhật trạng thái đơn hàng: $e");
    }
    return false;
  }
}
