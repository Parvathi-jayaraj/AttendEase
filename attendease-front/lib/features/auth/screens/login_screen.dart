import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../services/auth_service.dart';


class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final AuthService _authService = AuthService();

bool isLoading = false;

  final TextEditingController emailController =
      TextEditingController();

  final TextEditingController passwordController =
      TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 40),

                // Logo
                const Icon(
                  Icons.fact_check_rounded,
                  size: 90,
                ),

                const SizedBox(height: 16),

                // App Title
                const Text(
                  'AttendEase',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                // Greeting
                const Text(
                  'Welcome Back!\nLogin to continue',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                  ),
                ),

                const SizedBox(height: 40),

                // Email
                TextFormField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email_outlined),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Email is required';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Password
                TextFormField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    prefixIcon: Icon(Icons.lock_outline),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Password is required';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 10),

                // Forgot Password
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.pushNamed(
    context,
    '/forgotPassword',
  );
                      // Navigate later
                    },
                    child: const Text(
                      'Forgot Password?',
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                // Login Button
                SizedBox(
                  height: 55,
                  child: ElevatedButton(
                    onPressed: () async {
  if (!_formKey.currentState!.validate()) return;

  try {
    setState(() {
      isLoading = true;
    });

    await _authService.login(
      email: emailController.text.trim(),
      password: passwordController.text.trim(),
    );

    final uid = _authService.currentUser!.uid;

    final userDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();

    final role = userDoc['role'];

    if (!mounted) return;

    if (role == 'faculty') {
      Navigator.pushReplacementNamed(
        context,
        '/facultyHome',
      );
    } else if (role == 'hod') {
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
  String message = "Login failed";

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
        'Login',
        style: TextStyle(fontSize: 18),
      ),
                  ),
                ),

                const SizedBox(height: 20),

                // Sign Up
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Don't have an account?",
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pushNamed(
                          context,
                          '/signup',
                        );
                      },
                      child: const Text(
                        'Sign Up',
                      ),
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
}