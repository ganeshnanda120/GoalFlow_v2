/// Theme provider for managing light/dark theme preference.
/// Uses ChangeNotifier for state management.

import 'package:flutter/foundation.dart';

class ThemeProvider extends ChangeNotifier {
  bool _isDarkMode = false;

  // Getters
  bool get isDarkMode => _isDarkMode;

  /// Toggle theme mode
  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  /// Set specific theme mode
  void setDarkMode(bool isDark) {
    _isDarkMode = isDark;
    notifyListeners();
  }
}
