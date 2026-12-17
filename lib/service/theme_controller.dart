import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController {
  static const String _themeKey = 'is_dark_mode';

  static final ValueNotifier<ThemeMode> themeMode = ValueNotifier(
    ThemeMode.light,
  );

  static Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    final isDark = prefs.getBool(_themeKey) ?? false;

    themeMode.value = isDark ? ThemeMode.dark : ThemeMode.light;
  }

  static Future<void> setDarkMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();

    // Simpan preferensi terlebih dahulu.
    final saved = await prefs.setBool(_themeKey, isDark);

    if (!saved) {
      throw Exception('Preferensi tema gagal disimpan.');
    }

    // Perbarui tampilan setelah penyimpanan berhasil.
    themeMode.value = isDark ? ThemeMode.dark : ThemeMode.light;
  }

  static bool get isDarkMode => themeMode.value == ThemeMode.dark;
}
