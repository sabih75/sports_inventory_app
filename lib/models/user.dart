class User {
  final String id;
  final String name;
  final String password;
  final String role;
  final String campusId;

  User({
    required this.id,
    required this.name,
    required this.password,
    required this.role,
    required this.campusId,
  });

  factory User.fromJson(Map<String, dynamic> json, String id) {
    return User(
      id: id,
      name: json['name'] ?? '',
      password: json['password'] ?? '',
      role: json['role'] ?? 'student',
      campusId: json['campusId'] ?? 'dubaiplaza',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'password': password,
      'role': role,
      'campusId': campusId,
    };
  }
}
