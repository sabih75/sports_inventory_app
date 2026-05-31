import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sports_inventory_app/models/maintenanceReports.dart';

class StudentReportMaintenanceScreen extends StatefulWidget {
  const StudentReportMaintenanceScreen({super.key});

  @override
  State<StudentReportMaintenanceScreen> createState() =>
      _StudentReportMaintenanceScreenState();
}

class _StudentReportMaintenanceScreenState
    extends State<StudentReportMaintenanceScreen>
    with SingleTickerProviderStateMixin {
  final _equipmentIdController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isSubmitting = false;
  String _userId = '';
  String _campusId = '';
  List<MaintenanceReport> _userReports = [];
  bool _isLoadingReports = false;

  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _initAnimation();
    _loadUserInfo();
  }

  void _initAnimation() {
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    _controller.forward();
  }

  Future<void> _loadUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    _userId = prefs.getString('userId') ?? '';
    _campusId = prefs.getString('campusId') ?? '';
    await _fetchUserReports();
  }

  Future<void> _fetchUserReports() async {
    setState(() => _isLoadingReports = true);
    final url = Uri.parse(
      'https://sports-database-91629-default-rtdb.firebaseio.com/maintenance_requests.json',
    );
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data != null && data is Map<String, dynamic>) {
        final List<MaintenanceReport> reports = [];
        data.forEach((key, value) {
          if (value['reportedBy'] == _userId) {
            reports.add(MaintenanceReport.fromJson(value, key));
          }
        });
        setState(() {
          _userReports = reports.reversed.toList();
        });
      }
    }
    setState(() => _isLoadingReports = false);
  }

  Future<void> _submitMaintenanceRequest() async {
    final equipmentId = _equipmentIdController.text.trim();
    final description = _descriptionController.text.trim();

    if (equipmentId.isEmpty || description.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("All fields are required")));
      return;
    }

    final report = MaintenanceReport(
      id: '',
      equipmentId: equipmentId,
      description: description,
      reportedBy: _userId,
      status: 'open',
      timestamp: DateTime.now().toIso8601String(),
    );

    setState(() => _isSubmitting = true);

    try {
      final url = Uri.parse(
        'https://sports-database-91629-default-rtdb.firebaseio.com/maintenance_requests.json',
      );
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: json.encode(report.toJson()),
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Request submitted successfully")),
        );
        _equipmentIdController.clear();
        _descriptionController.clear();
        await _fetchUserReports();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to submit request")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("An error occurred")));
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  Widget _buildReportCard(MaintenanceReport report) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: Icon(
          report.status == 'seen' ? Icons.visibility : Icons.visibility_off,
          color: report.status == 'seen'
              ? const Color(0xFF14AC5C)
              : const Color(0xFFFBAC45),
        ),
        title: Text("Equipment: ${report.equipmentId}"),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Issue: ${report.description}"),
            Text("Status: ${report.status.toUpperCase()}"),
            Text("Time: ${report.timestamp}"),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _equipmentIdController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Report Maintenance"),
        backgroundColor: const Color(0xFF2CA4DC), // curious-blue
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadUserInfo),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF2CA4DC), // curious-blue
              Color(0xFF8CD4AC), // vista-blue
              Color(0xFF24B46C), // jungle-green
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SlideTransition(
          position: _slideAnimation,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  TextField(
                    controller: _equipmentIdController,
                    decoration: const InputDecoration(
                      labelText: "Equipment ID",
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _descriptionController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: "Issue Description",
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.send),
                      label: _isSubmitting
                          ? const CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            )
                          : const Text("Submit Request"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(
                          0xFF14AC5C,
                        ), // mountain-meadow
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _isSubmitting
                          ? null
                          : _submitMaintenanceRequest,
                    ),
                  ),
                  const SizedBox(height: 30),
                  const Divider(color: Colors.white),
                  const SizedBox(height: 10),
                  const Text(
                    "Your Submitted Reports",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _isLoadingReports
                      ? const Padding(
                          padding: EdgeInsets.all(20),
                          child: CircularProgressIndicator(color: Colors.white),
                        )
                      : _userReports.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(12),
                          child: Text(
                            "No reports submitted yet.",
                            style: TextStyle(color: Colors.white),
                          ),
                        )
                      : ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _userReports.length,
                          itemBuilder: (context, index) =>
                              _buildReportCard(_userReports[index]),
                        ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
