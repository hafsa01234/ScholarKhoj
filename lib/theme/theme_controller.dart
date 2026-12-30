import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Holds the chosen theme and remembers it between launches.
class ThemeController {
  /// Light until all screens are converted. Later change this to ThemeMode.system.
  static const _default = ThemeMode.light;
  static const _key = 'theme_mode';

  static final ValueNotifier<ThemeMode> mode = ValueNotifier(_default);

  static Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_key);
      mode.value = ThemeMode.values.firstWhere(
        (m) => m.name == saved,
        orElse: () => _default,
      );
    } catch (_) {
      // If storage is unavailable, just use the default.
    }
  }

  static Future<void> set(ThemeMode m) async {
    mode.value = m;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, m.name);
    } catch (_) {}
  }
}