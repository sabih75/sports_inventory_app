import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sports_inventory_app/models/user.dart';
import 'package:sports_inventory_app/repos/repos.dart';
import 'package:sports_inventory_app/screens/admin/admin_dashboard.dart';
import 'package:sports_inventory_app/screens/advisor/advisor_dashboard.dart';
import 'package:sports_inventory_app/screens/student/student_dashboard.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final Repos repo = Repos();

  String? _selectedRole;
  final List<String> _roles = ['student', 'advisor', 'admin'];

  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _selectedRole = _roles.first;

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _controller.forward();
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _login() async {
    try {
      List<User> users = await repo.getUsers();

      final user = users.firstWhere(
        (u) =>
            u.name == emailController.text.trim() &&
            u.password == passwordController.text &&
            u.role == _selectedRole,
        orElse: () =>
            User(id: '', name: '', password: '', role: '', campusId: ''),
      );

      if (user.id.isNotEmpty) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('userId', user.id);
        await prefs.setString('userRole', user.role);
        await prefs.setString('campusId', user.campusId);

        Widget destination;

        if (user.role == 'student') {
          destination = const StudentDashboard();
        } else if (user.role == 'admin') {
          destination = const AdminDashboard();
        } else if (user.role == 'advisor') {
          destination = const AdvisorDashboard();
        } else {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Unknown role')));
          return;
        }

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => destination),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid login credentials')),
        );
      }
    } catch (e) {
      print('Login error: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Login failed')));
    }
  }

  @override
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF2CA4DC), // curious-blue
              Color(0xFF8CD4AC), // vista-blue
              Color(0xFF24B46C), // jungle-green
            ],
          ),
        ),
        child: Stack(
          children: [
            // 🏀 Top Bar Lottie Animation
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 180,
              child: Lottie.asset(
                'assets/animations/sports_bg.json',
                fit: BoxFit.contain,
                repeat: true,
              ),
            ),

            // 📋 Login Card
            Center(
              child: SingleChildScrollView(
                child: SlideTransition(
                  position: _slideAnimation,
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: Card(
                      elevation: 12,
                      margin: const EdgeInsets.symmetric(horizontal: 24),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              "Welcome Back 👋",
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF24B46C), // jungle-green
                              ),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              "Please login to continue",
                              style: TextStyle(
                                fontSize: 14,
                                color: Color(0xFF8CD4AC),
                              ), // vista-blue
                            ),
                            const SizedBox(height: 30),
                            TextField(
                              controller: emailController,
                              decoration: const InputDecoration(
                                labelText: "Name",
                                prefixIcon: Icon(Icons.person),
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 20),
                            TextField(
                              controller: passwordController,
                              obscureText: true,
                              decoration: const InputDecoration(
                                labelText: "Password",
                                prefixIcon: Icon(Icons.lock),
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 20),
                            DropdownButtonFormField<String>(
                              value: _selectedRole,
                              decoration: const InputDecoration(
                                labelText: 'Select Role',
                                border: OutlineInputBorder(),
                              ),
                              items: _roles.map((String role) {
                                return DropdownMenuItem<String>(
                                  value: role,
                                  child: Text(
                                    role[0].toUpperCase() + role.substring(1),
                                  ),
                                );
                              }).toList(),
                              onChanged: (String? newValue) {
                                setState(() {
                                  _selectedRole = newValue;
                                });
                              },
                              isExpanded: true,
                            ),
                            const SizedBox(height: 30),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.login),
                                label: const Text("Login"),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF24B46C),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: _login,
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextButton(
                              onPressed: () {
                                Navigator.pushNamed(context, '/signup_screen');
                              },
                              child: const Text(
                                "Don't have an account? Sign up",
                                style: TextStyle(
                                  color: Color(0xFF2CA4DC), // curious-blue
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
