import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ThemeService with ChangeNotifier {
  static final ThemeService _instance = ThemeService._internal();
  factory ThemeService() => _instance;

  ThemeService._internal();

  final _storage = const FlutterSecureStorage();
  ThemeMode _themeMode = ThemeMode.system;
  bool _useSensor = false;

  ThemeMode get themeMode => _themeMode;
  bool get useSensor => _useSensor;

  Future<void> loadTheme() async {
    String? value = await _storage.read(key: 'theme_mode');
    String? sensorVal = await _storage.read(key: 'use_sensor');
    _useSensor = sensorVal == 'true';

    if (value == 'dark') {
      _themeMode = ThemeMode.dark;
    } else if (value == 'light') {
      _themeMode = ThemeMode.light;
    } else {
      _themeMode = ThemeMode.system;
    }
    notifyListeners();
  }

  Future<void> setDarkMode(bool isDark) async {
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    await _storage.write(key: 'theme_mode', value: isDark ? 'dark' : 'light');
    notifyListeners();
  }

  Future<void> setUseSensor(bool value) async {
    _useSensor = value;
    await _storage.write(key: 'use_sensor', value: value.toString());
    notifyListeners();
  }
}
