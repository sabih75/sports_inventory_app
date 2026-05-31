import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sports_inventory_app/models/message.dart';
import 'package:sports_inventory_app/repos/repos.dart';

class AdminCommunicationPanel extends StatefulWidget {
  const AdminCommunicationPanel({super.key});

  @override
  State<AdminCommunicationPanel> createState() =>
      _AdminCommunicationPanelState();
}

class _AdminCommunicationPanelState extends State<AdminCommunicationPanel>
    with SingleTickerProviderStateMixin {
  final Repos repo = Repos();
  final TextEditingController _msgController = TextEditingController();
  List<AdminMessage> _messages = [];

  String _userId = '';
  String _campusId = '';
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _initAnimation();
    _loadUserInfo();
  }

  void _initAnimation() {
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
  }

  Future<void> _loadUserInfo() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userId = prefs.getString('userId') ?? '';
      _campusId = prefs.getString('campusId') ?? '';
    });
    _fetchMessages();
  }

  Future<void> _fetchMessages() async {
    final msgs = await repo.fetchAdminMessages();
    setState(() {
      _messages = msgs.reversed.toList();
    });
  }

  Future<void> _sendMessage() async {
    final msgText = _msgController.text.trim();
    if (msgText.isEmpty) return;

    final newMsg = AdminMessage(
      id: '',
      senderId: _userId,
      senderCampusId: _campusId,
      message: msgText,
      timestamp: DateTime.now(),
    );

    await repo.sendAdminMessage(newMsg);
    _msgController.clear();
    _fetchMessages();
  }

  Widget _buildMessageCard(AdminMessage msg) {
    return Card(
      color: Colors.white,
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: const Icon(
          Icons.message,
          color: Color(0xFF2CA4DC),
        ), // Curious Blue
        title: Text(msg.message),
        subtitle: Text("From: ${msg.senderCampusId} (${msg.senderId})"),
        trailing: Text(
          "${msg.timestamp.hour}:${msg.timestamp.minute.toString().padLeft(2, '0')}",
          style: const TextStyle(fontSize: 12),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _msgController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Admin Communication Panel"),
        backgroundColor: const Color(0xFF2CA4DC), // curious-blue
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Reload',
            onPressed: _loadUserInfo,
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF2CA4DC), Color(0xFF8CD4AC), Color(0xFF14AC5C)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            Expanded(
              child: SlideTransition(
                position: _slideAnimation,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: _messages.isEmpty
                      ? const Center(
                          child: Text(
                            "No messages yet.",
                            style: TextStyle(color: Colors.white),
                          ),
                        )
                      : ListView.builder(
                          reverse: true,
                          itemCount: _messages.length,
                          itemBuilder: (context, index) =>
                              _buildMessageCard(_messages[index]),
                        ),
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(
                  top: BorderSide(color: Color(0xFF2CA4DC), width: 1.2),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgController,
                      decoration: const InputDecoration(
                        hintText: "Enter message...",
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _sendMessage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2CA4DC),
                      padding: const EdgeInsets.all(14),
                      shape: const CircleBorder(),
                    ),
                    child: const Icon(Icons.send, color: Colors.white),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
