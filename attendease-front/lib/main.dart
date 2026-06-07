import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'features/hod/screens/hod_home_screen.dart';
import 'features/faculty/screens/faculty_home_screen.dart';
import 'features/admin/screens/admin_home_screen.dart';
import 'features/auth/screens/login_screen.dart';
import 'features/auth/screens/signup_screen.dart';
import 'features/auth/screens/forgot_password_screen.dart';
import 'features/auth/screens/auth_wrapper.dart';
import 'core/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  print("Firebase Connected");

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      routes: {
  '/facultyHome': (_) => const FacultyHomeScreen(),
  '/hodHome': (_) => const HodHomeScreen(),
  '/adminHome': (_) => const AdminHomeScreen(),
  '/login': (_) => const LoginScreen(),
  '/signup': (_) => const SignupScreen(),
  '/forgotPassword': (_) => const ForgotPasswordScreen(),
},
title: 'AttendEase',
  theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
     
     home: const AuthWrapper(),
    );
  }
}