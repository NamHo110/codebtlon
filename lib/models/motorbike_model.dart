class MotorbikeModel {
  final String id;
  final String ownerId;
  final String name;
  final String description;
  final double pricePerDay;
  final String location;
  final List<String> imageUrls;
  final bool isAvailable;
  final String category; // Ví dụ: 'Xe ga', 'Xe số', 'Xe côn'
  final double rating;

  MotorbikeModel({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.description,
    required this.pricePerDay,
    required this.location,
    required this.imageUrls,
    required this.isAvailable,
    required this.category,
    this.rating = 5.0,
  });

  // Chuyển đối tượng thành Map để lưu trữ trên Firestore
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'ownerId': ownerId,
      'name': name,
      'description': description,
      'pricePerDay': pricePerDay,
      'location': location,
      'imageUrls': imageUrls,
      'isAvailable': isAvailable,
      'category': category,
      'rating': rating,
    };
  }

  // Khởi tạo đối tượng từ dữ liệu Map (tải từ Firestore)
  factory MotorbikeModel.fromMap(Map<String, dynamic> map) {
    return MotorbikeModel(
      id: map['id'] ?? '',
      ownerId: map['ownerId'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      pricePerDay: (map['pricePerDay'] as num?)?.toDouble() ?? 0.0,
      location: map['location'] ?? '',
      imageUrls: List<String>.from(map['imageUrls'] ?? []),
      isAvailable: map['isAvailable'] ?? true,
      category: map['category'] ?? 'Xe số',
      rating: (map['rating'] as num?)?.toDouble() ?? 5.0,
    );
  }
}
