import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'supabase_config.dart';
import 'pages/login_page.dart';
import 'pages/dashboard_page.dart';

// Sumber tema global
final ValueNotifier<bool> temaGelap = ValueNotifier<bool>(false);

// Fungsi untuk menyimpan dan menerapkan tema
Future<void> setAppTheme(bool value) async {
  final prefs = await SharedPreferences.getInstance();

  // Simpan pilihan tema secara permanen
  await prefs.setBool('is_dark_mode', value);

  // Terapkan perubahan ke seluruh aplikasi
  temaGelap.value = value;

  debugPrint('Tema tersimpan: ${prefs.getBool('is_dark_mode')}');
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // SQLite untuk Chrome
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWeb;
  }

  // Baca tema sebelum aplikasi dijalankan
  final prefs = await SharedPreferences.getInstance();

  final savedTheme = prefs.getBool('is_dark_mode') ?? false;

  temaGelap.value = savedTheme;

  debugPrint('TEMA TERSIMPAN SAAT DIBUKA: $savedTheme');

  debugPrint('Tema saat aplikasi dibuka: ${temaGelap.value}');

  // Supabase
  await SupabaseConfig.loadConfig();

  await Supabase.initialize(
    url: SupabaseConfig.supabaseUrl,
    publishableKey: SupabaseConfig.supabaseAnonKey,
  );

  runApp(const HijauKotaApp());
}

class HijauKotaApp extends StatelessWidget {
  const HijauKotaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: temaGelap,
      builder: (context, isDarkMode, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'HijauKota',
          themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,

          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF16834A),
              brightness: Brightness.light,
            ),
            scaffoldBackgroundColor: const Color(0xFFF4F8F4),
          ),

          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF16834A),
              brightness: Brightness.dark,
            ),
            scaffoldBackgroundColor: const Color(0xFF121212),
            cardTheme: const CardThemeData(color: Color(0xFF1E1E1E)),
          ),

          home: Supabase.instance.client.auth.currentSession == null
              ? const LoginPage()
              : const DashboardPage(),
        );
      },
    );
  }
}
