import 'package:flutter/material.dart';
import 'package:sports_inventory_app/models/request.dart';
import 'package:sports_inventory_app/repos/repos.dart';

class AdvisorApproveRequestsScreen extends StatefulWidget {
  const AdvisorApproveRequestsScreen({super.key});

  @override
  State<AdvisorApproveRequestsScreen> createState() =>
      _AdvisorApproveRequestsScreenState();
}

class _AdvisorApproveRequestsScreenState
    extends State<AdvisorApproveRequestsScreen>
    with SingleTickerProviderStateMixin {
  List<Request> _requests = [];
  bool _isLoading = true;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _loadRequests();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadRequests() async {
    setState(() => _isLoading = true);
    final allRequests = await Repos.getAllRequests();
    setState(() {
      _requests = allRequests.where((r) => r.status == 'pending').toList();
      _isLoading = false;
    });
    _controller.forward(from: 0);
  }

  Future<void> _updateStatus(
    String id,
    String newStatus,
    String equipmentId,
  ) async {
    final success = await Repos.updateRequestStatus(id, newStatus, equipmentId);
    if (success) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Request $newStatus')));
      _loadRequests();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to update request.')),
      );
    }
  }

  Widget _buildAnimatedCard(Request request, int index) {
    final animation =
        Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Interval(
              index / _requests.length,
              1.0,
              curve: Curves.easeOut,
            ),
          ),
        );

    return SlideTransition(
      position: animation,
      child: Card(
        color: const Color(0xFFFFFFFF),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        elevation: 3,
        child: ListTile(
          leading: const Icon(Icons.assignment, color: Color(0xFF2CA4DC)),
          title: Text(
            '${request.studentId} requested ${request.equipmentName}',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          subtitle: Text('Time: ${request.timestamp}'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: const Icon(Icons.check_circle, color: Colors.green),
                onPressed: () =>
                    _updateStatus(request.id, 'allocated', request.equipmentId),
              ),
              IconButton(
                icon: const Icon(Icons.cancel, color: Colors.red),
                onPressed: () =>
                    _updateStatus(request.id, 'rejected', request.equipmentId),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FAFC),
      appBar: AppBar(
        title: const Text('Approve Equipment Requests'),
        backgroundColor: const Color(0xFF2CA4DC),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reload',
            onPressed: _loadRequests,
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF2CA4DC), Color(0xFF8CD4AC)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _requests.isEmpty
            ? const Center(child: Text('No pending requests.'))
            : ListView.builder(
                itemCount: _requests.length,
                itemBuilder: (context, index) =>
                    _buildAnimatedCard(_requests[index], index),
              ),
      ),
    );
  }
}
