
import 'package:flutter/material.dart';

import '/services/auth_service.dart';
import '/core/constants/app_constants.dart';
import '/services/user_service.dart';
import '/models/user_model.dart';

import 'attendance_capture_screen.dart';
import 'attendance_history_screen.dart';
import 'late_request_screen.dart';

class FacultyHomeScreen extends StatefulWidget {
  const FacultyHomeScreen({super.key});

  @override
  State<FacultyHomeScreen> createState() => _FacultyHomeScreenState();
}

class _FacultyHomeScreenState extends State<FacultyHomeScreen> {
  String? selectedDepartment;
  String? selectedClass;

  UserModel? user;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  Future<void> loadUser() async {
    final data = await UserService().getCurrentUserData();

    setState(() {
      user = data;
      isLoading = false;
    });
  }

  void validateAndNavigate(String screenType) {
    if (selectedDepartment == null || selectedClass == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select department and class'),
        ),
      );
      return;
    }

    Widget screen;

    switch (screenType) {
      case 'attendance':
  screen = AttendanceCaptureScreen(
    department: selectedDepartment!,
    className: selectedClass!,
  );
  break;

      case 'late':
        screen = LateRequestScreen(
          department: selectedDepartment!,
          selectedClass: selectedClass!,
          selectedDate: DateTime.now(), 
        );
        break;

      default:
screen = AttendanceHistoryScreen(
  department: selectedDepartment!,
  className: selectedClass!,
  
);  break;
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  Widget buildActionCard({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: Icon(icon, size: 30),
        title: Text(title),
        trailing: const Icon(Icons.arrow_forward_ios),
        onTap: onTap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Faculty Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService().logout();

              if (!context.mounted) return;

              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // USER HEADER
                  Text(
                    'Welcome, ${user?.fullName ?? "User"}',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Faculty',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // DEPARTMENT DROPDOWN
                  DropdownButtonFormField<String>(
                    value: selectedDepartment,
                    decoration: const InputDecoration(
                      labelText: 'Select Department',
                      border: OutlineInputBorder(),
                    ),
                    items: AppConstants.departments.map((department) {
                      return DropdownMenuItem(
                        value: department,
                        child: Text(department),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedDepartment = value;
                      });
                    },
                  ),

                  const SizedBox(height: 16),

                  // CLASS DROPDOWN
                  DropdownButtonFormField<String>(
                    value: selectedClass,
                    decoration: const InputDecoration(
                      labelText: 'Select Class',
                      border: OutlineInputBorder(),
                    ),
                    items: AppConstants.classes.map((className) {
                      return DropdownMenuItem(
                        value: className,
                        child: Text(className),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedClass = value;
                      });
                    },
                  ),

                  const SizedBox(height: 25),

                  buildActionCard(
                    icon: Icons.camera_alt,
                    title: 'Mark Attendance',
                    onTap: () => validateAndNavigate('attendance'),
                  ),

                  buildActionCard(
                    icon: Icons.access_time,
                    title: 'Late Request',
                    onTap: () => validateAndNavigate('late'),
                  ),

                  buildActionCard(
                    icon: Icons.bar_chart,
                    title: 'Attendance History',
                    onTap: () => validateAndNavigate('history'),
                  ),
                ],
              ),
            ),
    );
  }
}