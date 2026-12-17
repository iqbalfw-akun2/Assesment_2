import 'dart:convert';
import 'package:flutter/services.dart';

class SupabaseConfig {
  static late String supabaseUrl;
  static late String supabaseAnonKey;

  static Future<void> loadConfig() async {
    final jsonString = await rootBundle.loadString('config.json');

    final Map<String, dynamic> data = jsonDecode(jsonString);

    supabaseUrl = data['supabaseUrl'] as String;
    supabaseAnonKey = data['supabaseAnonKey'] as String;

    if (supabaseUrl.isEmpty || supabaseAnonKey.isEmpty) {
      throw Exception('Konfigurasi Supabase kosong.');
    }
  }
}
