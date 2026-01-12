import 'dart:convert';
import 'package:demotodo/models/student_model.dart';
// import 'package:demotodo/models/task_model.dart';
import 'package:http/http.dart' as http;

class StudentsService {
  static const baseUrl = "http://10.0.2.2:7000/student";
  static Future<List<StudentModel>> fetchData() async {
    final response = await http.get(
      Uri.parse("$baseUrl/get/"),
      headers: {"Content-Type": "application/json"},
    );
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => StudentModel.fromJson(e)).toList();
    }
    throw Exception("error occured");
  }

  static Future<void> createStudent(String name, String department) async {
    await http.post(
      Uri.parse("$baseUrl/post/"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"name": name, "department": department}),
    );
  }

  static Future<void> updateStudent(
    int id,
    String name,
    String department,
  ) async {
    await http.put(
      Uri.parse("$baseUrl/update/$id/"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"name": name, "department": department}),
    );
  }

  static Future<void> deleteStudent(int id) async {
    await http.delete(
      Uri.parse("$baseUrl/delete/$id/"),
      headers: {"Content-type": "application/json"},
    );
  }
}
