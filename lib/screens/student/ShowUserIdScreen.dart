import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ShowUserIdScreen extends StatefulWidget {
  const ShowUserIdScreen({super.key});

  @override
  State<ShowUserIdScreen> createState() => _ShowUserIdScreenState();
}

class _ShowUserIdScreenState extends State<ShowUserIdScreen> {
  String? _error;
  String _userId = '';
  @override
  void initState() {
    super.initState();
    _getCurrentUserId();
  }

  void _getCurrentUserId() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userId = prefs.getString('userId') ?? '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Current User ID')),
      body: Center(
        child: _error != null
            ? Text(_error!, style: const TextStyle(color: Colors.red))
            : _userId == null
            ? const CircularProgressIndicator()
            : Text(
                '✅ Logged in User UID:\n$_userId',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
      ),
    );
  }
}
