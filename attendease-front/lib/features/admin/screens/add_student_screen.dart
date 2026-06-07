
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../../models/student_model.dart';
import '../../../services/student_service.dart';

class AddStudentScreen extends StatefulWidget {
  const AddStudentScreen({super.key});

  @override
  State<AddStudentScreen> createState() => _AddStudentScreenState();
}

class _AddStudentScreenState extends State<AddStudentScreen> {
  final _formKey = GlobalKey<FormState>();
  final StudentService _studentService = StudentService();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController regNoController = TextEditingController();

  String? selectedDepartment;
  String? selectedClass;

  final List<String> departments = ["CSD", "Civil", "AEI", "Mech"];
  final List<String> classes = ["S1", "S2", "S3", "S4", "S5", "S6", "S7", "S8"];

  bool isLoading = false;

  File? _faceImage1;
  File? _faceImage2;
  File? _faceImage3;
  File? _faceImage4;
  bool isUploadingFace = false;
  List<List<double>> faceEmbeddings = [];

  // =========================
  // VALIDATION (optional strict format)
  // =========================
  bool isValidRegisterNumber(String regNo) {
    final regex = RegExp(r'^[A-Z]{3}[0-9]{2}[A-Z]{2}[0-9]{3}$');
    return regex.hasMatch(regNo);
  }

  // =========================
  // ADD STUDENT
  // =========================
  Future<void> _addStudent() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedDepartment == null || selectedClass == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select Department and Class")),
      );
      return;
    }

    
    if (faceEmbeddings.length != 4)
    {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Generate all 4 embeddings first"),
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      String id = const Uuid().v4();

      StudentModel student = StudentModel(
        studentId: id,
        name: nameController.text.trim(),
        registerNumber: regNoController.text.trim(),
        department: selectedDepartment!,
        className: selectedClass!,
        faceImages: [
  _faceImage1!.path,
  _faceImage2!.path,
  _faceImage3!.path,
  _faceImage4!.path,
],
    
        faceEmbeddings: faceEmbeddings,
        createdAt: DateTime.now(),
      );
print(student.toMap());
      await _studentService.addStudent(student);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Student Added Successfully")),
      );

      // reset
      nameController.clear();
      regNoController.clear();
      setState(() {
        selectedDepartment = null;
        selectedClass = null;
        _faceImage1 = null;
_faceImage2 = null;
_faceImage3 = null;
_faceImage4 = null;

faceEmbeddings.clear();
      });

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    setState(() {
      isLoading = false;
    });
  }


  // =========================
  // GENERATE EMBEDDING
  // =========================
    Future<List<double>?> _generateEmbedding(File imageFile) async {
  try {
    var request = http.MultipartRequest(
      'POST',
      Uri.parse(
        'http://10.34.136.28:5000/generate-embedding',
      ),
    );

    request.files.add(
      await http.MultipartFile.fromPath(
        'image',
        imageFile.path,
      ),
    );

    var response = await request.send();

    var responseBody =
        await response.stream.bytesToString();

    final data = jsonDecode(responseBody);

    return List<double>.from(
      data['embedding'].map(
        (e) => (e as num).toDouble(),
      ),
    );
  } catch (e) {
    debugPrint("Embedding Error: $e");
    return null;
  }
}
Future<void> generateAllEmbeddings() async {
  
  if (faceEmbeddings.length == 4) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text(
        "Embeddings already generated",
      ),
    ),
  );
  return;
}

  setState(() {
    isUploadingFace = true;
  });

  try {
    faceEmbeddings.clear();

    final images = [
      _faceImage1!,
      _faceImage2!,
      _faceImage3!,
      _faceImage4!,
    ];

    for (File image in images) {
      final embedding = await _generateEmbedding(image);

      if (embedding == null) {
        throw Exception("Failed to generate embedding");
      }

      faceEmbeddings.add(embedding);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("4 Face Embeddings Generated"),
      ),
    );

    print("Embeddings Count: ${faceEmbeddings.length}");

    if (faceEmbeddings.isNotEmpty) {
      print("Embedding Size: ${faceEmbeddings[0].length}");
    }
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Error: $e"),
      ),
    );
  }

  setState(() {
    isUploadingFace = false;
  });
}
 

  /////////////////////
  final ImagePicker _picker = ImagePicker();

