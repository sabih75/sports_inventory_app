import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  static final _db = FirebaseFirestore.instance;

  // Create a new user with role, campus, and status = pending
  static Future<void> createUser({
    required String uid,
    required String name,
    required String email,
    required String aridNumber,
    required String role,
    required String campusId,
  }) async {
    await _db.collection('users').doc(uid).set({
      'name': name,
      'email': email,
      'arid_number': aridNumber,
      'role': role,
      'status': 'pending', // will be accepted/rejected by admin
      'campus_id': campusId,
      'created_at': FieldValue.serverTimestamp(),
    });
  }

  // Get user role
  static Future<String?> getUserRole(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    final data = doc.data();
    return doc.exists && data != null ? data['role'] as String? : null;
  }

  // Get user status
  static Future<String?> getUserStatus(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    final data = doc.data();
    return doc.exists && data != null ? data['status'] as String? : null;
  }

  // Get users for a campus with a specific role (e.g., all students or advisors)
  static Future<List<Map<String, dynamic>>> getCampusUsers(
    String campusId,
    String role,
  ) async {
    final query = await _db
        .collection('users')
        .where('campus_id', isEqualTo: campusId)
        .where('role', isEqualTo: role)
        .where('status', isEqualTo: 'accepted')
        .get();

    return query.docs.map((doc) => doc.data()).toList();
  }

  // Update user approval status
  static Future<void> updateUserStatus(String uid, String status) async {
    await _db.collection('users').doc(uid).update({'status': status});
  }
}
