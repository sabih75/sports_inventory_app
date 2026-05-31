import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sports_inventory_app/models/fine.dart';
import 'package:sports_inventory_app/repos/repos.dart';

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard>
    with SingleTickerProviderStateMixin {
  List<Fine> _studentFines = [];
  bool _loadingFines = true;
  String _userId = '';

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _loadStudentFines();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadStudentFines() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userId = prefs.getString('userId') ?? '';
    });
    if (_userId.isNotEmpty) {
      final allFines = await Repos.getAllFines();
      final fines = allFines
          .where((fine) => fine.studentId == _userId)
          .toList();
      setState(() {
        _studentFines = fines;
        _loadingFines = false;
      });
    }
  }

  Widget _buildFineCard(Fine fine) {
    return Card(
      color: Colors.white,
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(
          Icons.warning,
          color: fine.isPaid
              ? const Color(0xFF14ac5c)
              : Colors.redAccent, // mountain-meadow
        ),
        title: Text("Equipment ID: ${fine.equipmentId}"),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Amount: Rs. ${fine.amount}"),
            Text("Reason: ${fine.description}"),
            Text("Return ID: ${fine.returnId}"),
            Text(
              "Status: ${fine.isPaid ? "Paid" : "Unpaid"}",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: fine.isPaid ? const Color(0xFF14ac5c) : Colors.red,
              ),
            ),
          ],
        ),
        isThreeLine: true,
      ),
    );
  }

  Widget _buildMenuCard({
    required IconData icon,
    required String title,
    required String route,
    required Color color,
  }) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.pushNamed(context, route);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF8CD4AC), // vista-blue
      appBar: AppBar(
        backgroundColor: const Color(0xFF2ca4dc), // curious-blue
        title: const Text('Student Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.logout,
              color: Color(0xFFfbac45),
            ), // yellow-orange
            onPressed: () {
              Navigator.pushReplacementNamed(context, '/login_screen');
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Reload',
            onPressed: _loadStudentFines,
          ),
        ],
      ),
      body: SlideTransition(
        position: _slideAnimation,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildMenuCard(
                icon: Icons.list_alt,
                title: 'View Equipment',
                route: '/equipment_detail',
                color: const Color(0xFF44bc7c), // ocean-green
              ),
              _buildMenuCard(
                icon: Icons.build,
                title: 'Report Maintenance',
                route: '/report_maintenance',
                color: const Color(0xFF44bc7c),
              ),
              _buildMenuCard(
                icon: Icons.undo,
                title: 'Return Equipment',
                route: '/return_equipment',
                color: const Color(0xFF44bc7c),
              ),
              const SizedBox(height: 16),
              const Text(
                "Your Issued Fines:",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF24b46c), // jungle-green
                ),
              ),
              const SizedBox(height: 8),
              _loadingFines
                  ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 20),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : _studentFines.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: Text("No fines issued"),
                    )
                  : Column(
                      children: _studentFines.map(_buildFineCard).toList(),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
