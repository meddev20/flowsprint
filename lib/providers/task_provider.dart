import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/models.dart';
import 'settings_provider.dart';
import '../services/storage_service.dart';

final taskProvider = StateNotifierProvider<TaskNotifier, List<Task>>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return TaskNotifier(storage);
});

final selectedTaskProvider = StateProvider<Task?>((ref) => null);

class TaskNotifier extends StateNotifier<List<Task>> {
  final StorageService _storage;

  TaskNotifier(this._storage) : super([]) {
    loadTasks();
  }

  Future<void> loadTasks() async {
    state = await _storage.getTasks();
  }

  Future<void> addTask(String title) async {
    final task = Task(title: title, createdAt: DateTime.now());
    await _storage.addTask(task);
    await loadTasks();
  }

  Future<void> toggleTaskCompletion(Task task) async {
    final updatedTask = task.copyWith(isCompleted: !task.isCompleted);
    await _storage.updateTask(updatedTask);
    await loadTasks();
  }

  Future<void> deleteTask(int id) async {
    await _storage.deleteTask(id);
    await loadTasks();
  }
}
