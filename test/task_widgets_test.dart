import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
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

  testWidgets('Combina y limpia filtros con texto grande sin volver a cargar', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 780);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetViewInsets);

    var loads = 0;
    final repository = FakeTaskRepository(
      beforeLoad: () async => loads++,
      tasks: const [
        Task(
          id: 1,
          title: 'Preparar entrega',
          description: '',
          priority: 'Media',
          isCompleted: false,
          userId: 1,
        ),
        Task(
          id: 2,
          title: 'Entrega enviada',
          description: '',
          priority: 'Media',
          isCompleted: true,
          userId: 1,
        ),
        Task(
          id: 3,
          title: 'Leer material',
          description: '',
          priority: 'Media',
          isCompleted: false,
          userId: 1,
        ),
      ],
    );
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => TasksViewModel(repository)..loadTasks(),
        child: MaterialApp(
          theme: ThemeData(platform: TargetPlatform.android),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: const TaskListScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final search = find.byType(TextField);
    final pending = find.byType(SwitchListTile);
    final clear = find.widgetWithText(TextButton, 'Limpiar filtros');
    final first = find.text('Preparar entrega');
    final completed = find.text('Entrega enviada');
    final other = find.text('Leer material');

    await tester.tap(pending);
    await tester.pumpAndSettle();
    expect(first, findsOneWidget);
    expect(completed, findsNothing);
    expect(other, findsOneWidget);
    await tester.tap(clear);
    await tester.pumpAndSettle();

    await tester.enterText(search, '  EnTrEgA  ');
    await tester.pumpAndSettle();
    expect(first, findsOneWidget);
    expect(completed, findsOneWidget);
    expect(other, findsNothing);

    await tester.tap(pending);
    await tester.pumpAndSettle();
    expect(first, findsOneWidget);
    expect(completed, findsNothing);
    expect(other, findsNothing);

    tester.view.viewInsets = const FakeViewPadding(bottom: 430);
    await tester.enterText(search, 'sin coincidencias');
    await tester.pumpAndSettle();
    expect(
      find.text('No hay resultados para estos filtros.', skipOffstage: false),
      findsOneWidget,
    );
    expect(find.text('Todavía no hay tareas para mostrar.'), findsNothing);
    expect(tester.takeException(), isNull);

    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(find.text('No hay resultados para estos filtros.'), findsOneWidget);
    await tester.tap(clear);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(search).controller!.text, isEmpty);
    expect(tester.widget<SwitchListTile>(pending).value, isFalse);
    final model = tester
        .element(find.byType(TaskListScreen))
        .read<TasksViewModel>();
    expect(model.visibleTasks.map((task) => task.id), [1, 2, 3]);
    await tester.scrollUntilVisible(
      other,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    expect(other, findsOneWidget);
    expect(loads, 1);
  });
}
