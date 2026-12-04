import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/features/tasks/presentation/task_form_screen.dart';
import 'package:taskflow/features/tasks/presentation/task_list_screen.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  testWidgets('Guardar exige un título aunque la descripción sea válida', (
    tester,
  ) async {
    final repository = FakeTaskRepository();
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => TasksViewModel(repository),
        child: const MaterialApp(home: TaskFormScreen()),
      ),
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Descripción'),
      'Revisar el avance del codelab.',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Escribe un título para la tarea.'), findsOneWidget);
    expect(find.byType(TaskFormScreen), findsOneWidget);
    expect(await repository.getTasks(), isEmpty);
  });

  testWidgets('La lista pasa de carga a estado vacío', (tester) async {
    final response = Completer<void>();
    final repository = FakeTaskRepository(beforeLoad: () => response.future);
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => TasksViewModel(repository)..loadTasks(),
        child: const MaterialApp(home: TaskListScreen()),
      ),
    );

    final spinner = find.byType(CircularProgressIndicator);
    final emptyMessage = find.text('Todavía no hay tareas para mostrar.');
    expect(spinner, findsOneWidget);
    expect(emptyMessage, findsNothing);

    response.complete();
    await tester.pumpAndSettle();

    expect(spinner, findsNothing);
    expect(emptyMessage, findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, 'Actualizar'), findsOneWidget);
    expect(find.text('Reintentar'), findsNothing);
  });
}
