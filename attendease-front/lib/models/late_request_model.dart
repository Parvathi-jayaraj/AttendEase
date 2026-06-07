import 'package:cloud_firestore/cloud_firestore.dart';

class LateRequestModel {
  final String requestId;
  final String studentId;
  final String studentName;
  final String department;
  final String className;
  final String date;
  final String facultyId;
  final String facultyName;
  final String reason;
  final String status;
  final Timestamp createdAt;

  LateRequestModel({
    required this.requestId,
    required this.studentId,
    required this.studentName,
    required this.department,
    required this.className,
    required this.date,
    required this.facultyId,
    required this.facultyName,
    required this.reason,
    this.status = 'Pending',
    required this.createdAt,
  });

  factory LateRequestModel.fromMap(Map<String, dynamic> map) {
    return LateRequestModel(
      requestId: map['requestId'] ?? '',
      studentId: map['studentId'] ?? '',
      studentName: map['studentName'] ?? '',
      department: map['department'] ?? '',
      className: map['className'] ?? '',
      date: map['date'] ?? '',
      facultyId: map['facultyId'] ?? '',
      facultyName: map['facultyName'] ?? '',
      reason: map['reason'] ?? '',
      status: map['status'] ?? 'Pending',
      createdAt: map['createdAt'] ?? Timestamp.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'requestId': requestId,
      'studentId': studentId,
      'studentName': studentName,
      'department': department,
      'className': className,
      'date': date,
      'facultyId': facultyId,
      'facultyName': facultyName,
      'reason': reason,
      'status': status,
      'createdAt': createdAt,
    };
  }
}
