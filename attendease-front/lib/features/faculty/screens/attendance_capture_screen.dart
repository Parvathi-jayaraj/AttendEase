
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class AttendanceCaptureScreen extends StatefulWidget {
  final String department;
  final String className;

  const AttendanceCaptureScreen({
    super.key,
    required this.department,
    required this.className,
  });

  @override
  State<AttendanceCaptureScreen> createState() =>
      _AttendanceCaptureScreenState();
}

class _AttendanceCaptureScreenState extends State<AttendanceCaptureScreen> {
  List<Map<String, dynamic>> students = [];
  bool isLoading = true;

  File? _classPhoto;
  bool _isRecognizing = false;

  Map<String, String> attendanceStatus = {}; // FINAL editable map
  Map<String, String> aiStatus = {}; // AI suggestion map

  bool aiProcessed = false;

  // =========================
  // CAPTURE IMAGE
  // =========================
  Future<void> captureClassPhoto() async {
    final picker = ImagePicker();

    final image = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );

    if (image == null) return;

    setState(() {
      _classPhoto = File(image.path);
    });
  }

  // =========================
  // AI RECOGNITION
  // =========================
  Future<void> recognizeClassroom() async {
    if (_classPhoto == null) return;

    setState(() {
      _isRecognizing = true;
      aiProcessed = false;
    });

    try {
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('http://10.34.136.28:5000/recognize'),
      );

      request.files.add(
        await http.MultipartFile.fromPath(
          'image',
          _classPhoto!.path,
        ),
      );

      var response = await request.send();
      var responseBody = await response.stream.bytesToString();

      final data = jsonDecode(responseBody);

      List presentStudents = data['presentStudents'];

      // reset AI map
      aiStatus.clear();

      // default all absent
      for (var s in students) {
        aiStatus[s['studentId']] = "Absent";
      }

      // mark AI detected present
      for (var p in presentStudents) {
        aiStatus[p['studentId']] = "Present";
      }

      // COPY AI → editable map
      attendanceStatus = Map.from(aiStatus);

      setState(() {
        aiProcessed = true;
      });

    } catch (e) {
      print("AI Error: $e");
    }

    setState(() {
      _isRecognizing = false;
    });
  }

  // =========================
  // FETCH STUDENTS
  // =========================
  Future<void> fetchStudents() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('students')
          .where('department', isEqualTo: widget.department)
          .where('className', isEqualTo: widget.className)
          .get();

      final data = snapshot.docs.map((doc) {
        final d = doc.data();
        return {
          'studentId': doc.id,
          'name': d['name'] ?? '',
          'registerNumber': d['registerNumber'] ?? '',
        };
      }).toList();

      setState(() {
        students = data;
        isLoading = false;

        for (var s in students) {
          attendanceStatus[s['studentId']] = 'Present';
        }
      });
    } catch (e) {
      setState(() => isLoading = false);
      debugPrint("Error fetching students: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    fetchStudents();
  }

  // =========================
  // SUMMARY
  // =========================
  int get totalStudents => students.length;

  int get presentCount =>
      attendanceStatus.values.where((e) => e == 'Present').length;

  int get absentCount =>
      attendanceStatus.values.where((e) => e == 'Absent').length;

  // =========================
  // SAVE ATTENDANCE
  // =========================
  Future<void> saveAttendance() async {
    try {
      final date = DateTime.now();
      final formattedDate =
          "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";

      final docId =
          "${formattedDate}_${widget.department}_${widget.className}";

      final ref = FirebaseFirestore.instance
          .collection('attendance')
          .doc(docId);

      await ref.set({
        'date': formattedDate,
        'department': widget.department,
        'class': widget.className,
        'totalStudents': totalStudents,
        'presentCount': presentCount,
        'absentCount': absentCount,
        'attendanceId': docId,
      });

      for (var student in students) {
        final id = student['studentId'];

        
//         await ref.collection('students').doc(id).set({
//   'studentId': id,
//   'studentName': student['name'],
//   'registerNumber': student['registerNumber'],
//   'status': attendanceStatus[id] ?? 'Absent',
//   'lateStatus': null,
// });
final currentStatus =
    attendanceStatus[id] ?? 'Absent';

await ref.collection('students').doc(id).set({
  'studentId': id,
  'studentName': student['name'],
  'registerNumber': student['registerNumber'],

  'status': currentStatus,

  // Late request tracking
  'lateStatus': 'None',

  // Final attendance state
  'attendanceFinalStatus':
      currentStatus == 'Present'
          ? 'Present'
          : 'Absent',
});
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Attendance Saved Successfully ✅"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      print("Save error: $e");
    }
  }

  // =========================
  // UI
  // =========================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.department} - ${widget.className}"),
      ),

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(12),
        child: ElevatedButton(
          onPressed: saveAttendance,
          child: const Text("Submit Attendance"),
        ),
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [

                // =========================
                // AI SECTION
                // =========================
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    children: [

                      ElevatedButton.icon(
                        onPressed: captureClassPhoto,
                        icon: const Icon(Icons.camera_alt),
                        label: const Text("Capture Class Photo"),
                      ),

                      if (_classPhoto != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Image.file(_classPhoto!, height: 200),
                        ),

                      const SizedBox(height: 10),

                      if (_classPhoto != null)
                        ElevatedButton(
                          onPressed:
                              _isRecognizing ? null : recognizeClassroom,
                          child: _isRecognizing
                              ? const CircularProgressIndicator()
                              : const Text("Run AI Recognition"),
                        ),
                    ],
                  ),
                ),

                // =========================
                // SUMMARY
                // =========================
                Container(
                  margin: const EdgeInsets.all(12),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildSummary("Total", totalStudents),
                      _buildSummary("Present", presentCount),
                      _buildSummary("Absent", absentCount),
                    ],
                  ),
                ),

                // =========================
                // STUDENT LIST
                // =========================
                Expanded(
                  child: ListView.builder(
                    itemCount: students.length,
                    itemBuilder: (context, index) {
                      final s = students[index];
                      final id = s['studentId'];

                      final status = attendanceStatus[id] ?? 'Absent';

                      return Card(
                        child: ListTile(
                          title: Text(s['name']),
                          subtitle: Text(s['registerNumber']),

                          // ✅ ALWAYS ENABLED TOGGLE
                          trailing: GestureDetector(
                            onTap: () {
                              setState(() {
                                attendanceStatus[id] =
                                    status == 'Present'
                                        ? 'Absent'
                                        : 'Present';
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: status == 'Present'
                                    ? Colors.green
                                    : Colors.red,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                status,
                                style: const TextStyle(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildSummary(String label, int count) {
    return Column(
      children: [
        Text(count.toString(),
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label),
      ],
    );
  }
}