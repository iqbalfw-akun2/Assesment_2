import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/jadwal_sampah.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('hijau_kota.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE jadwal_sampah (
            id INTEGER NOT NULL,
            user_id TEXT NOT NULL,
            jenis_sampah TEXT NOT NULL,
            titik_kumpul TEXT NOT NULL,
            tanggal_jemput TEXT NOT NULL,
            selesai INTEGER NOT NULL,
            PRIMARY KEY (id, user_id)
          )
        ''');

        await db.execute('''
          CREATE TABLE cache_metadata (
            user_id TEXT PRIMARY KEY,
            synced_at TEXT NOT NULL
          )
        ''');
      },
    );
  }

  // Mengganti seluruh cache akun setelah pembacaan server berhasil.
  Future<void> replaceAll(String userId, List<JadwalSampah> data) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.delete(
        'jadwal_sampah',
        where: 'user_id = ?',
        whereArgs: [userId],
      );

      for (final item in data) {
        await txn.insert(
          'jadwal_sampah',
          item.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      await txn.insert('cache_metadata', {
        'user_id': userId,
        'synced_at': DateTime.now().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    });
  }

  // Membaca cache milik akun aktif.
  Future<List<JadwalSampah>> getAll(String userId) async {
    final db = await database;

    final result = await db.query(
      'jadwal_sampah',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'tanggal_jemput ASC',
    );

    return result.map((e) => JadwalSampah.fromMap(e)).toList();
  }

  // Memeriksa apakah akun pernah memiliki salinan lokal.
  Future<bool> hasCache(String userId) async {
    final db = await database;

    final result = await db.query(
      'cache_metadata',
      where: 'user_id = ?',
      whereArgs: [userId],
      limit: 1,
    );

    return result.isNotEmpty;
  }

  Future<void> clearUser(String userId) async {
    final db = await database;

    await db.transaction((txn) async {
      await txn.delete(
        'jadwal_sampah',
        where: 'user_id = ?',
        whereArgs: [userId],
      );

      await txn.delete(
        'cache_metadata',
        where: 'user_id = ?',
        whereArgs: [userId],
      );
    });
  }
}
