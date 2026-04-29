class Diksharthi {
  final String id;
  String name;
  String sect;
  String pad;
  String status;

  Diksharthi({
    required this.id,
    required this.name,
    required this.sect,
    required this.pad,
    required this.status,
  });

  // Factory constructor to create from API response
  factory Diksharthi.fromMap(Map<String, dynamic> map) {
    return Diksharthi(
      id: map['id']?.toString() ?? '',
      name: map['sadhvi_sadhvi_name'] ?? map['name'] ?? '',
      sect: map['samudaay'] ?? map['sect'] ?? '',
      pad: map['pad'] ?? '',
      status: map['is_alive'] ?? map['status'] ?? '',
    );
  }

  // Method to convert to Map for API requests
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sadhvi_sadhvi_name': name,
      'samudaay': sect,
      'pad': pad,
      'is_alive': status,
    };
  }
}
