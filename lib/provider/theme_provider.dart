import 'package:material_ui/material_ui.dart';

import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  final SharedPreferences prefs;
  ThemeProvider(this.prefs)
    : _themeMode = (prefs.getBool('dark') ?? false)
          ? ThemeMode.dark
          : ThemeMode.light;
  ThemeMode _themeMode;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;

  void toggleTheme(bool isDark) {
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    prefs.setBool('dark', isDark);
    notifyListeners();
  }
}
