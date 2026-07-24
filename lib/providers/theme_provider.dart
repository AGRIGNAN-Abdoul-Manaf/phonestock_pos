import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static const String _darkModeKey = 'dark_mode';
  static const String _dynamicThemeKey = 'dynamic_theme';

  bool _isDarkMode = false;
  bool _isDynamicTheme = true;

  bool get isDarkMode => _isDarkMode;
  bool get isDynamicTheme => _isDynamicTheme;

  ThemeProvider() {
    _loadPreferences();
  }

  // ✅ Charger les préférences
  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool(_darkModeKey) ?? false;
    _isDynamicTheme = prefs.getBool(_dynamicThemeKey) ?? true;
    notifyListeners();
  }

  // ✅ Basculer le mode sombre
  Future<void> toggleDarkMode(bool value) async {
    _isDarkMode = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, value);
    notifyListeners();
  }

  // ✅ Basculer le thème dynamique
  Future<void> toggleDynamicTheme(bool value) async {
    _isDynamicTheme = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_dynamicThemeKey, value);
    notifyListeners();
  }

  // ✅ Obtenir le ThemeMode
  ThemeMode get themeMode {
    if (_isDarkMode) {
      return ThemeMode.dark;
    }
    return ThemeMode.light;
  }

  // ✅ Réinitialiser
  Future<void> reset() async {
    _isDarkMode = false;
    _isDynamicTheme = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, false);
    await prefs.setBool(_dynamicThemeKey, true);
    notifyListeners();
  }
}