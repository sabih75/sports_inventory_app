import 'package:flutter/material.dart';
import 'package:sports_inventory_app/repos/repos.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _nameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _campusController = TextEditingController();
  String _selectedRole = 'student';
  bool _isLoading = false;

  final List<String> _roles = ['admin', 'student', 'advisor'];

  Future<void> _signup() async {
    setState(() => _isLoading = true);

    final name = _nameController.text.trim();
    final password = _passwordController.text.trim();
    final campus = _campusController.text.trim();

    if (name.isEmpty || password.isEmpty || campus.isEmpty) {
      _showError('Please fill all fields');
      setState(() => _isLoading = false);
      return;
    }

    final userData = {
      'name': name,
      'password': password,
      'campusId': campus,
      'role': _selectedRole,
    };

    final success = await Repos.insertUserCustom(name, userData);

    setState(() => _isLoading = false);

    if (success) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Signup successful!')));

      if (_selectedRole == 'admin') {
        Navigator.pushReplacementNamed(context, '/adminDashboard');
      } else if (_selectedRole == 'student') {
        Navigator.pushReplacementNamed(context, '/studentDashboard');
      } else if (_selectedRole == 'advisor') {
        Navigator.pushReplacementNamed(context, '/advisorDashboard');
      }
    } else {
      _showError('Signup failed.');
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF2ca4dc),
              Color(0xFF8cd4ac),
            ], // curious-blue to vista-blue
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
        child: Center(
          child: SingleChildScrollView(
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 8,
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 30,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Sign Up',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF24b46c), // jungle-green
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Name',
                        border: OutlineInputBorder(),
                        labelStyle: TextStyle(
                          color: Color(0xFF44bc7c),
                        ), // ocean-green
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Password',
                        border: OutlineInputBorder(),
                        labelStyle: TextStyle(color: Color(0xFF44bc7c)),
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextField(
                      controller: _campusController,
                      decoration: const InputDecoration(
                        labelText: 'Campus ID',
                        border: OutlineInputBorder(),
                        labelStyle: TextStyle(color: Color(0xFF44bc7c)),
                      ),
                    ),
                    const SizedBox(height: 15),
                    DropdownButtonFormField<String>(
                      value: _selectedRole,
                      items: _roles
                          .map(
                            (role) => DropdownMenuItem(
                              value: role,
                              child: Text(
                                role.toUpperCase(),
                                style: const TextStyle(
                                  color: Color(0xFF14ac5c),
                                ), // mountain-meadow
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) => setState(() => _selectedRole = val!),
                      decoration: const InputDecoration(
                        labelText: 'Select Role',
                        border: OutlineInputBorder(),
                        labelStyle: TextStyle(color: Color(0xFF44bc7c)),
                      ),
                    ),
                    const SizedBox(height: 25),
                    _isLoading
                        ? const CircularProgressIndicator()
                        : SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _signup,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(
                                  0xFF24b46c,
                                ), // jungle-green
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text(
                                'Sign Up',
                                style: TextStyle(fontSize: 16),
                              ),
                            ),
                          ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      child: const Text(
                        "Already have an account? Login",
                        style: TextStyle(
                          color: Color(0xFF2ca4dc),
                        ), // curious-blue
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
