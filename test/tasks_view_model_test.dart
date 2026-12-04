import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  test('Una consulta sin tareas termina en estado vacío', () async {
    final model = TasksViewModel(FakeTaskRepository());
    addTearDown(model.dispose);

    await model.loadTasks();

    expect(model.tasks, isEmpty);
    expect(model.isEmpty, isTrue);
    expect(model.isLoading, isFalse);
    expect(model.errorMessage, isNull);
  });

  test(
    'Un fallo termina la carga y conserva el mensaje del repositorio',
    () async {
      const failure = TaskFailure('Revisa tu conexión a internet.');
      final model = TasksViewModel(
        FakeTaskRepository(beforeLoad: () async => throw failure),
      );
      addTearDown(model.dispose);

      await model.loadTasks();

      expect(model.tasks, isEmpty);
      expect(model.isLoading, isFalse);
      expect(model.isEmpty, isFalse);
      expect(model.errorMessage, failure.message);
    },
  );
}
