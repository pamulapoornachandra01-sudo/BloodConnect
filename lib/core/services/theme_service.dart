import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppThemeMode { dark, light, system }

class ThemeService {
  static const String _themeKey = 'theme_mode';

  Future<AppThemeMode> getTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final themeIndex = prefs.getInt(_themeKey) ?? 0;
    return AppThemeMode.values[themeIndex];
  }

  Future<void> setTheme(AppThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeKey, mode.index);
  }

  ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF0A0A0A),
      colorScheme: const ColorScheme.dark(
        primary: Color(0xFFE53935),
        secondary: Color(0xFF00C853),
        surface: Color(0xFF141414),
      ),
    );
  }

  ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: Colors.white,
      colorScheme: const ColorScheme.light(
        primary: Color(0xFFE53935),
        secondary: Color(0xFF00C853),
        surface: Color(0xFFF5F5F5),
      ),
    );
  }
}

final themeServiceProvider = Provider<ThemeService>((ref) {
  return ThemeService();
});

final themeModeProvider = StateNotifierProvider<ThemeModeNotifier, AppThemeMode>((ref) {
  return ThemeModeNotifier(ref.watch(themeServiceProvider));
});

class ThemeModeNotifier extends StateNotifier<AppThemeMode> {
  final ThemeService _service;

  ThemeModeNotifier(this._service) : super(AppThemeMode.dark) {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    state = await _service.getTheme();
  }

  Future<void> setTheme(AppThemeMode mode) async {
    await _service.setTheme(mode);
    state = mode;
  }

  void toggleTheme() {
    if (state == AppThemeMode.dark) {
      setTheme(AppThemeMode.light);
    } else {
      setTheme(AppThemeMode.dark);
    }
  }
}
