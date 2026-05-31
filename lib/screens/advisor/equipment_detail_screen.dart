import 'package:flutter/material.dart';
import 'package:sports_inventory_app/models/equipment.dart';
import 'package:sports_inventory_app/repos/repos.dart';

class AdvisorViewEquipmentScreen extends StatefulWidget {
  const AdvisorViewEquipmentScreen({super.key});

  @override
  State<AdvisorViewEquipmentScreen> createState() =>
      _AdvisorViewEquipmentScreenState();
}

class _AdvisorViewEquipmentScreenState extends State<AdvisorViewEquipmentScreen>
    with SingleTickerProviderStateMixin {
  List<Equipment> _equipmentList = [];
  bool _isLoading = true;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _loadEquipment();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadEquipment() async {
    setState(() => _isLoading = true);
    _equipmentList = await Repos.getEquipmentList();
    setState(() => _isLoading = false);
    _controller.forward(from: 0);
  }

  Widget _buildAnimatedTile(Equipment eq, int index) {
    final animation =
        Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Interval(
              index / _equipmentList.length,
              1.0,
              curve: Curves.easeOut,
            ),
          ),
        );

    return SlideTransition(
      position: animation,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 4,
        shadowColor: Colors.black12,
        child: ListTile(
          leading: const Icon(
            Icons.sports_basketball,
            color: Color(0xFF2CA4DC),
          ),
          title: Text(
            '${eq.name} (${eq.quantity})',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(eq.category),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Equipment List'),
        backgroundColor: const Color(0xFF2CA4DC),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reload',
            onPressed: _loadEquipment,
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
            : ListView.builder(
                itemCount: _equipmentList.length,
                itemBuilder: (context, index) =>
                    _buildAnimatedTile(_equipmentList[index], index),
              ),
      ),
    );
  }
}
