import 'package:flutter/material.dart';

class AdvisorDashboard extends StatefulWidget {
  const AdvisorDashboard({super.key});

  @override
  State<AdvisorDashboard> createState() => _AdvisorDashboardState();
}

class _AdvisorDashboardState extends State<AdvisorDashboard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  void _logout() {
    Navigator.pushReplacementNamed(context, '/login_screen');
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF8CD4AC), // vista-blue
      appBar: AppBar(
        title: const Text('Advisor Dashboard'),
        backgroundColor: const Color(0xFF2CA4DC), // curious-blue
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _logout,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SlideTransition(
          position: _slideAnimation,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              children: [
                _buildDashboardCard(
                  title: 'View Pending Requests',
                  icon: Icons.assignment,
                  color: const Color(0xFF14AC5C), // mountain-meadow
                  route: '/advisorApproveRequests',
                ),
                _buildDashboardCard(
                  title: 'Return Requests',
                  icon: Icons.assignment_return,
                  color: const Color(0xFF04A454), // green-haze
                  route: '/advisor_view_returns',
                ),
                _buildDashboardCard(
                  title: 'Fines Details',
                  icon: Icons.warning,
                  color: const Color(0xFFFBAC45), // yellow-orange
                  route: '/finesDetails',
                ),
                _buildDashboardCard(
                  title: 'Maintenance Requests',
                  icon: Icons.build,
                  color: const Color(0xFF66CD99), // emerald
                  route: '/advisor_maintenance',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDashboardCard({
    required String title,
    required IconData icon,
    required Color color,
    required String route,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10),
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, size: 28, color: color),
        ),
        title: Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.pushNamed(context, route);
        },
      ),
    );
  }
}
