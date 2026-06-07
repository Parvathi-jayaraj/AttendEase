class StudentModel {
  final String studentId;
  final String name;
  final String registerNumber;
  final String department;
  final String className;
  final List<String> faceImages;
  final List<List<double>> faceEmbeddings;
  final DateTime createdAt;

  StudentModel({
    required this.studentId,
    required this.name,
    required this.registerNumber,
    required this.department,
    required this.className,
    required this.faceImages,
    required this.faceEmbeddings,
    required this.createdAt,
  });

  // Convert Firestore Map → StudentModel
  factory StudentModel.fromMap(Map<String, dynamic> map) {
    return StudentModel(
      studentId: map['studentId'] ?? '',
      name: map['name'] ?? '',
      registerNumber: map['registerNumber'] ?? '',
      department: map['department'] ?? '',
      className: map['className'] ?? '',
      faceImages: List<String>.from(map['faceImages'] ?? []),
    faceEmbeddings: [
  List<double>.from(
    ((map['faceEmbeddings']?['embedding1']) ?? [])
        .map((e) => (e as num).toDouble()),
  ),
  List<double>.from(
    ((map['faceEmbeddings']?['embedding2']) ?? [])
        .map((e) => (e as num).toDouble()),
  ),
  List<double>.from(
    ((map['faceEmbeddings']?['embedding3']) ?? [])
        .map((e) => (e as num).toDouble()),
  ),
  List<double>.from(
    ((map['faceEmbeddings']?['embedding4']) ?? [])
        .map((e) => (e as num).toDouble()),
  ),
],
      createdAt: map['createdAt'] != null
    ? DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now()
    : DateTime.now(),
    );
  }

  // Convert StudentModel → Firestore Map
  Map<String, dynamic> toMap() {
    return {
      'studentId': studentId,
      'name': name,
      'registerNumber': registerNumber,
      'department': department,
      'className': className,
      'faceImages': faceImages,
      'faceEmbeddings': {
  'embedding1': faceEmbeddings.isNotEmpty
      ? faceEmbeddings[0]
      : [],

  'embedding2': faceEmbeddings.length > 1
      ? faceEmbeddings[1]
      : [],

  'embedding3': faceEmbeddings.length > 2
      ? faceEmbeddings[2]
      : [],

  'embedding4': faceEmbeddings.length > 3
      ? faceEmbeddings[3]
      : [],
},
      'createdAt': createdAt.toIso8601String(),
    };
  }
}