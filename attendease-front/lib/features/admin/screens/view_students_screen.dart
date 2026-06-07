
import 'package:flutter/material.dart';
import '../../../models/student_model.dart';
import '../../../services/student_service.dart';

class ViewStudentsScreen extends StatefulWidget {
  const ViewStudentsScreen({super.key});

  @override
  State<ViewStudentsScreen> createState() => _ViewStudentsScreenState();
}

class _ViewStudentsScreenState extends State<ViewStudentsScreen> {
  final StudentService _studentService = StudentService();

  String? selectedDepartment;
  String? selectedClass;

  final List<String> departments = ["CSD", "Civil", "AEI", "MECH"];
  final List<String> classes = ["S1", "S2", "S3","S4", "S5", "S6","S7", "S8"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("View Students"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // 🔽 FILTER SECTION
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                // Department Filter
                DropdownButtonFormField<String>(
                  value: selectedDepartment,
                  decoration: const InputDecoration(
                    labelText: "Department",
                    border: OutlineInputBorder(),
                  ),
                  items: departments.map((dept) {
                    return DropdownMenuItem(
                      value: dept,
                      child: Text(dept),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedDepartment = value;
                    });
                  },
                ),

                const SizedBox(height: 10),

                // Class Filter
                DropdownButtonFormField<String>(
                  value: selectedClass,
                  decoration: const InputDecoration(
                    labelText: "Class",
                    border: OutlineInputBorder(),
                  ),
                  items: classes.map((cls) {
                    return DropdownMenuItem(
                      value: cls,
                      child: Text(cls),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      selectedClass = value;
                    });
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // 📥 STUDENT LIST
          Expanded(
            child: StreamBuilder<List<StudentModel>>(
              stream: _studentService.getStudents(
                department: selectedDepartment,
                className: selectedClass,
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(
                    child: Text("No students found"),
                  );
                }

                final students = snapshot.data!;

                return ListView.builder(
                  itemCount: students.length,
                  itemBuilder: (context, index) {
                    final student = students[index];

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      child: ListTile(
                        title: Text(student.name),
                        subtitle: Text(
                          "Reg No: ${student.registerNumber}\n"
                          "Dept: ${student.department} | Class: ${student.className}",
                        ),
                        isThreeLine: true,

                        // ❌ DELETE BUTTON
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            try {
                              await _studentService
                                  .deleteStudent(student.studentId);

                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Student Deleted"),
                                ),
                              );
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text("Error: $e"),
                                ),
                              );
                            }
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}