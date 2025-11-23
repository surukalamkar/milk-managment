import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeNotifier extends StateNotifier<bool> {
  late SharedPreferences _prefs;

  ThemeNotifier() : super(false) {
    _initializeTheme();
  }

  Future<void> _initializeTheme() async {
    _prefs = await SharedPreferences.getInstance();
    state = _prefs.getBool('isDarkMode') ?? false;
  }

  Future<void> toggleTheme() async {
    state = !state;
    await _prefs.setBool('isDarkMode', state);
  }

  Future<void> setDarkMode(bool value) async {
    state = value;
    await _prefs.setBool('isDarkMode', value);
  }
}

final themeProvider = StateNotifierProvider<ThemeNotifier, bool>((ref) {
  return ThemeNotifier();
});
