import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/jadwal_sampah.dart';
import '../services/auth_service.dart';
import '../services/jadwal_service.dart';
import '../widgets/menu_card.dart';

import 'login_page.dart';
import 'daftar_page.dart';
import 'form_page.dart';
import 'pengaturan_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final service = JadwalService();

  List<JadwalSampah> data = [];
  bool loading = true;
  bool isOffline = false;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() => loading = true);
    try {
      final result = await service.loadData();
      if (!mounted) return;
      setState(() {
        data = result.data;
        isOffline = result.isOffline;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => loading = false);
    }
  }

  Future<void> logout() async {
    try {
      await AuthService().logout();
      if (!mounted) return;
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Logout gagal: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final selesai = data.where((e) => e.selesai).length;
    final total = data.length;

    final email =
        Supabase.instance.client.auth.currentUser?.email ?? 'Pengelola';
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'HijauKota',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: loadData,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
          IconButton(
            onPressed: logout,
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: loadData,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Text(
              'Halo, pengelola',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 5),
            Text(email),
            if (isOffline) ...[
              const SizedBox(height: 12),
              const Card(
                color: Colors.orange,
                child: ListTile(
                  leading: Icon(Icons.wifi_off, color: Colors.white),
                  title: Text(
                    'Mode Offline',
                    style: TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    'Data berasal dari penyimpanan lokal SQLite.',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 25),
            Row(
              children: [
                Expanded(
                  child: _statCard(
                    'Total Jadwal',
                    loading ? '-' : '$total',
                    Icons.calendar_month,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _statCard(
                    'Sudah Diangkut',
                    loading ? '-' : '$selesai',
                    Icons.check_circle,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            const Text(
              'Menu Utama',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            MenuCard(
              title: 'Daftar Penjemputan',
              subtitle: 'Lihat dan kelola jadwal sampah',
              icon: Icons.recycling,
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DaftarPage()),
                );

                if (mounted) loadData();
              },
            ),

            MenuCard(
              title: 'Tambah Jadwal',
              subtitle: 'Buat jadwal penjemputan baru',
              icon: Icons.add_circle_outline,
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FormPage()),
                );
                if (mounted) loadData();
              },
            ),
            MenuCard(
              title: 'Pengaturan',
              subtitle: 'Atur tema terang dan gelap',
              icon: Icons.settings,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PengaturanPage()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Icon(icon, color: colors.primary, size: 35),
            const SizedBox(height: 10),
            Text(
              value,
              style: const TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
            ),
            Text(title),
          ],
        ),
      ),
    );
  }
}
