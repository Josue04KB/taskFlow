import 'package:taskflow/features/tasks/data/task_repository.dart';
import 'package:taskflow/features/tasks/domain/task.dart';

class FakeTaskRepository implements TaskRepository {
  FakeTaskRepository({List<Task> tasks = const [], this.beforeLoad})
    : _tasks = List.of(tasks),
      _nextId = tasks.fold(0, (max, task) => task.id > max ? task.id : max) + 1;

  final Future<void> Function()? beforeLoad;
  final List<Task> _tasks;
  int _nextId;

  @override
  Future<List<Task>> getTasks() async {
    await beforeLoad?.call();
    return List.of(_tasks);
  }

  @override
  void save(Task task) {
    final index = _tasks.indexWhere((item) => item.id == task.id);
    if (index >= 0) _tasks[index] = task;
  }

  @override
  Future<Task> createTask(
    String title,
    String description,
    String priority, {
    DateTime? dueDate,
  }) async {
    final task = Task(
      id: _nextId++,
      title: title,
      description: description,
      priority: priority,
      isCompleted: false,
      userId: 1,
      dueDate: dueDate,
    );
    _tasks.add(task);
    return task;
  }

  @override
  Future<void> updateTask(Task task) async => save(task);

  @override
  Future<void> deleteTask(int id) async {
    _tasks.removeWhere((task) => task.id == id);
  }
}
