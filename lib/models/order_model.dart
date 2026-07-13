class OrderModel {
  final String id;
  final String renterId;
  final String lenderId;
  final String motorbikeId;
  final String motorbikeName;
  final String motorbikeImageUrl;
  final double pricePerDay;
  final DateTime startDate;
  final DateTime endDate;
  final double totalPrice;
  final String status; // 'pending', 'approved', 'completed', 'cancelled'
  final String paymentMethod; // 'Tiền mặt'
  final DateTime createdAt;

  OrderModel({
    required this.id,
    required this.renterId,
    required this.lenderId,
    required this.motorbikeId,
    required this.motorbikeName,
    required this.motorbikeImageUrl,
    required this.pricePerDay,
    required this.startDate,
    required this.endDate,
    required this.totalPrice,
    required this.status,
    this.paymentMethod = 'Tiền mặt',
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'renterId': renterId,
      'lenderId': lenderId,
      'motorbikeId': motorbikeId,
      'motorbikeName': motorbikeName,
      'motorbikeImageUrl': motorbikeImageUrl,
      'pricePerDay': pricePerDay,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate.toIso8601String(),
      'totalPrice': totalPrice,
      'status': status,
      'paymentMethod': paymentMethod,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      id: map['id'] ?? '',
      renterId: map['renterId'] ?? '',
      lenderId: map['lenderId'] ?? '',
      motorbikeId: map['motorbikeId'] ?? '',
      motorbikeName: map['motorbikeName'] ?? '',
      motorbikeImageUrl: map['motorbikeImageUrl'] ?? '',
      pricePerDay: (map['pricePerDay'] as num?)?.toDouble() ?? 0.0,
      startDate: DateTime.parse(map['startDate'] ?? DateTime.now().toIso8601String()),
      endDate: DateTime.parse(map['endDate'] ?? DateTime.now().toIso8601String()),
      totalPrice: (map['totalPrice'] as num?)?.toDouble() ?? 0.0,
      status: map['status'] ?? 'pending',
      paymentMethod: map['paymentMethod'] ?? 'Tiền mặt',
      createdAt: DateTime.parse(map['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}
