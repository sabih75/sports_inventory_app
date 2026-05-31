class MaintenanceReport {
  final String id;
  final String equipmentId;
  final String description;
  final String reportedBy;
  final String status;
  final String timestamp;

  MaintenanceReport({
    required this.id,
    required this.equipmentId,
    required this.description,
    required this.reportedBy,
    required this.status,
    required this.timestamp,
  });

  factory MaintenanceReport.fromJson(Map<String, dynamic> json, String id) {
    return MaintenanceReport(
      id: id,
      equipmentId: json['equipmentId'],
      description: json['description'],
      reportedBy: json['reportedBy'],
      status: json['status'],
      timestamp: json['timestamp'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'equipmentId': equipmentId,
      'description': description,
      'reportedBy': reportedBy,
      'status': status,
      'timestamp': timestamp,
    };
  }
}
