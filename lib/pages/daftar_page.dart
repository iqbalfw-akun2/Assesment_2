
import 'package:flutter/material.dart';

import '../models/jadwal_sampah.dart';
import '../services/jadwal_service.dart';
import 'form_page.dart';

class DaftarPage extends StatefulWidget {
  const DaftarPage({super.key});

  @override
  State<DaftarPage> createState() => _DaftarPageState();
}

class _DaftarPageState extends State<DaftarPage> {
  final service = JadwalService();

  List<JadwalSampah> data = [];

  bool loading = true;
  bool isOffline = false;
  bool hasLocalCopy = true;
  String? message;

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
        hasLocalCopy = result.hasLocalCopy;
        message = result.message;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        loading = false;
        message = 'Gagal membaca data: $e';
      });
    }
  }
  Future<void> editData(JadwalSampah item) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FormPage(jadwal: item),
      ),
    );
    if (mounted) loadData();
  }
  Future<void> deleteData(JadwalSampah item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Jadwal'),
        content: const Text(
          'Apakah kamu yakin ingin menghapus jadwal ini?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirm != true || item.id == null) return;

    try {
      await service.hapus(item.id!);
      await loadData();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jadwal berhasil dihapus.')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menghapus jadwal: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Penjemputan'),
        actions: [
          IconButton(
            onPressed: loading ? null : loadData,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat ulang',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: loadData,
        child: loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (isOffline)
                    Card(
                      color: Colors.orange,
                      child: ListTile(
                        leading: const Icon(
                          Icons.wifi_off,
                          color: Colors.white,
                        ),
                        title: const Text(
                          'Mode Offline - SQLite',
                          style: TextStyle(color: Colors.white),
                        ),
                        subtitle: Text(
                          hasLocalCopy
                              ? 'Menampilkan salinan data lokal.'
                              : 'Belum ada salinan data lokal.',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                    ),

                  if (!isOffline && data.isNotEmpty)
                    const Card(
                      child: ListTile(
                        leading: Icon(Icons.cloud_done, color: Colors.green),
                        title: Text('Data dari Supabase'),
                        subtitle: Text('Data berhasil dimuat dari server.'),
                      ),
                    ),

                  if (data.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 70),
                      child: Column(
                        children: [
                          Icon(
                            Icons.inbox_outlined,
                            size: 75,
                            color: Colors.grey.shade500,
                          ),
                          const SizedBox(height: 15),
                          Text(
                            isOffline && !hasLocalCopy
                                ? 'Belum ada salinan data lokal.'
                                : 'Belum ada jadwal penjemputan.',
                            textAlign: TextAlign.center,
                          ),
                          if (message != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              message!,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ],
                      ),
                    ),

                  ...data.map((item) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.recycling,
                                  color: Colors.green,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    item.jenisSampah,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 17,
                                    ),
                                  ),
                                ),
                                Chip(
                                  label: Text(
                                    item.selesai
                                        ? 'Sudah Diangkut'
                                        : 'Menunggu',
                                  ),
                                  backgroundColor: item.selesai
                                      ? Colors.green.shade100
                                      : Colors.orange.shade100,
                                ),
                              ],
                            ),

                            const SizedBox(height: 8),
                            Text('Titik kumpul: ${item.titikKumpul}'),
                            Text('Tanggal: ${item.tanggalJemput}'),
                            const Divider(),

                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                TextButton.icon(
                                  onPressed: isOffline
                                      ? null
                                      : () => editData(item),
                                  icon: const Icon(Icons.edit),
                                  label: const Text('Ubah'),
                                ),
                                TextButton.icon(
                                  onPressed: isOffline
                                      ? null
                                      : () => deleteData(item),
                                  icon: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                  ),
                                  label: const Text('Hapus'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: isOffline
            ? null
            : () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const FormPage(),
                  ),
                );

                if (mounted) loadData();
              },
        child: const Icon(Icons.add),
      ),
    );
  }
}
