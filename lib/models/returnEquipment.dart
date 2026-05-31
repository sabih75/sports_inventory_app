class ReturnEquipment {
  final String id;
  final String equipmentId;
  final String studentId;
  final String status; // e.g., 'ok', 'damaged'
  final String timestamp;

  ReturnEquipment({
    this.id = '',
    required this.equipmentId,
    required this.studentId,
    required this.status,
    required this.timestamp,
  });

  factory ReturnEquipment.fromJson(Map<String, dynamic> json, String id) {
    return ReturnEquipment(
      id: id,
      equipmentId: json['equipmentId'] ?? '',
      studentId: json['studentId'] ?? '',
      status: json['status'] ?? '',
      timestamp: json['timestamp'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'equipmentId': equipmentId,
      'studentId': studentId,
      'status': status,
      'timestamp': timestamp,
    };
  }
}
