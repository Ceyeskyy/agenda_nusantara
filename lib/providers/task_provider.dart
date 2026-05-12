import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../helpers/db_helper.dart';

class TaskProvider with ChangeNotifier {
  List<Task> _tasks = [];

  List<Task> get tasks => _tasks;

  int get totalSelesai => _tasks.where((t) => t.isDone).length;
  int get totalBelumSelesai => _tasks.where((t) => !t.isDone).length;

  // Untuk grafik (tambahan)
  Map<String, int> get selesaiPerHari {
    final Map<String, int> result = {};
    final now = DateTime.now();
    for (int i = 6; i>=0; i--) {
      final day = now.subtract(Duration(days: i));
      final key = '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
      result[key] = _tasks.where((t) => t.isDone && t.dueDate == key).length;
    }
    return result;
  }

  Future<void> loadTasks() async {
    _tasks = await DbHelper.instance.getAllTasks();
    notifyListeners();
  }

  Future<void> addTask(Task task) async {
    await DbHelper.instance.insertTask(task);
    await loadTasks();
  }

  Future<void> toogleDone(Task task) async {
    await DbHelper.instance.updateDone(task.id!, !task.isDone);
    await loadTasks();
  }

  Future<void> deleteTask(int id) async {
    await DbHelper.instance.deleteTask(id);
    await loadTasks();
  }
}