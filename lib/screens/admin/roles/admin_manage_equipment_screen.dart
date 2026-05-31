import 'package:flutter/material.dart';
import 'package:sports_inventory_app/models/equipment.dart';
import 'package:sports_inventory_app/repos/repos.dart';

class EquipmentInventoryScreen extends StatefulWidget {
  const EquipmentInventoryScreen({super.key});

  @override
  State<EquipmentInventoryScreen> createState() =>
      _EquipmentInventoryScreenState();
}

class _EquipmentInventoryScreenState extends State<EquipmentInventoryScreen>
    with SingleTickerProviderStateMixin {
  List<Equipment> _equipmentList = [];
  bool _isLoading = true;

  final _nameController = TextEditingController();
  final _quantityController = TextEditingController();
  final _categoryController = TextEditingController();

  final List<String> _statuses = ['available', 'maintenance', 'damaged'];
  String _selectedStatus = 'available';

  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _loadEquipment();

    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
  }

  Future<void> _loadEquipment() async {
    _equipmentList = await Repos.getEquipmentList();
    setState(() => _isLoading = false);
  }

  Future<void> _addEquipment() async {
    final name = _nameController.text.trim();
    final category = _categoryController.text.trim();
    final qty = int.tryParse(_quantityController.text.trim()) ?? 0;

    if (name.isEmpty || category.isEmpty || qty <= 0) return;

    final newItem = Equipment(
      id: '',
      name: name,
      quantity: qty,
      category: category,
      status: _selectedStatus,
    );

    final success = await Repos.insertEquipment(newItem);
    if (success) {
      _nameController.clear();
      _quantityController.clear();
      _categoryController.clear();
      setState(() => _selectedStatus = 'available');
      _loadEquipment();
    }
  }

  Future<void> _updateEquipment(Equipment updated) async {
    final success = await Repos.updateEquipment(updated);
    if (success) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Equipment updated')));
      _loadEquipment();
    }
  }

  void _showEditDialog(Equipment eq) {
    final nameController = TextEditingController(text: eq.name);
    final qtyController = TextEditingController(text: eq.quantity.toString());
    final categoryController = TextEditingController(text: eq.category);
    String status = eq.status;

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Edit Equipment'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Name'),
                ),
                TextField(
                  controller: qtyController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Quantity'),
                ),
                TextField(
                  controller: categoryController,
                  decoration: const InputDecoration(labelText: 'Category'),
                ),
                DropdownButtonFormField<String>(
                  value: status,
                  items: _statuses
                      .map(
                        (s) => DropdownMenuItem(
                          value: s,
                          child: Text(s.toUpperCase()),
                        ),
                      )
                      .toList(),
                  onChanged: (val) => status = val!,
                  decoration: const InputDecoration(labelText: 'Status'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final updated = Equipment(
                  id: eq.id,
                  name: nameController.text.trim(),
                  quantity:
                      int.tryParse(qtyController.text.trim()) ?? eq.quantity,
                  category: categoryController.text.trim(),
                  status: status,
                );
                Navigator.pop(ctx);
                _updateEquipment(updated);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteEquipment(String id) async {
    await Repos.deleteEquipment(id);
    _loadEquipment();
  }

  void _confirmDelete(String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Equipment'),
        content: const Text('Are you sure you want to delete this item?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await _deleteEquipment(id);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _nameController.dispose();
    _quantityController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Equipment Inventory'),
        backgroundColor: const Color(0xFF2CA4DC), // curious-blue
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadEquipment,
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
            : SlideTransition(
                position: _slideAnimation,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            TextField(
                              controller: _nameController,
                              decoration: const InputDecoration(
                                labelText: 'Equipment Name',
                                filled: true,
                                fillColor: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _quantityController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Quantity',
                                filled: true,
                                fillColor: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextField(
                              controller: _categoryController,
                              decoration: const InputDecoration(
                                labelText: 'Category',
                                filled: true,
                                fillColor: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 8),
                            DropdownButtonFormField<String>(
                              value: _selectedStatus,
                              items: _statuses
                                  .map(
                                    (status) => DropdownMenuItem(
                                      value: status,
                                      child: Text(status.toUpperCase()),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (val) =>
                                  setState(() => _selectedStatus = val!),
                              decoration: const InputDecoration(
                                labelText: 'Status',
                                filled: true,
                                fillColor: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 10),
                            ElevatedButton(
                              onPressed: _addEquipment,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(
                                  0xFF14AC5C,
                                ), // mountain-meadow
                              ),
                              child: const Text('Add Equipment'),
                            ),
                          ],
                        ),
                      ),
                      const Divider(),
                      Expanded(
                        child: ListView.builder(
                          itemCount: _equipmentList.length,
                          itemBuilder: (context, index) {
                            final eq = _equipmentList[index];
                            return Card(
                              color: Colors.white,
                              margin: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              child: ListTile(
                                title: Text('${eq.name} (${eq.quantity})'),
                                subtitle: Text(
                                  'Category: ${eq.category} | Status: ${eq.status}',
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(
                                        Icons.edit,
                                        color: Color(0xFF2CA4DC),
                                      ),
                                      onPressed: () => _showEditDialog(eq),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete,
                                        color: Colors.redAccent,
                                      ),
                                      onPressed: () => _confirmDelete(eq.id),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
