import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/pengaturan.dart';
import '../../providers/pengaturan_provider.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

class PengaturanScreen extends StatefulWidget {
  const PengaturanScreen({super.key});

  @override
  State<PengaturanScreen> createState() => _PengaturanScreenState();
}

class _PengaturanScreenState extends State<PengaturanScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaBendahara = TextEditingController();
  final _namaKelas = TextEditingController();
  final _namaSekolah = TextEditingController();
  final _tahunAjaran = TextEditingController();
  final _saldoAwal = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _muatPengaturan();
    });
  }

  @override
  void dispose() {
    _namaBendahara.dispose();
    _namaKelas.dispose();
    _namaSekolah.dispose();
    _tahunAjaran.dispose();
    _saldoAwal.dispose();
    super.dispose();
  }

  Future<void> _muatPengaturan() async {
    final provider = context.read<PengaturanProvider>();
    await provider.loadPengaturan();

    if (!mounted) return;
    final settings = provider.pengaturan;
    if (settings == null) return;

    _namaBendahara.text = settings.namaBendahara ?? '';
    _namaKelas.text = settings.namaKelas ?? '';
    _namaSekolah.text = settings.namaSekolah ?? '';
    _tahunAjaran.text = settings.tahunAjaran ?? '';
    _saldoAwal.text = settings.saldoAwal.toString();
    setState(() {});
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    final saldo = int.tryParse(
      _saldoAwal.text.replaceAll(RegExp(r'[^0-9]'), ''),
    );

    if (saldo == null) return;

    final messenger = ScaffoldMessenger.of(context);
    final settings = Pengaturan(
      namaBendahara: _namaBendahara.text.trim(),
      namaKelas: _namaKelas.text.trim(),
      namaSekolah: _namaSekolah.text.trim(),
      tahunAjaran: _tahunAjaran.text.trim(),
      saldoAwal: saldo,
    );

    try {
      await context.read<PengaturanProvider>().simpanPengaturan(settings);
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('Pengaturan berhasil disimpan.')),
      );
    } catch (error) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal menyimpan pengaturan: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: Consumer<PengaturanProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.pengaturan == null) {
            return const LoadingView(message: 'Memuat pengaturan...');
          }

          if (provider.errorMessage != null && provider.pengaturan == null) {
            return ErrorView(
              message: 'Gagal memuat pengaturan:\n${provider.errorMessage}',
              onRetry: () {
                _muatPengaturan();
              },
            );
          }

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Profil Bendahara',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _namaBendahara,
                  decoration: const InputDecoration(
                    labelText: 'Nama bendahara',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _namaKelas,
                  decoration: const InputDecoration(
                    labelText: 'Nama kelas',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _namaSekolah,
                  decoration: const InputDecoration(
                    labelText: 'Nama sekolah/kampus',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _tahunAjaran,
                  decoration: const InputDecoration(
                    labelText: 'Tahun ajaran',
                    hintText: 'Contoh: 2026/2027',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 20),
                Text('Keuangan', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _saldoAwal,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Saldo awal (Rp)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final amount = int.tryParse(
                      (value ?? '').replaceAll(RegExp(r'[^0-9]'), ''),
                    );
                    if (amount == null || amount < 0) {
                      return 'Saldo awal harus berupa angka nol atau lebih.';
                    }
                    return null;
                  },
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
                      : const Text('Simpan Pengaturan'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
