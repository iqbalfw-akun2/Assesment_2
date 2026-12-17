import 'package:flutter/material.dart';

import '../models/jadwal_sampah.dart';
import '../services/jadwal_service.dart';

class FormPage extends StatefulWidget {
  final JadwalSampah? jadwal;

  const FormPage({super.key, this.jadwal});

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _formKey = GlobalKey<FormState>();
  final titikController = TextEditingController();

  final service = JadwalService();

  final List<String> jenisSampah = [
    'Plastik',
    'Kertas',
    'Organik',
    'Elektronik',
  ];

  String? selectedJenis;
  DateTime? selectedDate;
  bool selesai = false;
  bool loading = false;

  bool get isEdit => widget.jadwal != null;

  @override
  void initState() {
    super.initState();

    if (isEdit) {
      final item = widget.jadwal!;

      selectedJenis = item.jenisSampah;
      titikController.text = item.titikKumpul;
      selectedDate = DateTime.parse(item.tanggalJemput);
      selesai = item.selesai;
    }
  }

  Future<void> pilihTanggal() async {
    final date = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: 'Pilih Tanggal Penjemputan',
    );

    if (date != null) {
      setState(() {
        selectedDate = date;
      });
    }
  }

  String formatTanggal(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');

    return '$year-$month-$day';
  }

  Future<void> simpanData() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedJenis == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jenis sampah wajib dipilih.')),
      );
      return;
    }

    if (selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tanggal jemput wajib dipilih.')),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final userId = service.userId;

      final jadwal = JadwalSampah(
        id: widget.jadwal?.id,
        userId: userId,
        jenisSampah: selectedJenis!,
        titikKumpul: titikController.text.trim(),
        tanggalJemput: formatTanggal(selectedDate!),
        selesai: selesai,
      );

      if (isEdit) {
        await service.ubah(jadwal);
      } else {
        await service.tambah(jadwal);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEdit
                ? 'Jadwal berhasil diperbarui.'
                : 'Jadwal berhasil ditambahkan.',
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menyimpan data: $e')));
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  void dispose() {
    titikController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Ubah Jadwal' : 'Tambah Jadwal')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Informasi Penjemputan Sampah',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 25),
              DropdownButtonFormField<String>(
                initialValue: selectedJenis,
                decoration: const InputDecoration(
                  labelText: 'Jenis Sampah',
                  prefixIcon: Icon(Icons.recycling),
                  border: OutlineInputBorder(),
                ),
                items: jenisSampah.map((jenis) {
                  return DropdownMenuItem(value: jenis, child: Text(jenis));
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedJenis = value;
                  });
                },
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Jenis sampah wajib dipilih.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: titikController,
                decoration: const InputDecoration(
                  labelText: 'Titik Kumpul',
                  hintText: 'Contoh: RW 05 / Bank Sampah Melati',
                  prefixIcon: Icon(Icons.location_on_outlined),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Titik kumpul tidak boleh kosong.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              const Text(
                'Tanggal Jemput',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: pilihTanggal,
                child: InputDecorator(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.calendar_month),
                    border: const OutlineInputBorder(),
                    errorText: selectedDate == null ? null : null,
                  ),
                  child: Text(
                    selectedDate == null
                        ? 'Pilih tanggal jemput'
                        : formatTanggal(selectedDate!),
                    style: TextStyle(
                      color: selectedDate == null
                          ? Theme.of(context).hintColor
                          : null,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 25),
              Card(
                child: SwitchListTile(
                  title: const Text(
                    'Sudah Diangkut',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    selesai
                        ? 'Sampah sudah berhasil diangkut.'
                        : 'Sampah masih menunggu penjemputan.',
                  ),
                  secondary: const Icon(Icons.local_shipping),
                  value: selesai,
                  onChanged: (value) {
                    setState(() {
                      selesai = value;
                    });
                  },
                ),
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: loading ? null : simpanData,
                  icon: loading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save),
                  label: Text(loading ? 'Menyimpan...' : 'Simpan Jadwal'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
