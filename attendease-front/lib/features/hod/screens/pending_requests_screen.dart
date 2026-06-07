
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class PendingRequestsScreen extends StatefulWidget {
  final String department;
  final String selectedClass;

  const PendingRequestsScreen({
    super.key,
    required this.department,
    required this.selectedClass,
  });

  @override
  State<PendingRequestsScreen> createState() =>
      _PendingRequestsScreenState();
}

class _PendingRequestsScreenState extends State<PendingRequestsScreen> {
  late String department;
  late String selectedClass;

  @override
  void initState() {
    super.initState();
    department = widget.department;
    selectedClass = widget.selectedClass;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Pending Late Requests"),
        backgroundColor: const Color(0xFF1565C0),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: getPendingRequests(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                "No pending requests",
                style: TextStyle(fontSize: 16),
              ),
            );
          }

          final docs = snapshot.data!.docs;

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;

              final studentName = data["studentName"] ?? "Unknown";
              final date = data["date"] ?? "";
              final className = data["className"] ?? "";
              final reason = data["reason"] ?? "";

              return Card(
                margin: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        studentName,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text("Date: $date"),
                      Text("Class: $className"),
                      Text("Reason: $reason"),
                      const SizedBox(height: 10),

                      Align(
                        alignment: Alignment.centerRight,
                        child: ElevatedButton(
                          onPressed: () {
                            showRequestDialog(
                              context,
                              doc.id,
                              data,
                            );
                          },
                          child: const Text("View Details"),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // 🔥 FIRESTORE QUERY
  Stream<QuerySnapshot> getPendingRequests() {
    return FirebaseFirestore.instance
        .collection("late_requests")
        .where("status", isEqualTo: "Pending")
        .where("department", isEqualTo: department)
        .where("className", isEqualTo: selectedClass)
        .orderBy("createdAt", descending: true)
        .snapshots();
  }

  // 🧠 STEP 10.2 — DIALOG
  void showRequestDialog(
    BuildContext context,
    String docId,
    Map<String, dynamic> data,
  ) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Late Request Details"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Student: ${data['studentName']}"),
              Text("Department: ${data['department']}"),
              Text("Class: ${data['className']}"),
              Text("Date: ${data['date']}"),
              const SizedBox(height: 10),
              Text("Reason: ${data['reason']}"),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                rejectRequest(docId, data);
              },
              child: const Text(
                "Reject",
                style: TextStyle(color: Colors.red),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                approveRequest(docId, data);
              },
              child: const Text("Approve Attendance"),
            ),
          ],
        );
      },
    );
  }

  // ✅ APPROVE
 Future<void> approveRequest(
  String docId,
  Map<String, dynamic> data,
) async {
  if (data["status"] != "Pending") {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Request already processed")),
    );
    return;
  }

  final studentId = data["studentId"];
  final date = data["date"];
  final department = data["department"];
final className = data["className"];

final attendanceDocId =
    "${date}_${department}_${className}";
  // 1️⃣ Update late request
  await FirebaseFirestore.instance
      .collection("late_requests")
      .doc(docId)
      .update({
    "status": "Approved",
    "lateStatus": "Approved",
    "attendanceApplied": true,
  });

  // 2️⃣ ALWAYS find attendance
  final attendanceRef = FirebaseFirestore.instance
    .collection("attendance")
    .doc(attendanceDocId);

final studentRef = attendanceRef
    .collection("students")
    .doc(studentId);

final studentDoc = await studentRef.get();

if (studentDoc.exists) {
  final studentData = studentDoc.data()!;

  if (studentData["attendanceFinalStatus"] !=
      "Present (Late)") {
    await studentRef.update({
      "lateStatus": "Approved",
      "attendanceFinalStatus":
          "Present (Late)",
    });

    await attendanceRef.update({
      "presentCount":
          FieldValue.increment(1),
      "absentCount":
          FieldValue.increment(-1),
    });
  }
}
//  final attendanceQuery = await FirebaseFirestore.instance
//     .collection("attendance")
//     .where("studentId", isEqualTo: studentId)
//     .where("date", isEqualTo: date)
//     .get();

// // ✅ UPDATE IF EXISTS
// if (attendanceQuery.docs.isNotEmpty) {
//   for (var doc in attendanceQuery.docs) {
//     await doc.reference.update({
//       "status": "Present (Approved)",
//     });
//   }
// }

// // ❗ CREATE IF NOT EXISTS
// else {
//   await FirebaseFirestore.instance.collection("attendance").add({
//     "studentId": studentId,
//     "studentName": data["studentName"],
//     "registerNumber": "",
//     "status": "Present (Approved)",
//     "date": date,
//     "class": data["className"], // 👈 IMPORTANT FIX HERE
//     "department": data["department"],
//     "presentCount": 1,
//     "absentCount": 0,
//     "totalStudents": 1,
//   });
// }

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text("Approved & Attendance Updated")),
  );
}

  // ❌ REJECT
  Future<void> rejectRequest(String docId, Map<String, dynamic> data) async {
  // 🔥 STEP 10.5 → prevent double processing
  if (data["status"] != "Pending") {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Request already processed"),
      ),
    );
    return;
  }

  // 🔥 STEP 10.4 → update reject status
  await FirebaseFirestore.instance
      .collection("late_requests")
      .doc(docId)
      .update({
    "status": "Rejected",
    "lateStatus": "Rejected",
  });

  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text("Request Rejected")),
  );
}
}