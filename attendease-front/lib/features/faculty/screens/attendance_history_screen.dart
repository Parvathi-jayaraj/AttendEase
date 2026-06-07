
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AttendanceHistoryScreen extends StatefulWidget {
  final String department;
  final String className;

  const AttendanceHistoryScreen({
    super.key,
    required this.department,
    required this.className,
  });

  @override
  State<AttendanceHistoryScreen> createState() =>
      _AttendanceHistoryScreenState();
}

class _AttendanceHistoryScreenState
    extends State<AttendanceHistoryScreen> {
  DateTime? selectedDate;

  Map<String, dynamic>? attendanceData;
  List<Map<String, dynamic>> students = [];

  bool isLoading = false;

  // =========================
  // SUMMARY GETTERS
  // =========================
  int get total => attendanceData?['totalStudents'] ?? 0;
  int get present => attendanceData?['presentCount'] ?? 0;
  int get absent => attendanceData?['absentCount'] ?? 0;

  // =========================
  // DATE PICKER
  // =========================
  Future<void> pickDate() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDate: DateTime.now(),
    );

    if (date != null) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  // =========================
  // FETCH ATTENDANCE
  // =========================
  Future<void> fetchAttendance() async {
    if (selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select a date"),
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
      attendanceData = null;
      students = [];
    });

    try {
      final formattedDate =
          "${selectedDate!.year}-${selectedDate!.month.toString().padLeft(2, '0')}-${selectedDate!.day.toString().padLeft(2, '0')}";

      final docId =
          "${formattedDate}_${widget.department}_${widget.className}";

      // MAIN DOCUMENT
      final doc = await FirebaseFirestore.instance
          .collection('attendance')
          .doc(docId)
          .get();

      if (!doc.exists) {
        setState(() {
          isLoading = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("No attendance found for selected date"),
          ),
        );
        return;
      }

      final data = doc.data()!;

      // SUBCOLLECTION STUDENTS
      final studentSnap = await FirebaseFirestore.instance
          .collection('attendance')
          .doc(docId)
          .collection('students')
          .get();

      
      final studentList = studentSnap.docs.map((d) {
  final s = d.data();

  return {
    'studentId': s['studentId'] ?? '',
    'name': s['studentName'] ?? '',
    'status': s['status'] ?? 'Absent',
  };
}).toList();

final requestSnap =
    await FirebaseFirestore.instance
        .collection('late_requests')
        .where(
          'date',
          isEqualTo: formattedDate,
        )
        .get();

        Map<String, String> requestStatuses = {};

for (var doc in requestSnap.docs) {
  requestStatuses[
      doc['studentId']] =
      doc['status'];
}

for (var student in studentList) {
  if (student['status'] == 'Absent') {
    final requestStatus =
        requestStatuses[
            student['studentId']];

    if (requestStatus != null) {
      student['status'] =
          requestStatus;
    }
  }
}

      setState(() {
        attendanceData = data;
        students = studentList;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });

      debugPrint("Error fetching attendance: $e");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  // =========================
  // SUMMARY WIDGET
  // =========================
  Widget _buildSummary(String label, int value) {
    return Column(
      children: [
        Text(
          value.toString(),
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(label),
      ],
    );
  }

  // =========================
  // UI
  // =========================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "History (${widget.department} - ${widget.className})",
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [

            // =========================
            // ONLY DATE FILTER
            // =========================
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: pickDate,
                    child: Text(
                      selectedDate == null
                          ? "Pick Date"
                          : "${selectedDate!.day}-${selectedDate!.month}-${selectedDate!.year}",
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: fetchAttendance,
              child: const Text("Fetch Attendance"),
            ),

            const SizedBox(height: 10),

            // =========================
            // LOADING
            // =========================
            if (isLoading)
              const CircularProgressIndicator(),

            // =========================
            // SUMMARY
            // =========================
            if (attendanceData != null)
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    mainAxisAlignment:
                        MainAxisAlignment.spaceAround,
                    children: [
                      _buildSummary("Total", total),
                      _buildSummary("Present", present),
                      _buildSummary("Absent", absent),
                    ],
                  ),
                ),
              ),

            const SizedBox(height: 10),

            // =========================
            // STUDENT LIST
            // =========================
            Expanded(
              child: students.isEmpty
                  ? const Center(
                      child: Text("No data to display"),
                    )
                  : ListView.builder(
                      itemCount: students.length,
                      itemBuilder: (context, index) {
                        final s = students[index];

                        return ListTile(
                          title: Text(s['name']),
                          trailing: Text(
                            s['status'],
                            style: TextStyle(
                              // color: s['status'] == 'Present'
                              //     ? Colors.green
                              //     : Colors.red,
                              color: s['status'] == 'Present'
    ? Colors.green
    : s['status'] == 'Pending'
        ? Colors.orange
        : s['status'] == 'Approved'
            ? Colors.blue
            : s['status'] == 'Rejected'
                ? Colors.red
                : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}