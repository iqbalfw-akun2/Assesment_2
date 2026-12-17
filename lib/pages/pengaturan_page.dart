import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../main.dart';

class PengaturanPage extends StatefulWidget {
  const PengaturanPage({super.key});

  @override
  State<PengaturanPage> createState() => _PengaturanPageState();
}

class _PengaturanPageState extends State<PengaturanPage> {
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadTheme();
  }

  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    // Sinkronkan nilai dengan penyimpanan
    temaGelap.value = prefs.getBool('is_dark_mode') ?? false;

    setState(() {
      loading = false;
    });
  }

  Future<void> changeTheme(bool value) async {
    await setAppTheme(value);

    debugPrint('TEMA DIPILIH: $value');

    if (!mounted) return;

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: temaGelap,
      builder: (context, isDarkMode, child) {
        final colors = Theme.of(context).colorScheme;

        return Scaffold(
          appBar: AppBar(title: const Text('Pengaturan')),
          body: loading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Icon(Icons.eco, size: 80, color: colors.primary),
                    const SizedBox(height: 15),
                    const Center(
                      child: Text(
                        'Pengaturan Aplikasi',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    Card(
                      child: SwitchListTile(
                        secondary: Icon(
                          isDarkMode ? Icons.dark_mode : Icons.light_mode,
                          color: colors.primary,
                        ),
                        title: const Text(
                          'Tema Gelap',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          isDarkMode
                              ? 'Mode gelap sedang aktif'
                              : 'Mode terang sedang aktif',
                        ),
                        value: isDarkMode,
                        onChanged: changeTheme,
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Card(
                      child: ListTile(
                        leading: Icon(Icons.eco),
                        title: Text('HijauKota'),
                        subtitle: Text('Smart Environment Management'),
                      ),
                    ),
                    const SizedBox(height: 20),
                    const Center(
                      child: Text(
                        'HijauKota - PPBL Asesmen 2',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}
