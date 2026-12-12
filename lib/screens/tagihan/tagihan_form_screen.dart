import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/anggota_provider.dart';
import '../../providers/pembayaran_provider.dart';

class TagihanFormScreen extends StatefulWidget {
  const TagihanFormScreen({super.key});

  @override
  State<TagihanFormScreen> createState() => _TagihanFormScreenState();
}

class _TagihanFormScreenState extends State<TagihanFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _nominalController = TextEditingController();
  final _keteranganController = TextEditingController();

  final Set<int> _anggotaTerpilih = {};
  DateTime? _batasPembayaran;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AnggotaProvider>().loadAnggota();
    });
  }

  @override
  void dispose() {
    _namaController.dispose();
    _nominalController.dispose();
    _keteranganController.dispose();
    super.dispose();
  }

  Future<void> _pilihBatasPembayaran() async {
    final today = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _batasPembayaran ?? today,
      firstDate: DateTime(today.year - 1),
      lastDate: DateTime(today.year + 10),
    );

    if (selected != null) {
      setState(() => _batasPembayaran = selected);
    }
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    if (_anggotaTerpilih.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih minimal satu anggota.')),
      );
      return;
    }

    final nominal = int.tryParse(
      _nominalController.text.replaceAll(RegExp(r'[^0-9]'), ''),
    );

    if (nominal == null || nominal <= 0) return;

    try {
      await context.read<PembayaranProvider>().tambahTagihan(
        nama: _namaController.text.trim(),
        nominalDefault: nominal,
        tanggalDibuat: DateTime.now(),
        batasPembayaran: _batasPembayaran,
        keterangan: _keteranganController.text.trim().isEmpty
            ? null
            : _keteranganController.text.trim(),
        anggotaIds: _anggotaTerpilih.toList(),
      );

      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan tagihan: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Tagihan')),
      body: Consumer2<AnggotaProvider, PembayaranProvider>(
        builder: (context, anggotaProvider, pembayaranProvider, _) {
          final semuaIds = anggotaProvider.anggota
              .map((anggota) => anggota.id)
              .whereType<int>()
              .toSet();

          final semuaTerpilih =
              semuaIds.isNotEmpty && semuaIds.every(_anggotaTerpilih.contains);

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextFormField(
                  controller: _namaController,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Nama tagihan',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'Nama tagihan wajib diisi.'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nominalController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Nominal per anggota (Rp)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final amount = int.tryParse(
                      (value ?? '').replaceAll(RegExp(r'[^0-9]'), ''),
                    );
                    if (amount == null || amount <= 0) {
                      return 'Nominal harus lebih besar dari nol.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: _pilihBatasPembayaran,
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(
                    _batasPembayaran == null
                        ? 'Pilih batas pembayaran (opsional)'
                        : 'Batas: ${_batasPembayaran!.day}/${_batasPembayaran!.month}/${_batasPembayaran!.year}',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _keteranganController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Keterangan (opsional)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Pilih anggota',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                if (anggotaProvider.isLoading)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (anggotaProvider.errorMessage != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Gagal memuat anggota: ${anggotaProvider.errorMessage}',
                      ),
                      TextButton(
                        onPressed: anggotaProvider.loadAnggota,
                        child: const Text('Coba lagi'),
                      ),
                    ],
                  )
                else if (semuaIds.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Text('Belum ada anggota aktif untuk dipilih.'),
                  )
                else
                  Column(
                    children: [
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: semuaTerpilih,
                        title: const Text('Pilih semua anggota'),
                        subtitle: Text('${semuaIds.length} anggota'),
                        onChanged: (selected) {
                          setState(() {
                            if (selected == true) {
                              _anggotaTerpilih.addAll(semuaIds);
                            } else {
                              _anggotaTerpilih.removeAll(semuaIds);
                            }
                          });
                        },
                      ),
                      const Divider(),
                      ...anggotaProvider.anggota.map((anggota) {
                        final id = anggota.id;
                        if (id == null) return const SizedBox.shrink();

                        return CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          value: _anggotaTerpilih.contains(id),
                          title: Text(anggota.nama),
                          subtitle: Text('NIM/NIS: ${anggota.nim}'),
                          onChanged: (selected) {
                            setState(() {
                              if (selected == true) {
                                _anggotaTerpilih.add(id);
                              } else {
                                _anggotaTerpilih.remove(id);
                              }
                            });
                          },
                        );
                      }),
                    ],
                  ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: pembayaranProvider.isSaving ? null : _simpan,
                  child: pembayaranProvider.isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Simpan Tagihan'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
