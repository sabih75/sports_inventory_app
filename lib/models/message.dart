class AdminMessage {
  final String id;
  final String senderId;
  final String senderCampusId;
  final String message;
  final DateTime timestamp;

  AdminMessage({
    required this.id,
    required this.senderId,
    required this.senderCampusId,
    required this.message,
    required this.timestamp,
  });

  factory AdminMessage.fromJson(String id, Map<String, dynamic> json) {
    return AdminMessage(
      id: id,
      senderId: json['senderId'],
      senderCampusId: json['senderCampusId'],
      message: json['message'],
      timestamp: DateTime.parse(json['timestamp']),
    );
  }

  Map<String, dynamic> toJson() => {
    'senderId': senderId,
    'senderCampusId': senderCampusId,
    'message': message,
    'timestamp': timestamp.toIso8601String(),
  };
}
