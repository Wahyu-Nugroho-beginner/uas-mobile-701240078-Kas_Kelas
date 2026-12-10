import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/anggota.dart';
import '../../providers/anggota_provider.dart';

typedef AnggotaFormResult = Anggota;

class AnggotaFormScreen extends StatefulWidget {
  const AnggotaFormScreen({super.key, this.anggota});

  final Anggota? anggota;

  @override
  State<AnggotaFormScreen> createState() => _AnggotaFormScreenState();
}

class _AnggotaFormScreenState extends State<AnggotaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _namaController;
  late final TextEditingController _nimController;
  late final TextEditingController _noHpController;
  late final TextEditingController _jenisKelaminController;

  @override
  void initState() {
    super.initState();
    final anggota = widget.anggota;
    _namaController = TextEditingController(text: anggota?.nama ?? '');
    _nimController = TextEditingController(text: anggota?.nim ?? '');
    _noHpController = TextEditingController(text: anggota?.noHp ?? '');
    _jenisKelaminController = TextEditingController(
      text: anggota?.jenisKelamin ?? '',
    );
  }

  @override
  void dispose() {
    _namaController.dispose();
    _nimController.dispose();
    _noHpController.dispose();
    _jenisKelaminController.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    final existing = widget.anggota;
    final data = Anggota(
      id: existing?.id,
      nama: _namaController.text.trim(),
      nim: _nimController.text.trim(),
      noHp: _noHpController.text.trim().isEmpty
          ? null
          : _noHpController.text.trim(),
      jenisKelamin: _jenisKelaminController.text.trim().isEmpty
          ? null
          : _jenisKelaminController.text.trim(),
      status: existing?.status ?? 'aktif',
    );

    try {
      final provider = context.read<AnggotaProvider>();
      late final Anggota saved;

      if (existing == null) {
        final id = await provider.tambahAnggota(data);
        saved = Anggota(
          id: id,
          nama: data.nama,
          nim: data.nim,
          noHp: data.noHp,
          jenisKelamin: data.jenisKelamin,
          status: data.status,
        );
      } else {
        await provider.ubahAnggota(data);
        saved = data;
      }

      if (mounted) Navigator.of(context).pop(saved);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.anggota != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Ubah Anggota' : 'Tambah Anggota'),
      ),
      body: Consumer<AnggotaProvider>(
        builder: (context, provider, _) {
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextFormField(
                  controller: _namaController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Nama lengkap'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Nama anggota wajib diisi.'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nimController,
                  decoration: const InputDecoration(labelText: 'NIM/NIS'),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'NIM/NIS wajib diisi.'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _noHpController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Nomor HP (opsional)',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _jenisKelaminController,
                  decoration: const InputDecoration(
                    labelText: 'Jenis kelamin (opsional)',
                    hintText: 'Contoh: Laki-laki atau Perempuan',
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: provider.isSaving ? null : _simpan,
                  child: provider.isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(isEditing ? 'Simpan Perubahan' : 'Simpan Anggota'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
