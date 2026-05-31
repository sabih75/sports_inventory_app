import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:sports_inventory_app/models/fine.dart';
import 'package:sports_inventory_app/models/maintenanceReports.dart';
import 'package:sports_inventory_app/models/returnEquipment.dart';
import '../models/user.dart';
import 'package:sports_inventory_app/models/request.dart';
import 'package:sports_inventory_app/models/equipment.dart';
import 'package:sports_inventory_app/models/message.dart';

class Repos {
  static final String baseUrl =
      'https://sports-database-91629-default-rtdb.firebaseio.com/';

  Future<bool> addRequest({
    required String studentId,
    required String equipmentId,
  }) async {
    final requestData = {
      'studentId': studentId,
      'equipmentId': equipmentId,
      'status': 'pending',
      'timestamp': DateTime.now().toIso8601String(),
    };

    final url = Uri.parse('$baseUrl/requests.json');

    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(requestData),
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  Future<List<User>> getUsers() async {
    final response = await http.get(Uri.parse('${baseUrl}users.json'));
    final Map<String, dynamic>? data = jsonDecode(response.body);

    if (data == null) return [];

    return data.entries.map((entry) {
      return User.fromJson(entry.value, entry.key);
    }).toList();
  }

  Future<String> getUserRole(String userId) async {
    final url = Uri.parse('$baseUrl/users/$userId.json');
    final res = await http.get(url);
    final data = jsonDecode(res.body);
    return data['role'] ?? '';
  }

  Future<bool> insertRequest(Request request) async {
    final url = Uri.parse('$baseUrl/requests.json');

    final response = await http.post(url, body: json.encode(request.toJson()));

    return response.statusCode == 200;
  }

  Future<void> deleteUser(String id) async {
    final url = Uri.parse('$baseUrl/users/$id.json');
    final response = await http.delete(url);
    if (response.statusCode != 200) {
      throw Exception('Failed to delete user');
    }
  }

  Future<void> submitToolRequest(Map<String, dynamic> requestData) async {
    final url = Uri.parse(
      'https://sports-database-91629-default-rtdb.firebaseio.com/requests.json',
    );
    final response = await http.post(url, body: json.encode(requestData));

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception("Failed to submit request: ${response.body}");
    }
  }

  static Future<bool> updateEquipment(Equipment equipment) async {
    final url = Uri.parse('${baseUrl}equipment/${equipment.id}.json');
    try {
      final response = await http.patch(
        url,
        body: jsonEncode({
          'name': equipment.name,
          'quantity': equipment.quantity,
          'category': equipment.category,
          'status': equipment.status,
        }),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Update error: $e');
      return false;
    }
  }

  Future<void> requestEquipments(String equipmentId, String studentId) async {
    final url = Uri.parse('$baseUrl/requests.json');

    final request = {
      'equipmentId': equipmentId,
      'studentId': studentId,
      'status': 'pending',
      'timestamp': DateTime.now().toIso8601String(),
    };

    await http.post(url, body: jsonEncode(request));
  }

  Future<List<AdminMessage>> fetchAdminMessages() async {
    final url = Uri.parse('$baseUrl/adminMessages.json');
    final response = await http.get(url);

    if (response.statusCode != 200) return [];

    final Map<String, dynamic>? data = jsonDecode(response.body);
    if (data == null) return [];

    return data.entries
        .map((entry) => AdminMessage.fromJson(entry.key, entry.value))
        .toList()
      ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
  }

  Future<void> sendAdminMessage(AdminMessage msg) async {
    final url = Uri.parse('$baseUrl/adminMessages.json');
    await http.post(url, body: jsonEncode(msg.toJson()));
  }

  static Future<void> insertUser(
    String uid,
    Map<String, dynamic> userData,
  ) async {
    final url = Uri.parse('$baseUrl/users/$uid.json');
    await http.put(url, body: json.encode(userData));
  }

  static Future<bool> insertUserCustom(
    String name,
    Map<String, dynamic> userData,
  ) async {
    final url = Uri.parse('$baseUrl/users/$name.json');
    try {
      final response = await http.put(
        url,
        body: json.encode(userData),
        headers: {'Content-Type': 'application/json'},
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error inserting custom user: $e');
      return false;
    }
  }

  static Future<bool> insertEquipment(Equipment equipment) async {
    final url = Uri.parse('$baseUrl/equipment.json');
    try {
      final response = await http.post(
        url,
        body: json.encode(equipment.toJson()),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error adding equipment: \$e');
      return false;
    }
  }

  static Future<List<Equipment>> getEquipmentList() async {
    final url = Uri.parse('$baseUrl/equipment.json');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>?;
        if (data == null) return [];

        return data.entries
            .map((e) => Equipment.fromJson(e.value, e.key))
            .toList();
      }
    } catch (e) {
      print('Error fetching equipment: \$e');
    }
    return [];
  }

  static Future<void> deleteEquipment(String id) async {
    final url = Uri.parse('${baseUrl}equipment/$id.json');
    try {
      final response = await http.delete(url);
      if (response.statusCode != 200) {
        throw Exception('Failed to delete equipment');
      }
    } catch (e) {
      print('Delete error: $e');
      rethrow;
    }
  }

  static Future<bool> insertEquipmentRequest(Request request) async {
    final url = Uri.parse('${baseUrl}requests.json');
    try {
      final response = await http.post(
        url,
        body: json.encode(request.toJson()),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error inserting request: $e');
      return false;
    }
  }

  // ✅ Fetch all pending requests
  static Future<List<Request>> fetchPendingRequests() async {
    final url = Uri.parse('${baseUrl}requests.json');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>?;
        if (data == null) return [];

        return data.entries
            .map((e) => Request.fromJson(e.value, e.key))
            .where((req) => req.status == 'pending')
            .toList();
      }
    } catch (e) {
      print('Error fetching requests: $e');
    }
    return [];
  }

