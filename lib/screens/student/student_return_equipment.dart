import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sports_inventory_app/models/equipment.dart';
import 'package:sports_inventory_app/models/request.dart';
import 'package:sports_inventory_app/repos/repos.dart';

class StudentReturnEquipmentScreen extends StatefulWidget {
  const StudentReturnEquipmentScreen({super.key});

  @override
  State<StudentReturnEquipmentScreen> createState() =>
      _StudentReturnEquipmentScreenState();
}

class _StudentReturnEquipmentScreenState
    extends State<StudentReturnEquipmentScreen>
    with SingleTickerProviderStateMixin {
  Map<Equipment, int> _equipmentWithCounts = {};
  bool _isLoading = true;
  String _studentId = '';

  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _loadUserAndEquipment();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadUserAndEquipment() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString('userId');

    if (id == null || id.isEmpty) {
      setState(() => _isLoading = false);
      return;
    }

    _studentId = id;

    final allocatedRequests = await Repos.getAllocatedRequestsForStudent(
      _studentId,
    );

    final Map<String, int> equipmentCountMap = {};
    for (var req in allocatedRequests) {
      equipmentCountMap[req.equipmentId] =
          (equipmentCountMap[req.equipmentId] ?? 0) + 1;
    }

    final allEquipments = await Repos.getEquipmentList();
    final Map<Equipment, int> result = {};

    for (var eq in allEquipments) {
      if (equipmentCountMap.containsKey(eq.id)) {
        result[eq] = equipmentCountMap[eq.id]!;
      }
    }

    setState(() {
      _equipmentWithCounts = result;
      _isLoading = false;
    });
  }

  Future<void> _returnOneItem(Equipment equipment) async {
    final success = await Repos.insertReturnRequest(
      studentId: _studentId,
      equipmentId: equipment.id,
      status: 'pending',
    );

    if (success) {
      setState(() {
        final currentCount = _equipmentWithCounts[equipment] ?? 1;
        if (currentCount > 1) {
          _equipmentWithCounts[equipment] = currentCount - 1;
        } else {
          _equipmentWithCounts.remove(equipment);
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Return request submitted for 1 item.'),
          backgroundColor: Color(0xFF14AC5C), // mountain-meadow
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to submit return request.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF8CD4AC), // vista-blue
      appBar: AppBar(
        backgroundColor: const Color(0xFF2CA4DC), // curious-blue
        title: const Text('Return Equipment'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reload',
            onPressed: _loadUserAndEquipment,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _equipmentWithCounts.isEmpty
          ? const Center(
              child: Text(
                'No allocated equipment found.',
                style: TextStyle(color: Colors.black87),
              ),
            )
          : SlideTransition(
              position: _slideAnimation,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _equipmentWithCounts.length,
                  itemBuilder: (ctx, index) {
                    final entry = _equipmentWithCounts.entries.elementAt(index);
                    final eq = entry.key;
                    final count = entry.value;

                    return Card(
                      elevation: 5,
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(12),
                        leading: const Icon(
                          Icons.undo,
                          color: Color(0xFF24B46C),
                        ),
                        title: Text(
                          eq.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text('Allocated Count: $count'),
                        trailing: ElevatedButton(
                          onPressed: () => _returnOneItem(eq),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(
                              0xFF14AC5C,
                            ), // mountain-meadow
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                          ),
                          child: const Text('Return 1'),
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
