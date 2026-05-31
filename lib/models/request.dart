class Request {
  final String id;
  final String studentId;

  final String equipmentId;
  final String equipmentName;
  final String status;
  final String timestamp;

  Request({
    this.id = '',
    required this.studentId,
    required this.equipmentId,
    required this.equipmentName,
    required this.status,
    required this.timestamp,
  });

  factory Request.fromJson(Map<String, dynamic> json, String id) {
    return Request(
      id: id,
      studentId: json['studentName'] ?? '',
      equipmentId: json['equipmentId'] ?? '',
      equipmentName: json['equipmentName'] ?? '',
      status: json['status'] ?? '',
      timestamp: json['timestamp'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'studentName': studentId,
      'equipmentId': equipmentId,
      'equipmentName': equipmentName,
      'status': status,
      'timestamp': timestamp,
    };
  }
}
