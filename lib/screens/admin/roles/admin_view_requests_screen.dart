import 'package:flutter/material.dart';
import 'package:sports_inventory_app/models/request.dart';
import 'package:sports_inventory_app/repos/repos.dart';

class AdminRequestsScreen extends StatefulWidget {
  const AdminRequestsScreen({super.key});

  @override
  State<AdminRequestsScreen> createState() => _AdminRequestsScreenState();
}

class _AdminRequestsScreenState extends State<AdminRequestsScreen>
    with SingleTickerProviderStateMixin {
  List<Request> _requests = [];
  bool _isLoading = true;

  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _initAnimations();
    _fetchRequests();
  }

  void _initAnimations() {
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _fetchRequests() async {
    final requests = await Repos.getAllRequests();
    setState(() {
      _requests = requests;
      _isLoading = false;
    });
    _controller.forward();
  }

  Widget _buildRequestCard(Request request) {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: const Color(0xFF14AC5C), // Mountain Meadow
              child: const Icon(Icons.assignment, color: Colors.white),
            ),
            title: Text(
              '${request.studentId} requested ${request.equipmentName}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text('Status: ${request.status}'),
                Text('Time: ${request.timestamp}'),
              ],
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              // Navigate to detail/approval screen if needed
            },
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Equipment Requests'),
        backgroundColor: const Color(0xFF2CA4DC), // Curious Blue
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reload',
            onPressed: _fetchRequests,
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF2CA4DC),
              Color(0xFF8CD4AC),
            ], // Blue to Vista Blue
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _requests.isEmpty
            ? const Center(
                child: Text(
                  'No requests found.',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
              )
            : RefreshIndicator(
                onRefresh: _fetchRequests,
                child: ListView.builder(
                  itemCount: _requests.length,
                  itemBuilder: (context, index) =>
                      _buildRequestCard(_requests[index]),
                ),
              ),
      ),
    );
  }
}
