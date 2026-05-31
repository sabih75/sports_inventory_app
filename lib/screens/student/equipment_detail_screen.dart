import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sports_inventory_app/models/equipment.dart';
import 'package:sports_inventory_app/models/request.dart';
import 'package:sports_inventory_app/repos/repos.dart';

class StudentViewEquipmentScreen extends StatefulWidget {
  const StudentViewEquipmentScreen({super.key});

  @override
  State<StudentViewEquipmentScreen> createState() =>
      _StudentViewEquipmentScreenState();
}

class _StudentViewEquipmentScreenState extends State<StudentViewEquipmentScreen>
    with SingleTickerProviderStateMixin {
  List<Equipment> _equipmentList = [];
  bool _isLoading = true;
  String? _studentName;
  String _userId = '';

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _loadData();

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

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userId = prefs.getString('userId') ?? '';
    });

    _studentName = _userId;
    _equipmentList = await Repos.getEquipmentList();

    setState(() => _isLoading = false);
  }

  void _requestEquipment(Equipment eq) async {
    if (_studentName == null) return;

    final request = Request(
      id: '',
      studentId: _userId,
      equipmentId: eq.id,
      equipmentName: eq.name,
      status: 'pending',
      timestamp: DateTime.now().toIso8601String(),
    );

    final success = await Repos.insertEquipmentRequest(request);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? 'Request submitted' : 'Failed to submit request',
        ),
        backgroundColor: success ? const Color(0xFF14ac5c) : Colors.red,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF8cd4ac), // vista-blue
      appBar: AppBar(
        backgroundColor: const Color(0xFF2ca4dc), // curious-blue
        title: const Text('Available Equipment'),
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
          : SlideTransition(
              position: _slideAnimation,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _equipmentList.length,
                  itemBuilder: (context, index) {
                    final eq = _equipmentList[index];
                    final bool outOfStock =
                        eq.quantity < 1 || eq.status == 'out of stock';

                    return Card(
                      elevation: 5,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        title: Text(
                          '${eq.name} (${eq.quantity})',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF24b46c), // jungle-green
                          ),
                        ),
                        subtitle: Text(
                          'Category: ${eq.category}',
                          style: const TextStyle(color: Colors.black54),
                        ),
                        trailing: ElevatedButton(
                          onPressed: outOfStock
                              ? null
                              : () => _requestEquipment(eq),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: outOfStock
                                ? Colors.grey
                                : const Color(0xFF14ac5c), // mountain-meadow
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            outOfStock ? 'Out of Stock' : 'Request',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
    );
  }
}
