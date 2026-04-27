import 'package:flutter/foundation.dart';

/// 应用全局状态
class AppProvider extends ChangeNotifier {
  bool _isInitialized = false;
  bool _isDarkMode = false;
  String _currentTheme = 'light';
  
  bool get isInitialized => _isInitialized;
  bool get isDarkMode => _isDarkMode;
  String get currentTheme => _currentTheme;
  
  void setInitialized(bool value) {
    _isInitialized = value;
    notifyListeners();
  }
  
  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    _currentTheme = _isDarkMode ? 'dark' : 'light';
    notifyListeners();
  }
  
  void setTheme(String theme) {
    _currentTheme = theme;
    _isDarkMode = theme == 'dark';
    notifyListeners();
  }
}