  // ✅ Approve request (set status = 'approved')
  static Future<void> approveRequest(Request request) async {
    final url = Uri.parse('${baseUrl}requests/${request.id}.json');
    final updatedRequest = {
      'studentId': request.id,
      'equipmentId': request.equipmentId,
      'equipmentName': request.equipmentName,
      'status': 'approved',
      'timestamp': request.timestamp,
    };
    final equipUrl = '$baseUrl/equipment/${request.equipmentId}.json';
    final equipRes = await http.get(Uri.parse(equipUrl));
    if (equipRes.statusCode == 200) {
      final equipData = jsonDecode(equipRes.body);
      int qty = equipData['quantity'] ?? 0;

      // 3. Decrease and update
      if (qty > 0) {
        qty -= 1;
        await http.patch(
          Uri.parse(equipUrl),
          body: jsonEncode({'quantity': qty}),
        );
      }
    }

    try {
      final response = await http.patch(url, body: json.encode(updatedRequest));
      if (response.statusCode != 200) {
        throw Exception('Failed to approve request');
      }
    } catch (e) {
      print('Error approving request: $e');
      rethrow;
    }
  }

  static Future<List<Request>> getAllRequests() async {
    final url = Uri.parse('$baseUrl/requests.json');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>?;

      if (data == null) return [];

      return data.entries.map((entry) {
        final json = entry.value as Map<String, dynamic>;
        return Request.fromJson(json, entry.key);
      }).toList();
    } else {
      print('Error getting requests: ${response.body}');
      return [];
    }
  }

  static Future<bool> updateRequestStatus(
    String requestId,
    String newStatus,
    String equipmentId,
  ) async {
    // 1. Update request status
    final requestStatusUrl = Uri.parse(
      '$baseUrl/requests/$requestId/status.json',
    );
    final statusRes = await http.put(
      requestStatusUrl,
      body: jsonEncode(newStatus),
      headers: {'Content-Type': 'application/json'},
    );

    // 2. If allocated, reduce quantity
    if (newStatus == 'allocated') {
      final equipUrl = Uri.parse('$baseUrl/equipment/$equipmentId.json');
      final equipRes = await http.get(equipUrl);

      if (equipRes.statusCode == 200) {
        final equipData = jsonDecode(equipRes.body);
        int quantity = equipData['quantity'] ?? 0;

        if (quantity > 0) {
          quantity -= 1;

          // Determine new status
          String newEquipStatus = quantity == 0
              ? 'out of stock'
              : equipData['status'];

          // Update quantity AND status if needed
          await http.patch(
            equipUrl,
            body: jsonEncode({'quantity': quantity, 'status': newEquipStatus}),
          );
        }
      }
    }

    return statusRes.statusCode == 200;
  }

  static Future<void> submitReturnRequest(ReturnEquipment req) async {
    final url = Uri.parse('${baseUrl}returns.json');
    try {
      await http.post(url, body: json.encode(req.toJson()));
    } catch (e) {
      print('Error submitting return: $e');
    }
  }

  // Fetch all return requests
  static Future<List<ReturnEquipment>> getReturnRequests() async {
    final url = Uri.parse('${baseUrl}returns.json');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>?;
        if (data == null) return [];

        return data.entries
            .map((e) => ReturnEquipment.fromJson(e.value, e.key))
            .toList();
      }
    } catch (e) {
      print('Error fetching returns: $e');
    }
    return [];
  }

  static Future<bool> updateReturnStatus(String returnId, String status) async {
    final url = Uri.parse('${baseUrl}returns/$returnId.json');
    try {
      final response = await http.patch(
        url,
        body: json.encode({'status': status}),
      );
      if (response.statusCode == 200) {
        return true;
      } else {
        print(
          'Failed to update return status. Status code: ${response.statusCode}',
        );
        return false;
      }
    } catch (e) {
      print('Update return status error: $e');
      return false;
    }
  }

  static Future<bool> removeOneAllocatedRequest({
    required String studentId,
    required String equipmentId,
  }) async {
    final url = Uri.parse('$baseUrl/requests.json');

    try {
      final response = await http.get(url);
      if (response.statusCode != 200) return false;

      final data = jsonDecode(response.body);
      if (data == null) return false;

      String? targetId;

      // Find one allocated request matching student and equipment
      (data as Map<String, dynamic>).forEach((key, value) {
        if (value['studentId'] == studentId &&
            value['equipmentId'] == equipmentId &&
            value['status'] == 'allocated' &&
            targetId == null) {
          targetId = key;
        }
      });

      if (targetId != null) {
        final deleteUrl = Uri.parse('$baseUrl/requests/$targetId.json');
        final delResponse = await http.delete(deleteUrl);
        return delResponse.statusCode == 200;
      }

      return false;
    } catch (e) {
      print('Error deleting allocated request: $e');
      return false;
    }
  }

  static Future<String?> getUserName(String uid) async {
    final url = Uri.parse('${Repos.baseUrl}users/$uid.json');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['name'] as String?;
      }
    } catch (e) {
      print('Error fetching user name: $e');
    }
    return null;
  }

  static Future<bool> insertReturnRequest({
    required String studentId,
    required String equipmentId,
    required String status,
  }) async {
    final url = Uri.parse('$baseUrl/returns.json');
    final data = {
      'studentId': studentId,
      'equipmentId': equipmentId,
      'status': status,
      'timestamp': DateTime.now().toIso8601String(),
    };

    try {
      final response = await http.post(url, body: jsonEncode(data));
      return response.statusCode == 200;
    } catch (e) {
      print('Return request error: $e');
      return false;
    }
  }

  static Future<bool> removeAllocatedRequestAfterReturn(
    String studentId,
    String equipmentId,
  ) async {
    final url = Uri.parse('$baseUrl/requests.json');
    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>?;

        if (data == null) return false;

        // Find the first matching allocated request
        String? targetRequestId;
        data.forEach((key, value) {
          if (value['studentId'] == studentId &&
              value['equipmentId'] == equipmentId &&
              value['status'] == 'allocated') {
            targetRequestId = key;
          }
        });

        // Delete it from Firebase
        if (targetRequestId != null) {
          final deleteUrl = Uri.parse(
            '$baseUrl/requests/$targetRequestId.json',
          );
          final delResponse = await http.delete(deleteUrl);
          return delResponse.statusCode == 200;
        }
      }
    } catch (e) {
      print('Error removing allocated request: $e');
    }
    return false;
  }

  static Future<List<Request>> getAllocatedRequestsForStudent(
    String studentId,
  ) async {
    final url = Uri.parse('${baseUrl}requests.json');

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>?;

        if (data == null) return [];

        return data.entries
            .map((entry) => Request.fromJson(entry.value, entry.key))
            .where(
              (req) => req.status == 'allocated' && req.studentId == studentId,
            )
            .toList();
      }
    } catch (e) {
      print('Error fetching allocated requests: $e');
    }

    return [];
  }

  static Future<bool> deleteReturnRequest(
    String returnId,
    String equipmentId,
    String studentId,
  ) async {
    final returnUrl = Uri.parse('${baseUrl}returns/$returnId.json');
    final requestsUrl = Uri.parse('${baseUrl}requests/$equipmentId.json');

    try {
      // 1. Delete from /returns
      final returnRes = await http.delete(returnUrl);
      if (returnRes.statusCode != 200) {
        throw Exception('Failed to delete return entry');
      }

      // 2. Fetch all requests
      final requestsRes = await http.get(requestsUrl);
      if (requestsRes.statusCode != 200) {
        throw Exception('Failed to fetch requests');
      }

      final data = json.decode(requestsRes.body) as Map<String, dynamic>;

      // 3. Find and delete requests with matching equipmentId and studentId
      for (final entry in data.entries) {
        final reqId = entry.key;
        final req = entry.value;
        if (req['equipmentId'] == equipmentId &&
            req['studentId'] == studentId &&
            req['status'] == 'allocated') {
          final deleteReqUrl = Uri.parse('${baseUrl}requests/$reqId.json');
          await http.delete(deleteReqUrl);
        }
      }

      return true;
    } catch (e) {
      print('Error deleting return or linked request: $e');
      return false;
    }
  }

  static Future<List<Request>> getRequests() async {
    final url = Uri.parse('${baseUrl}requests.json');
    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Failed to load requests');
    }

    final Map<String, dynamic>? data = jsonDecode(response.body);

    if (data == null) return [];

    final List<Request> requests = [];

    data.forEach((key, value) {
      if (value is Map<String, dynamic>) {
        final request = Request.fromJson(value, key); // ✅ Pass both arguments
        requests.add(request);
      } else {
        print('⚠️ Skipped malformed request entry: key=$key, value=$value');
      }
    });

    return requests;
  }

  static Future<bool> deleteRequest(String id) async {
    final url = Uri.parse('${baseUrl}requests/$id.json');
    final response = await http.delete(url);
    return response.statusCode == 200;
  }

  static Future<bool> insertFine(Fine fine) async {
    final url = Uri.parse('${baseUrl}fines.json');
    try {
      final response = await http.post(url, body: jsonEncode(fine.toJson()));
      return response.statusCode == 200;
    } catch (e) {
      print('Insert fine error: $e');
      return false;
    }
  }

  // Add fine
  static Future<bool> issueFine(Fine fine) async {
    final url = Uri.parse('${baseUrl}fines.json');
    try {
      final response = await http.post(url, body: jsonEncode(fine.toJson()));
      return response.statusCode == 200;
    } catch (e) {
      print('Error issuing fine: $e');
      return false;
    }
  }

  // Get fines
  static Future<List<Fine>> getFines() async {
    final url = Uri.parse('${baseUrl}fines.json');
    try {
      final response = await http.get(url);
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return data.entries.map((e) => Fine.fromJson(e.value, e.key)).toList();
    } catch (e) {
      print('Error fetching fines: $e');
      return [];
    }
  }

  static Future<bool> deleteFine(String id) async {
    final url = Uri.parse('${baseUrl}fines/$id.json');
    try {
      final response = await http.delete(url);
      return response.statusCode == 200;
    } catch (e) {
      print('Delete fine error: $e');
      return false;
    }
  }

  static Future<List<Fine>> getAllFines() async {
    final url = Uri.parse('${baseUrl}fines.json');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = json.decode(response.body) as Map<String, dynamic>;
      return data.entries.map((e) => Fine.fromJson(e.value, e.key)).toList();
    }
    return [];
  }

  static Future<bool> updateFineStatus(String id, bool isPaid) async {
    final url = Uri.parse('${baseUrl}fines/$id.json');
    try {
      final response = await http.patch(
        url,
        body: jsonEncode({'isPaid': isPaid}),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error updating fine status: $e');
      return false;
    }
  }

  static Future<bool> markMaintenanceAsSeen(String id) async {
    try {
      final url = Uri.parse(
        'https://sports-database-91629-default-rtdb.firebaseio.com/maintenance_requests/$id.json',
      );

      final response = await http.patch(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'status': 'seen'}),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error marking maintenance as seen: $e');
      return false;
    }
  }

  static Future<List<MaintenanceReport>> getAllMaintenanceReports() async {
    try {
      final url = Uri.parse('${baseUrl}maintenance_requests.json');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data == null || data is! Map<String, dynamic>) {
          return [];
        }

        List<MaintenanceReport> reports = [];
        data.forEach((key, value) {
          reports.add(MaintenanceReport.fromJson(value, key));
        });

        return reports;
      } else {
        print(
          'Failed to fetch maintenance reports. Status: ${response.statusCode}',
        );
        return [];
      }
    } catch (e) {
      print('Error fetching maintenance reports: $e');
      return [];
    }
  }
}
