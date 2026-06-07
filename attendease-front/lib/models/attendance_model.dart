class StudentAttendance {
  final String studentId;
  final String studentName;
  final String status; // Present / Absent
  final String registerNumber;
final String attendanceFinalStatus;
  StudentAttendance({
    required this.studentId,
    required this.studentName,
    required this.status,
    required this.registerNumber,
    required this.attendanceFinalStatus,
  });

  Map<String, dynamic> toMap() {
    return {
      'studentId': studentId,
      'studentName': studentName,
      'status': status,
      'registerNumber': registerNumber,
      'attendanceFinalStatus': attendanceFinalStatus,
    };
  }

  factory StudentAttendance.fromMap(Map<String, dynamic> map) {
    // return StudentAttendance(
    //   studentId: map['studentId'] ?? '',
    //   studentName: map['studentName'] ?? '',
    //   status: map['status'] ?? 'Absent',
    //   registerNumber: map['registerNumber'] ?? '',
    // );
    return StudentAttendance(
  studentId: map['studentId'] ?? '',
  studentName: map['studentName'] ?? '',
  status: map['status'] ?? 'Absent',
  registerNumber: map['registerNumber'] ?? '',
  attendanceFinalStatus:
      map['attendanceFinalStatus'] ?? 'Absent',
);
  }
}

class AttendanceModel {
  final String attendanceId;
  final String date;
  final String department;
  final String className;

  final int totalStudents;
  final int presentCount;
  final int absentCount;

  final List<StudentAttendance> students;

  AttendanceModel({
    required this.attendanceId,
    required this.date,
    required this.department,
    required this.className,
    required this.totalStudents,
    required this.presentCount,
    required this.absentCount,
    required this.students,
  });

  Map<String, dynamic> toMap() {
    return {
      'attendanceId': attendanceId,
      'date': date,
      'department': department,
      'class': className,
      'totalStudents': totalStudents,
      'presentCount': presentCount,
      'absentCount': absentCount,
    };
  }

  factory AttendanceModel.fromMap(
    Map<String, dynamic> map,
    String docId,
    List<StudentAttendance> students,
  ) {
    return AttendanceModel(
      attendanceId: docId,
      date: map['date'] ?? '',
      department: map['department'] ?? '',
      className: map['class'] ?? '',
      totalStudents: map['totalStudents'] ?? 0,
      presentCount: map['presentCount'] ?? 0,
      absentCount: map['absentCount'] ?? 0,
      students: students,
    );
  }
}