class Equipment {
  final String id;
  final String name;
  final String category; // formerly 'description'
  final int quantity;
  final String status; // e.g., "available", "maintenance", etc.

  Equipment({
    required this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.status,
  });

  factory Equipment.fromJson(Map<String, dynamic> json, String id) {
    return Equipment(
      id: id,
      name: json['name'] ?? '',
      category: json['category'] ?? '', // renamed
      quantity: json['quantity'] ?? 0,
      status: json['status'] ?? 'available',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'category': category, // renamed
      'quantity': quantity,
      'status': status,
    };
  }
}
