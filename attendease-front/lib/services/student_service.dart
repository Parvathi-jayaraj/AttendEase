
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/student_model.dart';

class StudentService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final String collection = "students";

  Future<void> addStudent(StudentModel student) async {
    try {
      await _firestore
          .collection(collection)
          .doc(student.studentId)
          .set(student.toMap());
    } catch (e) {
      throw Exception("Failed to add student: $e");
    }
  }

  Stream<List<StudentModel>> getStudents({
    String? department,
    String? className,
  }) {
    Query query = _firestore.collection(collection);

    if (department != null) {
      query = query.where('department', isEqualTo: department);
    }

    if (className != null) {
      query = query.where('className', isEqualTo: className);
    }

    return query.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return StudentModel.fromMap(doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  Future<void> deleteStudent(String studentId) async {
    try {
      await _firestore.collection(collection).doc(studentId).delete();
    } catch (e) {
      throw Exception("Failed to delete student: $e");
    }
  }

  Stream<List<StudentModel>> searchStudents(String query) {
    return _firestore.collection(collection).snapshots().map((snapshot) {
      final students = snapshot.docs.map((doc) {
        return StudentModel.fromMap(doc.data() as Map<String, dynamic>);
      }).toList();

      return students.where((student) {
        final nameLower = student.name.toLowerCase();
        final regLower = student.registerNumber.toLowerCase();
        final searchLower = query.toLowerCase();

        return nameLower.contains(searchLower) ||
               regLower.contains(searchLower);
      }).toList();
    });
  }
}