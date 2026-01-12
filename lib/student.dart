import 'package:flutter/material.dart';
import 'package:demotodo/models/student_model.dart';
import 'package:demotodo/service/studentservice.dart';

class StudentDetail extends StatefulWidget {
  const StudentDetail({super.key});

  @override
  State<StudentDetail> createState() => _StudentDetail();
}

class _StudentDetail extends State<StudentDetail> {
  List<StudentModel> students = [];

  final TextEditingController nameController = TextEditingController();
  final TextEditingController departmentController = TextEditingController();

  int? editIndex;
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    fetchStudents();
  }

  Future<void> fetchStudents() async {
    setState(() => isLoading = true);
    students = await StudentsService.fetchData();
    setState(() => isLoading = false);
  }

  Future<void> saveStudent() async {
    if (nameController.text.isEmpty || departmentController.text.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("All fields required")));
      return;
    }

    if (editIndex == null) {
      await StudentsService.createStudent(
        nameController.text,
        departmentController.text,
      );
    } else {
      await StudentsService.updateStudent(
        students[editIndex!].id,
        nameController.text,
        departmentController.text,
      );
      editIndex = null;
    }

    nameController.clear();
    departmentController.clear();
    fetchStudents();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.purpleAccent,
      appBar: AppBar(
        backgroundColor: Colors.purpleAccent,
        title: const Text("Student", style: TextStyle(color: Colors.white)),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            CustomTextField(label: "Name", controller: nameController),
            const SizedBox(height: 10),
            CustomTextField(
              label: "Department",
              controller: departmentController,
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: saveStudent,
              child: Text(editIndex == null ? "Add" : "Update"),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      itemCount: students.length,
                      itemBuilder: (context, index) {
                        final s = students[index];
                        return Card(
                          child: ListTile(
                            title: Text(s.name),
                            subtitle: Text(s.department),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit),
                                  onPressed: () {
                                    setState(() {
                                      editIndex = index;
                                      nameController.text = s.name;
                                      departmentController.text = s.department;
                                    });
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: () async {
                                    await StudentsService.deleteStudent(s.id);
                                    fetchStudents();
                                  },
                                ),
                              ],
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

class CustomTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;

  const CustomTextField({
    super.key,
    required this.label,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}