Future<ImageSource?> _selectImageSource() async {
  return await showDialog<ImageSource>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text("Select Image Source"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text("Camera"),
              onTap: () {
                Navigator.pop(context, ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text("Gallery"),
              onTap: () {
                Navigator.pop(context, ImageSource.gallery);
              },
            ),
          ],
        ),
      );
    },
  );
}

//////////////////////
  Future<void> _pickFaceImage(int slot) async {
  final source = await _selectImageSource();

  if (source == null) return;

  final XFile? image = await _picker.pickImage(
    source: source,
    imageQuality: 85,
  );

  if (image == null) return;

  setState(() {
    switch (slot) {
      case 1:
        _faceImage1 = File(image.path);
        break;

      case 2:
        _faceImage2 = File(image.path);
        break;

      case 3:
        _faceImage3 = File(image.path);
        break;

      case 4:
        _faceImage4 = File(image.path);
        break;
    }
  });
}

Widget _buildFaceSlot({
  required String title,
  required File? image,
  required int slot,
}) {
  return Card(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          GestureDetector(
            onTap: () => _pickFaceImage(slot),
            child: Container(
              height: 120,
              width: 120,
              decoration: BoxDecoration(
                border: Border.all(),
              ),
              child: image != null
                  ? Image.file(
                      image,
                      fit: BoxFit.cover,
                    )
                  : const Icon(
                      Icons.add_a_photo,
                      size: 40,
                    ),
            ),
          ),

          const SizedBox(height: 8),

          ElevatedButton(
            onPressed: () => _pickFaceImage(slot),
            child: const Text("Capture / Select"),
          ),
        ],
      ),
    ),
  );
}

  @override
  void dispose() {
    nameController.dispose();
    regNoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Add Student"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [

              // NAME
              TextFormField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: "Student Name",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? "Enter student name"
                        : null,
              ),

              const SizedBox(height: 15),

              // REGISTER NUMBER
              TextFormField(
                controller: regNoController,
                decoration: const InputDecoration(
                  labelText: "Register Number",
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? "Enter register number"
                        : null,
              ),

              const SizedBox(height: 15),

              // DEPARTMENT
              DropdownButtonFormField<String>(
                value: selectedDepartment,
                decoration: const InputDecoration(
                  labelText: "Department",
                  border: OutlineInputBorder(),
                ),
                items: departments
                    .map((d) => DropdownMenuItem(
                          value: d,
                          child: Text(d),
                        ))
                    .toList(),
                onChanged: (value) =>
                    setState(() => selectedDepartment = value),
                validator: (value) =>
                    value == null ? "Select department" : null,
              ),

              const SizedBox(height: 15),

              // CLASS
              DropdownButtonFormField<String>(
                value: selectedClass,
                decoration: const InputDecoration(
                  labelText: "Class",
                  border: OutlineInputBorder(),
                ),
                items: classes
                    .map((c) => DropdownMenuItem(
                          value: c,
                          child: Text(c),
                        ))
                    .toList(),
                onChanged: (value) =>
                    setState(() => selectedClass = value),
                validator: (value) =>
                    value == null ? "Select class" : null,
              ),

              const SizedBox(height: 20),

              
              _buildFaceSlot(
  title: "Face Image 1",
  image: _faceImage1,
  slot: 1,
),

_buildFaceSlot(
  title: "Face Image 2",
  image: _faceImage2,
  slot: 2,
),

_buildFaceSlot(
  title: "Face Image 3",
  image: _faceImage3,
  slot: 3,
),

_buildFaceSlot(
  title: "Face Image 4",
  image: _faceImage4,
  slot: 4,
),

              const SizedBox(height: 10),

              
  ElevatedButton(
  onPressed: isUploadingFace
      ? null
      : generateAllEmbeddings,
                child: isUploadingFace
                    ? const CircularProgressIndicator()
                    : const Text("Generate Face Embeddings"),
              ),

              const SizedBox(height: 25),

              // ADD STUDENT
              isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _addStudent,
                        child: const Text("Add Student"),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}