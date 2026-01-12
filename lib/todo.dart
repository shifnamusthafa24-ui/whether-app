import 'package:demotodo/service/apiservice.dart';
import 'package:demotodo/models/task_model.dart';
import 'package:flutter/material.dart';

class TodoList extends StatefulWidget {
  const TodoList({super.key});

  @override
  State<TodoList> createState() => _TodoList();
}

class _TodoList extends State<TodoList> {
  List<TaskModel> taskItem = [];
  TextEditingController taskNameController = TextEditingController();
  TextEditingController descriptionController = TextEditingController();
  int? editField;

  @override
  void initState() {
    super.initState();
    fetchTask();
  }

  Future<void> fetchTask() async {
    taskItem = await TodoService.fetchData();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF6f50ff),
        toolbarHeight: 100,
        centerTitle: true,
        title: const Text(
          "Todo",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Create Todo List",
              style: TextStyle(
                color: Color(0xFF545454),
                fontWeight: FontWeight.bold,
                fontSize: 22,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              style: const TextStyle(color: Colors.black),
              controller: taskNameController,
              decoration: InputDecoration(
                filled: true,
                fillColor: Color(0xFFf2f2f2),
                border: UnderlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                labelText: "Enter a task",
                labelStyle: TextStyle(color: Color(0xFFc7c7c7)),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: descriptionController,
              decoration: InputDecoration(
                filled: true,
                fillColor: const Color(0xFFf2f2f2),
                border: UnderlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                labelText: "Enter a description",
                labelStyle: TextStyle(color: Color(0xFFc7c7c7)),
              ),
            ),
            const SizedBox(height: 25),
            FilledButton.tonal(
              onPressed: () async {
                if (taskNameController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Please enter a task name")),
                  );
                  return;
                }

                if (editField == null) {
                  await TodoService.createTask(
                    taskNameController.text,
                    descriptionController.text,
                  );
                  await fetchTask();
                } else {
                  await TodoService.updateTask(
                    taskItem[editField!].id!,
                    taskNameController.text,
                    descriptionController.text,
                  );

                  // taskItem[editField!] = TaskModel(
                  //  title:  taskNameController.text.trim(),
                  // description:   descriptionController.text.trim(),
                  // );
                  editField = null;
                  await fetchTask();
                }

                taskNameController.clear();
                descriptionController.clear();
              },
              style: FilledButton.styleFrom(
                minimumSize: Size(double.infinity, 60),
                backgroundColor: Color(0xFF6f50ff),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: editField != null
                  ? Text('update Task', style: TextStyle(color: Colors.white))
                  : Text('add Task', style: TextStyle(color: Colors.white)),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: taskItem.isEmpty
                  ? const Center(child: Text("Your task list is empty"))
                  : ListView.separated(
                      itemCount: taskItem.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final task = taskItem[index];
                        return Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.black12,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ListTile(
                            title: Text(task.title ?? ""),
                            subtitle: Text(task.description ?? ""),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  onPressed: () async {
                                    setState(() {
                                      editField = index;
                                      taskNameController.text = task.title;
                                      descriptionController.text =
                                          task.description;
                                    });
                                  },
                                  icon: Icon(Icons.edit),
                                ),
                                IconButton(
                                  onPressed: () async {
                                    await TodoService.deleteTask(
                                      taskItem[index].id!,
                                    );
                                    await fetchTask();
                                  },
                                  icon: Icon(Icons.delete),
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
