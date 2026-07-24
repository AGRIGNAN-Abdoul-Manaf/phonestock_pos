import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationSettingsProvider extends ChangeNotifier {
  static const String _notificationsKey = 'notifications_enabled';
  static const String _soundKey = 'sound_enabled';
  static const String _vibrationKey = 'vibration_enabled';
  static const String _languageKey = 'language_code';

  bool _notificationsEnabled = true;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;
  String _languageCode = 'fr';

  bool get notificationsEnabled => _notificationsEnabled;
  bool get soundEnabled => _soundEnabled;
  bool get vibrationEnabled => _vibrationEnabled;
  String get languageCode => _languageCode;

  NotificationSettingsProvider() {
    _loadPreferences();
  }

  // ✅ Charger les préférences
  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    _notificationsEnabled = prefs.getBool(_notificationsKey) ?? true;
    _soundEnabled = prefs.getBool(_soundKey) ?? true;
    _vibrationEnabled = prefs.getBool(_vibrationKey) ?? true;
    _languageCode = prefs.getString(_languageKey) ?? 'fr';
    notifyListeners();
  }

  // ✅ Activer/Désactiver les notifications
  Future<void> toggleNotifications(bool value) async {
    _notificationsEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsKey, value);
    notifyListeners();
  }

  // ✅ Activer/Désactiver le son
  Future<void> toggleSound(bool value) async {
    _soundEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_soundKey, value);
    notifyListeners();
  }

  // ✅ Activer/Désactiver la vibration
  Future<void> toggleVibration(bool value) async {
    _vibrationEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_vibrationKey, value);
    notifyListeners();
  }

  // ✅ Changer la langue
  Future<void> setLanguage(String code) async {
    _languageCode = code;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, code);
    notifyListeners();
  }

  // ✅ Réinitialiser
  Future<void> reset() async {
    _notificationsEnabled = true;
    _soundEnabled = true;
    _vibrationEnabled = true;
    _languageCode = 'fr';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsKey, true);
    await prefs.setBool(_soundKey, true);
    await prefs.setBool(_vibrationKey, true);
    await prefs.setString(_languageKey, 'fr');
    notifyListeners();
  }
}