import 'dart:convert';
import 'package:demotodo/models/task_model.dart';
import 'package:http/http.dart' as http;

class TodoService {
  static const baseUrl = "http://10.0.2.2:8000/api/tasks";
  static Future<List<TaskModel>> fetchData() async {
    final response = await http.get(
      Uri.parse("$baseUrl/get"),
      headers: {"Content-Type": "application/json"},
    );
    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => TaskModel.fromJson(e)).toList();
    }
    throw Exception("error occured");
  }

  static Future<void> createTask(String title, String description) async {
    await http.post(
      Uri.parse("$baseUrl/post/"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"title": title, "description": description}),
    );
  }

  static Future<void> updateTask(
    int id,
    String title,
    String description,
  ) async {
    await http.put(
      Uri.parse("$baseUrl/update/$id/"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"title": title, "description": description}),
    );
  }

  static Future<void> deleteTask(int id) async {
    await http.delete(
      Uri.parse("$baseUrl/delete/$id/"),
      headers: {"Content-type": "application/json"},
    );
  }
}
