class UserModel {
  final String uid;
  final String name;
  final String email;
  final String phoneNumber;
  final String avatarUrl;
  final List<String> savedMotorbikeIds;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phoneNumber,
    required this.avatarUrl,
    required this.savedMotorbikeIds,
  });

  // Đóng gói chuyển đổi đối tượng thành Map để lưu trữ trên Firestore
  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'phoneNumber': phoneNumber,
      'avatarUrl': avatarUrl,
      'savedMotorbikeIds': savedMotorbikeIds,
    };
  }

  // Khởi tạo đối tượng từ dữ liệu Map (tải từ Firestore)
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      avatarUrl: map['avatarUrl'] ?? '',
      savedMotorbikeIds: List<String>.from(map['savedMotorbikeIds'] ?? []),
    );
  }

  // Sao chép đối tượng với một số thay đổi (immutable update)
  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? phoneNumber,
    String? avatarUrl,
    List<String>? savedMotorbikeIds,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      savedMotorbikeIds: savedMotorbikeIds ?? this.savedMotorbikeIds,
    );
  }
}
