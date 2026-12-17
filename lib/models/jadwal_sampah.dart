class JadwalSampah {
  final int? id;
  final String userId;
  final String jenisSampah;
  final String titikKumpul;
  final String tanggalJemput;
  final bool selesai;

  JadwalSampah({
    this.id,
    required this.userId,
    required this.jenisSampah,
    required this.titikKumpul,
    required this.tanggalJemput,
    required this.selesai,
  });

  factory JadwalSampah.fromMap(Map<String, dynamic> map) {
    return JadwalSampah(
      id: (map['id'] as num).toInt(),
      userId: map['user_id'].toString(),
      jenisSampah: map['jenis_sampah'].toString(),
      titikKumpul: map['titik_kumpul'].toString(),
      tanggalJemput: map['tanggal_jemput'].toString(),
      selesai: map['selesai'] == true || map['selesai'] == 1,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'jenis_sampah': jenisSampah,
      'titik_kumpul': titikKumpul,
      'tanggal_jemput': tanggalJemput,
      'selesai': selesai ? 1 : 0,
    };
  }

  Map<String, dynamic> toSupabase() {
    return {
      'user_id': userId,
      'jenis_sampah': jenisSampah,
      'titik_kumpul': titikKumpul,
      'tanggal_jemput': tanggalJemput,
      'selesai': selesai,
    };
  }
}
