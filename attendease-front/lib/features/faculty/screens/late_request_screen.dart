import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../models/late_request_model.dart';
import '../../../services/late_request_service.dart';
import 'package:flutter/material.dart';
import '../../../models/attendance_model.dart';
import '../../../services/attendance_service.dart';

class LateRequestScreen extends StatefulWidget {
  final String department;
  final String selectedClass;
  final DateTime selectedDate;

  const LateRequestScreen({
    super.key,
    required this.department,
    required this.selectedClass,
    required this.selectedDate,
  });

  @override
  State<LateRequestScreen> createState() =>
      _LateRequestScreenState();
}

class _LateRequestScreenState extends State<LateRequestScreen> {
  final AttendanceService _attendanceService =
      AttendanceService();
  final LateRequestService _lateRequestService =
      LateRequestService();

  // Set<String> pendingStudentIds = {};

Set<String> pendingStudentIds = {};
Set<String> approvedStudentIds = {};
Set<String> rejectedStudentIds = {};  bool isLoading = true;

  List<StudentAttendance> absentStudents = [];

  String get formattedDate {
    return "${widget.selectedDate.year}-"
        "${widget.selectedDate.month.toString().padLeft(2, '0')}-"
        "${widget.selectedDate.day.toString().padLeft(2, '0')}";
  }

  @override
  void initState() {
    super.initState();
    loadAbsentStudents();
  }

  // Future<void> loadPendingRequests() async {
  //   final snapshot = await FirebaseFirestore.instance
  //       .collection('late_requests')
  //       .where('status', isEqualTo: 'Pending')
  //       .where('date', isEqualTo: formattedDate)
  //       .get();

  //   pendingStudentIds = snapshot.docs
  //       .map((doc) => doc['studentId'].toString())
  //       .toSet();
  // }
  Future<void> loadPendingRequests() async {
  final snapshot = await FirebaseFirestore.instance
      .collection('late_requests')
      .where('date', isEqualTo: formattedDate)
      .get();

  pendingStudentIds.clear();
  approvedStudentIds.clear();
  rejectedStudentIds.clear();

  for (var doc in snapshot.docs) {
    final status = doc['status'];
    final studentId = doc['studentId'].toString();

    if (status == 'Pending') {
      pendingStudentIds.add(studentId);
    } else if (status == 'Approved') {
      approvedStudentIds.add(studentId);
    } else if (status == 'Rejected') {
      rejectedStudentIds.add(studentId);
    }
  }
}

  Future<void> loadAbsentStudents() async {
    try {
      setState(() {
        isLoading = true;
        absentStudents = [];
        pendingStudentIds.clear();
      });

      final students =
          await _attendanceService.getAbsentStudents(
        department: widget.department,
        className: widget.selectedClass,
        date: formattedDate,
      );

      await loadPendingRequests();

      setState(() {
        absentStudents = students;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load absentees: $e'),
        ),
      );
    }
  }

  Future<void> showReasonDialog(StudentAttendance student) async {
    final reasonController = TextEditingController();
            bool dialogLoading = false;

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {

            return AlertDialog(
              title: const Text('Reason for Late Arrival'),
              content: TextField(
                controller: reasonController,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Enter reason',
                  border: OutlineInputBorder(),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: dialogLoading
                      ? null
                      : () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: dialogLoading
                      ? null
                      : () async {
                          final reason =
                              reasonController.text.trim();

                          if (reason.isEmpty) {
                            ScaffoldMessenger.of(context)
                                .showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'Please enter a reason'),
                              ),
                            );
                            return;
                          }

                          setDialogState(() {
                            dialogLoading = true;
                          });

                          try {
                            final alreadyExists =
                                await _lateRequestService
                                    .checkExistingRequest(
                              studentId: student.studentId,
                              date: formattedDate,
                            );

                            if (alreadyExists) {
                              setDialogState(() {
                                dialogLoading = false;
                              });

                              Navigator.pop(context);

                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                const SnackBar(
                                  content: Text(
                                      'Request already sent.'),
                                ),
                              );
                              return;
                            }

                            final request = LateRequestModel(
                              requestId: DateTime.now()
                                  .millisecondsSinceEpoch
                                  .toString(),
                              studentId: student.studentId,
                              studentName: student.studentName,
                              department: widget.department,
                              className: widget.selectedClass,
                              date: formattedDate,
                              facultyId: 'facultyId',
                              facultyName: 'Faculty',
                              reason: reason,
                              status: 'Pending',
                              createdAt: Timestamp.now(),
                            );

                            await _lateRequestService
                                .createLateRequest(request);

                            await loadPendingRequests();

                            if (!mounted) return;

                            Navigator.pop(context);

                            ScaffoldMessenger.of(context)
                                .showSnackBar(
                              const SnackBar(
                                content: Text(
                                    'Request submitted successfully'),
                              ),
                            );

                            setState(() {});
                          } catch (e) {
                            setDialogState(() {
                              dialogLoading = false;
                            });

                            ScaffoldMessenger.of(context)
                                .showSnackBar(
                              SnackBar(
                                content:
                                    Text('Failed: $e'),
                              ),
                            );
                          }
                        },
                  child: const Text('Submit'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Late Requests (${formattedDate})',
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : absentStudents.isEmpty
              ? const Center(
                  child: Text('No absent students found'),
                )
              : ListView.builder(
                  itemCount: absentStudents.length,
                  itemBuilder: (context, index) {
                    final student = absentStudents[index];

                    // final hasPendingRequest =
                    //     pendingStudentIds.contains(
                    //   student.studentId,
                    // );
                    final hasPendingRequest =
    pendingStudentIds.contains(
  student.studentId,
);

final isApproved =
    approvedStudentIds.contains(
  student.studentId,
);

final isRejected =
    rejectedStudentIds.contains(
  student.studentId,
);

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              student.studentName,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              "Register Number: ${student.registerNumber}",
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                // onPressed: hasPendingRequest
                                //     ? null
                                //     : () => showReasonDialog(student),
                                onPressed:
    (hasPendingRequest ||
            isApproved ||
            isRejected)
        ? null
        : () => showReasonDialog(student),
                                // child: Text(
                                //   hasPendingRequest
                                //       ? 'Pending Request Sent'
                                //       : 'Request Late Approval',
                                // ),
                                child: Text(
  hasPendingRequest
      ? 'Pending Request Sent'
      : isApproved
          ? 'Approved by HOD'
          : isRejected
              ? 'Rejected by HOD'
              : 'Request Late Approval',
),
                              ),
                            )
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}