import 'package:flutter/material.dart';
import 'package:sports_inventory_app/models/maintenanceReports.dart';
import 'package:sports_inventory_app/repos/repos.dart';

class AdvisorMaintenanceScreen extends StatefulWidget {
  const AdvisorMaintenanceScreen({super.key});

  @override
  State<AdvisorMaintenanceScreen> createState() =>
      _AdvisorMaintenanceScreenState();
}

class _AdvisorMaintenanceScreenState extends State<AdvisorMaintenanceScreen>
    with SingleTickerProviderStateMixin {
  List<MaintenanceReport> _reports = [];
  bool _isLoading = true;

  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _initAnimation();
    _loadReports();
  }

  void _initAnimation() {
    _controller = AnimationController(
      duration: const Duration(milliseconds: 700),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
  }

  Future<void> _loadReports() async {
    final list = await Repos.getAllMaintenanceReports();
    setState(() {
      _reports = list;
      _isLoading = false;
    });
  }

  Future<void> _markAsSeen(String id) async {
    final success = await Repos.markMaintenanceAsSeen(id);
    if (success) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Marked as seen')));
      _loadReports();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Failed to update status')));
    }
  }

  Widget _buildCard(MaintenanceReport report) {
    return Card(
      elevation: 5,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Equipment ID: ${report.equipmentId}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 6),
            Text('Description: ${report.description}'),
            Text('Reported By: ${report.reportedBy}'),
            Text('Timestamp: ${report.timestamp}'),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Status: ${report.status.toUpperCase()}',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: report.status == 'seen'
                        ? const Color(0xFF14AC5C) // mountain-meadow
                        : const Color(0xFFFBAC45), // yellow-orange
                  ),
                ),
                if (report.status != 'seen')
                  ElevatedButton.icon(
                    icon: const Icon(Icons.visibility),
                    label: const Text('Mark as Seen'),
                    onPressed: () => _markAsSeen(report.id),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2CA4DC), // curious-blue
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Maintenance Requests"),
        backgroundColor: const Color(0xFF2CA4DC), // curious-blue
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reload',
            onPressed: _loadReports,
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF2CA4DC), // curious-blue
              Color(0xFF8CD4AC), // vista-blue
              Color(0xFF14AC5C), // mountain-meadow
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _reports.isEmpty
            ? const Center(
                child: Text(
                  "No maintenance requests found",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              )
            : SlideTransition(
                position: _slideAnimation,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: RefreshIndicator(
                    onRefresh: _loadReports,
                    child: ListView.builder(
                      padding: const EdgeInsets.only(top: 10, bottom: 20),
                      itemCount: _reports.length,
                      itemBuilder: (context, index) =>
                          _buildCard(_reports[index]),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
