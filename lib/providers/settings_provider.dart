import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  // Default Values
  bool _isDarkMode = false;
  bool _autoCopy = false;
  bool _includeHashtags = true;
  double _personality = 0.5;

  // Getters (To read values)
  bool get isDarkMode => _isDarkMode;
  bool get autoCopy => _autoCopy;
  bool get includeHashtags => _includeHashtags;
  double get personality => _personality;

  // Constructor: Load settings when app starts
  SettingsProvider() {
    _loadPreferences();
  }

  // --- ACTIONS ---

  void toggleTheme(bool value) async {
    _isDarkMode = value;
    notifyListeners(); // Tells the app to repaint
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool('isDarkMode', value);
  }

  void toggleAutoCopy(bool value) async {
    _autoCopy = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool('autoCopy', value);
  }

  void toggleHashtags(bool value) async {
    _includeHashtags = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    prefs.setBool('includeHashtags', value);
  }

  void setPersonality(double value) async {
    _personality = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    prefs.setDouble('personality', value);
  }

  // --- LOADER ---
  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('isDarkMode') ?? false;
    _autoCopy = prefs.getBool('autoCopy') ?? false;
    _includeHashtags = prefs.getBool('includeHashtags') ?? true;
    _personality = prefs.getDouble('personality') ?? 0.5;
    notifyListeners();
  }
}