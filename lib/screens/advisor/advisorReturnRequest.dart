import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sports_inventory_app/models/request.dart';
import 'package:sports_inventory_app/models/returnEquipment.dart';
import 'package:sports_inventory_app/repos/repos.dart';

class AdvisorViewReturnsScreen extends StatefulWidget {
  const AdvisorViewReturnsScreen({super.key});

  @override
  State<AdvisorViewReturnsScreen> createState() =>
      _AdvisorViewReturnsScreenState();
}

class _AdvisorViewReturnsScreenState extends State<AdvisorViewReturnsScreen>
    with SingleTickerProviderStateMixin {
  List<ReturnEquipment> _returnList = [];
  List<Request> _requests = [];
  bool _isLoading = true;
  late AnimationController _controller;

  Future<void> setupFCMWeb() async {
    final messaging = FirebaseMessaging.instance;

    if (!kIsWeb) {
      await messaging.setAutoInitEnabled(true);
    }

    final settings = await messaging.requestPermission();

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      final token = await messaging.getToken(
        vapidKey:
            "BFf-Kp59zWZMFxTM2HTDjoGSQkA1Gm5EbILvqeCO_0QrJfqxqWgflQ0uQmnfzGcaHuuBcx13wjWabjwxYagKLBY",
      );
      print("✅ Token: $token");
    }

    FirebaseMessaging.onMessage.listen((message) {
      print("🔔 Foreground notification: ${message.notification?.title}");
    });
  }

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _loadData();
    setupFCMWeb();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final returns = await Repos.getReturnRequests();
    final requests = await Repos.getRequests();
    setState(() {
      _returnList = returns;
      _requests = requests;
      _isLoading = false;
    });
    _controller.forward();
  }

  Future<void> _updateReturnStatus(
    String id,
    String status,
    ReturnEquipment item,
  ) async {
    final success = await Repos.updateReturnStatus(id, status);
    if (success) {
      await Repos.deleteReturnRequest(
        item.id,
        item.equipmentId,
        item.studentId,
      );
      final matchingRequest = _requests.firstWhere(
        (req) =>
            req.equipmentId == item.equipmentId &&
            req.studentId == item.studentId,
        orElse: () => Request(
          id: '',
          studentId: '',
          equipmentId: '',
          equipmentName: '',
          status: '',
          timestamp: '',
        ),
      );

      if (matchingRequest.id.isNotEmpty) {
        await Repos.deleteRequest(matchingRequest.id);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Marked as $status and related request deleted'),
        ),
      );
      _loadData();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Failed to update status')));
    }
  }

  Future<void> _deleteReturnRequest(ReturnEquipment item) async {
    final success = await Repos.deleteReturnRequest(
      item.id,
      item.equipmentId,
      item.studentId,
    );
    if (success) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Return request deleted')));
      _loadData();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to delete return request')),
      );
    }
  }

  Future<void> _deleteRequest(String id) async {
    final success = await Repos.deleteRequest(id);
    if (success) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Request deleted')));
      _loadData();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Failed to delete request')));
    }
  }

  Widget _buildReturnCard(ReturnEquipment item, int index) {
    final animation =
        Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Interval(
              index / _returnList.length,
              1.0,
              curve: Curves.easeOut,
            ),
          ),
        );

    return SlideTransition(
      position: animation,
      child: Card(
        color: const Color(0xFFFAFAFA),
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Equipment ID: ${item.equipmentId}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text('Student ID: ${item.studentId}'),
              Text('Status: ${item.status}'),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: const Icon(Icons.check_circle, color: Colors.green),
                    tooltip: 'Accept',
                    onPressed: () =>
                        _updateReturnStatus(item.id, 'accepted', item),
                  ),
                  IconButton(
                    icon: const Icon(Icons.cancel, color: Colors.red),
                    tooltip: 'Reject',
                    onPressed: () =>
                        _updateReturnStatus(item.id, 'rejected', item),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.grey),
                    tooltip: 'Delete',
                    onPressed: () => _deleteReturnRequest(item),
                  ),
                  if (item.status == 'pending')
                    IconButton(
                      icon: const Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.orange,
                      ),
                      tooltip: 'Issue Fine',
                      onPressed: () {
                        Navigator.pushNamed(
                          context,
                          '/issueFine',
                          arguments: item,
                        );
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRequestCard(Request req, int index) {
    final animation =
        Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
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
        color: const Color(0xFFFFFFFF), // Pure white for contrast
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ListTile(
          title: Text('Equipment: ${req.equipmentName}'),
          subtitle: Text('Student: ${req.studentId} | Status: ${req.status}'),
          trailing: IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            tooltip: 'Delete Request',
            onPressed: () => _deleteRequest(req.id),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0FAFC), // New soft background
      appBar: AppBar(
        title: const Text('Return Equipment & Requests'),
        backgroundColor: const Color(0xFF2CA4DC), // Curious Blue
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reload',
            onPressed: _loadData,
          ),
        ],
      ),

      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF2CA4DC), Color(0xFF8CD4AC)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(12.0),
                      child: Text(
                        'Return Requests',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (_returnList.isEmpty)
                      const Center(child: Text('No return requests'))
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _returnList.length,
                        itemBuilder: (context, index) =>
                            _buildReturnCard(_returnList[index], index),
                      ),
                    const Padding(
                      padding: EdgeInsets.all(12.0),
                      child: Text(
                        'All Equipment Requests',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (_requests.isEmpty)
                      const Center(child: Text('No requests'))
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _requests.length,
                        itemBuilder: (context, index) =>
                            _buildRequestCard(_requests[index], index),
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}
