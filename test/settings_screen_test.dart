import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taskflow/core/settings_screen.dart';
import 'package:taskflow/core/user_preferences.dart';

class _MemoryPreferences extends Fake implements SharedPreferencesAsync {
  final values = <String, String>{};

  @override
  Future<String?> getString(String key) async => values[key];

  @override
  Future<void> setString(String key, String value) async {
    values[key] = value;
  }
}

void main() {
  testWidgets('Muestra el nombre inicial y recupera el nombre guardado', (
    tester,
  ) async {
    final storage = _MemoryPreferences();
    Future<void> openSettings() async {
      await tester.pumpWidget(
        MaterialApp(
          home: SettingsScreen(preferences: UserPreferences(storage)),
        ),
      );
      await tester.pumpAndSettle();
    }

    await openSettings();
    final field = find.byType(TextFormField);
    final save = find.widgetWithText(FilledButton, 'Guardar');
    expect(find.text('Estudiante'), findsOneWidget);

    await tester.enterText(field, '   ');
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Escribe el nombre que quieres mostrar.'), findsOneWidget);
    expect(storage.values, isEmpty);

    await tester.enterText(field, '  Alex  ');
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Nombre guardado'), findsOneWidget);
    expect(storage.values, {'user_name': 'Alex'});

    await tester.pumpWidget(const SizedBox.shrink());
    await openSettings();
    expect(find.text('Alex'), findsOneWidget);
    expect(find.text('Nombre guardado'), findsNothing);
  });
}
