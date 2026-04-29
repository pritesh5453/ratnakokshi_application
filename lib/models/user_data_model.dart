/// Model class to store user form data
class UserData {
  final String id;
  final String name;
  final String mobile;
  final String address;
  final DateTime createdAt;

  UserData({
    required this.id,
    required this.name,
    required this.mobile,
    required this.address,
    required this.createdAt,
  });

  /// Create a copy of UserData with updated fields
  UserData copyWith({
    String? id,
    String? name,
    String? mobile,
    String? address,
    DateTime? createdAt,
  }) {
    return UserData(
      id: id ?? this.id,
      name: name ?? this.name,
      mobile: mobile ?? this.mobile,
      address: address ?? this.address,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
