import 'package:flutter/foundation.dart';

import '../../../core/task_failure.dart';
import '../data/task_repository.dart';
import '../domain/task.dart';

class TasksViewModel extends ChangeNotifier {
  TasksViewModel(this._repository);

  final TaskRepository _repository;
  List<Task> _tasks = [];
  bool _isLoading = false;
  bool _isWriting = false;
  String? _errorMessage;
  bool _disposed = false;

  List<Task> get tasks => List.unmodifiable(_tasks);
  bool get isLoading => _isLoading;
  bool get isWriting => _isWriting;
  bool get isBusy => _isLoading || _isWriting;
  String? get errorMessage => _errorMessage;
  bool get isEmpty => !_isLoading && _errorMessage == null && _tasks.isEmpty;

  Future<void> loadTasks() async {
    if (isBusy || _disposed) return;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tasks = await _repository.getTasks();
    } on TaskFailure catch (failure) {
      _tasks = [];
      _errorMessage = failure.message;
    } catch (error) {
      _tasks = [];
      _errorMessage = 'Ocurrió un problema inesperado.';
      debugPrint('Error inesperado al cargar tareas: $error');
    } finally {
      _isLoading = false;
      if (!_disposed) notifyListeners();
    }
  }

  Task? findTask(int? id) {
    for (final task in _tasks) {
      if (task.id == id) return task;
    }
    return null;
  }

  void toggleCompleted(int id) {
    if (isBusy || _disposed) return;
    final task = findTask(id);
    if (task == null) return;

    final updated = task.copyWith(isCompleted: !task.isCompleted);
    _repository.save(updated);
    _replaceTask(updated);
    notifyListeners();
  }

  Future<void> createTask(
    String title,
    String description,
    String priority, {
    DateTime? dueDate,
  }) => _write(() async {
    final task = await _repository.createTask(
      title,
      description,
      priority,
      dueDate: dueDate,
    );
    _tasks = [..._tasks, task];
    _errorMessage = null;
  });

  Future<void> updateTask(Task task) => _write(() async {
    await _repository.updateTask(task);
    _replaceTask(task);
  });

  Future<void> deleteTask(int id) => _write(() async {
    await _repository.deleteTask(id);
    _tasks = [
      for (final task in _tasks)
        if (task.id != id) task,
    ];
  });

  void _replaceTask(Task updated) {
    _tasks = [
      for (final item in _tasks) item.id == updated.id ? updated : item,
    ];
  }

  Future<void> _write(Future<void> Function() operation) async {
    if (isBusy || _disposed) {
      throw StateError('Hay otra operación en curso.');
    }

    _isWriting = true;
    notifyListeners();
    try {
      await operation();
    } catch (error) {
      if (error is! TaskFailure) debugPrint('Error al guardar tareas: $error');
      rethrow;
    } finally {
      _isWriting = false;
      if (!_disposed) notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
