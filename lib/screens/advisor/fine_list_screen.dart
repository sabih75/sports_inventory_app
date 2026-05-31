import 'package:flutter/material.dart';
import 'package:sports_inventory_app/models/fine.dart';
import 'package:sports_inventory_app/repos/repos.dart';

class FinesDetailsScreen extends StatefulWidget {
  const FinesDetailsScreen({super.key});

  @override
  State<FinesDetailsScreen> createState() => _FinesDetailsScreenState();
}

class _FinesDetailsScreenState extends State<FinesDetailsScreen>
    with SingleTickerProviderStateMixin {
  List<Fine> _fines = [];
  bool _isLoading = true;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _loadFines();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadFines() async {
    final list = await Repos.getAllFines();
    setState(() {
      _fines = list;
      _isLoading = false;
    });
    _controller.forward();
  }

  Widget _buildFineCard(Fine fine, int index) {
    final offsetAnimation =
        Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _controller,
            curve: Interval(
              (index / _fines.length),
              1.0,
              curve: Curves.easeOut,
            ),
          ),
        );

    final fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Interval((index / _fines.length), 1.0, curve: Curves.easeOut),
      ),
    );

    return SlideTransition(
      position: offsetAnimation,
      child: FadeTransition(
        opacity: fadeAnimation,
        child: Card(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: 6,
          color: const Color(0xFFFAFAFA),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Student: ${fine.studentId}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text('Equipment: ${fine.equipmentId}'),
                Text('Amount: Rs. ${fine.amount}'),
                Text('Reason: ${fine.description}'),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: fine.isPaid
                            ? const Color(0xFF14AC5C)
                            : const Color(0xFFFBAC45),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        fine.isPaid ? 'PAID' : 'UNPAID',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        fine.isPaid
                            ? Icons.check_box
                            : Icons.check_box_outline_blank,
                        color: fine.isPaid ? Colors.green : Colors.grey,
                      ),
                      tooltip: fine.isPaid ? 'Mark as Unpaid' : 'Mark as Paid',
                      onPressed: () async {
                        final updated = await Repos.updateFineStatus(
                          fine.id,
                          !fine.isPaid,
                        );
                        if (updated) {
                          setState(() => fine.isPaid = !fine.isPaid);
                        }
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('All Issued Fines'),
        backgroundColor: const Color(0xFF2CA4DC), // Curious Blue
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reload',
            onPressed: _loadFines,
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF2CA4DC), Color(0xFF8CD4AC)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _fines.isEmpty
            ? const Center(
                child: Text(
                  'No fines issued',
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              )
            : ListView.builder(
                itemCount: _fines.length,
                itemBuilder: (context, index) =>
                    _buildFineCard(_fines[index], index),
              ),
      ),
    );
  }
}
