import 'package:shared_preferences/shared_preferences.dart';

class UserPreferences {
  UserPreferences(this._preferences);

  static const _nameKey = 'user_name';
  final SharedPreferencesAsync _preferences;

  Future<String> readName() async =>
      await _preferences.getString(_nameKey) ?? 'Estudiante';

  Future<void> saveName(String name) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw ArgumentError('El nombre no puede estar vacío.');
    }
    await _preferences.setString(_nameKey, trimmedName);
  }
}
