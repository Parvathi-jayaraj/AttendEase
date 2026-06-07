import 'package:flutter/material.dart';
import '../../../services/auth_service.dart';
class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
final AuthService _authService = AuthService();

bool isLoading = false;
  final TextEditingController fullNameController =
      TextEditingController();
  final TextEditingController emailController =
      TextEditingController();
  final TextEditingController passwordController =
      TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  String selectedRole = 'Faculty';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Account'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const SizedBox(height: 20),

              // Full Name
              TextFormField(
                controller: fullNameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter full name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 15),

              // Email
              TextFormField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter email';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 15),

              // Password
              TextFormField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Enter password';
                  }

                  if (value.length < 6) {
                    return 'Password must be at least 6 characters';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 15),

              // Confirm Password
              TextFormField(
                controller: confirmPasswordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Confirm Password',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value != passwordController.text) {
                    return 'Passwords do not match';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 15),

              // Role Dropdown
              DropdownButtonFormField<String>(
                value: selectedRole,
                decoration: const InputDecoration(
                  labelText: 'Role',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'Faculty',
                    child: Text('Faculty'),
                  ),
                  DropdownMenuItem(
                    value: 'HOD',
                    child: Text('HOD'),
                  ),
                  DropdownMenuItem(
                    value: 'Admin',
                    child: Text('Admin'),
                  ),
                ],
                onChanged: (value) {
                  setState(() {
                    selectedRole = value!;
                  });
                },
              ),

              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () async {
  if (!_formKey.currentState!.validate()) return;

  try {
    setState(() {
      isLoading = true;
    });

    await _authService.signUp(
      fullName: fullNameController.text.trim(),
      email: emailController.text.trim(),
      password: passwordController.text.trim(),
      role: selectedRole.toLowerCase(),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Account Created Successfully'),
      ),
    );

    // Navigate based on role
    if (selectedRole == 'Faculty') {
      Navigator.pushReplacementNamed(
        context,
        '/facultyHome',
      );
    } else if (selectedRole == 'HOD') {
      Navigator.pushReplacementNamed(
        context,
        '/hodHome',
      );
    } else {
      Navigator.pushReplacementNamed(
        context,
        '/adminHome',
      );
    }
  } 
  catch (e) {
  String message = "Signup failed!!!";

  if (e.toString().contains('invalid-email')) {
    message = "Please enter a valid email address";
  } else if (e.toString().contains('user-not-found')) {
    message = "No account found with this email";
  } else if (e.toString().contains('wrong-password')) {
    message = "Incorrect password";
  } else if (e.toString().contains('invalid-credential')) {
    message = "Invalid email or password";
  }

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
    ),
  );
}
  finally {
    setState(() {
      isLoading = false;
    });
  }
},
                  
                  child: isLoading
    ? const CircularProgressIndicator()
    : const Text(
        'Create Account',
        style: TextStyle(fontSize: 16),
      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}