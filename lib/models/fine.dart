// 1. Update Fine model to include paid status

class Fine {
  final String id;
  final String studentId;
  final String equipmentId;
  final String returnId;
  final String description;
  final int amount;
  bool isPaid; // NEW FIELD

  Fine({
    required this.id,
    required this.studentId,
    required this.equipmentId,
    required this.returnId,
    required this.description,
    required this.amount,
    this.isPaid = false, // default to unpaid
  });

  factory Fine.fromJson(Map<String, dynamic> json, String id) {
    return Fine(
      id: id,
      studentId: json['studentId'],
      equipmentId: json['equipmentId'],
      returnId: json['returnId'],
      description: json['description'],
      amount: json['amount'],
      isPaid: json['isPaid'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'studentId': studentId,
      'equipmentId': equipmentId,
      'returnId': returnId,
      'description': description,
      'amount': amount,
      'isPaid': isPaid,
    };
  }
}
