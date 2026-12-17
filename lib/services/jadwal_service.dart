import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/jadwal_sampah.dart';
import 'database_helper.dart';

class JadwalLoadResult {
  final List<JadwalSampah> data;
  final bool isOffline;
  final bool hasLocalCopy;
  final String? message;

  JadwalLoadResult({
    required this.data,
    required this.isOffline,
    required this.hasLocalCopy,
    this.message,
  });
}

class JadwalService {
  final SupabaseClient supabase = Supabase.instance.client;
  final DatabaseHelper localDb = DatabaseHelper.instance;

  String get userId {
    final user = supabase.auth.currentUser;

    if (user == null) {
      throw Exception('Pengguna belum login.');
    }

    return user.id;
  }

  // Membaca Supabase, lalu memperbarui SQLite.
  Future<JadwalLoadResult> loadData() async {
    final activeUserId = userId;

    try {
      final response = await supabase
          .from('jadwal_sampah')
          .select()
          .eq('user_id', activeUserId)
          .order('tanggal_jemput');

      final data = (response as List)
          .map((e) => JadwalSampah.fromMap(e))
          .toList();

      // Termasuk menghapus cache lama ketika hasil server kosong.
      await localDb.replaceAll(activeUserId, data);

      return JadwalLoadResult(data: data, isOffline: false, hasLocalCopy: true);
    } catch (e) {
      // Jika server gagal, gunakan cache akun aktif.
      try {
        final hasCache = await localDb.hasCache(activeUserId);

        if (!hasCache) {
          return JadwalLoadResult(
            data: [],
            isOffline: true,
            hasLocalCopy: false,
            message: 'Belum tersedia salinan data lokal.',
          );
        }

        final localData = await localDb.getAll(activeUserId);

        return JadwalLoadResult(
          data: localData,
          isOffline: true,
          hasLocalCopy: true,
          message: 'Data ditampilkan dari penyimpanan lokal SQLite.',
        );
      } catch (_) {
        rethrow;
      }
    }
  }

  // Menambah data hanya ke Supabase.
  Future<void> tambah(JadwalSampah jadwal) async {
    await supabase.from('jadwal_sampah').insert(jadwal.toSupabase());
  }

  // Mengubah data hanya di Supabase.
  Future<void> ubah(JadwalSampah jadwal) async {
    if (jadwal.id == null) {
      throw Exception('ID jadwal tidak ditemukan.');
    }

    await supabase
        .from('jadwal_sampah')
        .update(jadwal.toSupabase())
        .eq('id', jadwal.id!)
        .eq('user_id', userId);
  }

  // Menghapus data hanya dari Supabase.
  Future<void> hapus(int id) async {
    await supabase
        .from('jadwal_sampah')
        .delete()
        .eq('id', id)
        .eq('user_id', userId);
  }
}
