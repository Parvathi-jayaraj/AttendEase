import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/attendance_model.dart';
class AttendanceService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // =========================
  // 1. FETCH STUDENTS
  // =========================
  Future<List<Map<String, dynamic>>> fetchStudentsForAttendance({
    required String department,
    required String className,
  }) async {
    try {
      final snapshot = await _firestore
          .collection('students')
          .where('department', isEqualTo: department)
          .where('className', isEqualTo: className)
          .get();

      return snapshot.docs.map((doc) {
        final d = doc.data();
        return {
          'studentId': doc.id,
          'name': d['name'] ?? '',
          'registerNumber': d['registerNumber'] ?? '',
        };
      }).toList();
    } catch (e) {
      throw Exception("Failed to fetch students: $e");
    }
  }

  // =========================
  // 2. SAVE ATTENDANCE
  // =========================
  Future<void> saveAttendance({
    required String department,
    required String className,
    required String date,
    required int totalStudents,
    required int presentCount,
    required int absentCount,
    required Map<String, String> attendanceStatus,
    required List<Map<String, dynamic>> students,
  }) async {
    try {
      final docId = "${date}_${department}_${className}";

      final attendanceRef =
          _firestore.collection('attendance').doc(docId);

      // MAIN DOCUMENT
      await attendanceRef.set({
        'date': date,
        'department': department,
        'class': className,
        'totalStudents': totalStudents,
        'presentCount': presentCount,
        'absentCount': absentCount,
        'attendanceId': docId,
      });

      // SUBCOLLECTION
      for (var student in students) {
        final studentId = student['studentId'];

        // await attendanceRef
        //     .collection('students')
        //     .doc(studentId)
        //     .set({
        //   'studentId': studentId,
        //   'studentName': student['name'],
        //   'status': attendanceStatus[studentId] ?? 'Present',
        //   'lateStatus': null, // Phase 6 hook
        // });
        final currentStatus = attendanceStatus[studentId] ?? 'Present';

await attendanceRef
    .collection('students')
    .doc(studentId)
    .set({
  'studentId': studentId,
  'studentName': student['name'],
  'status': currentStatus,

  // 🔥 NEW FIELD 1
  'lateStatus': 'None',

  // 🔥 NEW FIELD 2 (FINAL STATE TRACKER)
  'attendanceFinalStatus':
      currentStatus == 'Present'
          ? 'Present'
          : 'Absent',
});
      }
    } catch (e) {
      throw Exception("Failed to save attendance: $e");
    }
  }

//------------------------------
//Helper Method To AttendanceService
//------------------------------------

  Future<List<StudentAttendance>> getAbsentStudents({
  required String department,
  required String className,
  required String date,
}) async {
  final docId = "${date}_${department}_${className}";

  final snapshot = await _firestore
      .collection('attendance')
      .doc(docId)
      .collection('students')
      .where('status', isEqualTo: 'Absent')
      .get();

  return snapshot.docs
      .map(
        (doc) => StudentAttendance.fromMap(
          doc.data(),
        ),
      )
      .toList();
}

  // =========================
  // 3. GET ATTENDANCE HISTORY
  // =========================
  Future<Map<String, dynamic>?> getAttendanceHistory({
    required String department,
    required String className,
    required String date,
  }) async {
    try {
      final docId = "${date}_${department}_${className}";

      final doc = await _firestore
          .collection('attendance')
          .doc(docId)
          .get();

      if (!doc.exists) return null;

      final data = doc.data()!;

      final studentSnap = await _firestore
          .collection('attendance')
          .doc(docId)
          .collection('students')
          .get();

      final students = studentSnap.docs.map((d) {
        final s = d.data();
        return {
          'name': s['studentName'] ?? '',
          'status': s['status'] ?? 'Absent',
        };
      }).toList();

      return {
        'summary': data,
        'students': students,
      };
    } catch (e) {
      throw Exception("Failed to fetch attendance history: $e");
    }
  }
}