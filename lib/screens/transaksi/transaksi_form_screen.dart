import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/jenis_transaksi.dart';
import '../../models/transaksi.dart';
import '../../providers/transaksi_provider.dart';

class TransaksiFormScreen extends StatefulWidget {
  const TransaksiFormScreen({super.key, this.transaksi});

  final Transaksi? transaksi;

  @override
  State<TransaksiFormScreen> createState() => _TransaksiFormScreenState();
}

class _TransaksiFormScreenState extends State<TransaksiFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nominalController = TextEditingController();
  final _keteranganController = TextEditingController();

  late JenisTransaksi _jenis;
  late DateTime _tanggal;
  int? _kategoriId;

  @override
  void initState() {
    super.initState();

    final existing = widget.transaksi;
    _jenis = existing?.jenis ?? JenisTransaksi.masuk;
    _tanggal = existing?.tanggal ?? DateTime.now();
    _kategoriId = existing?.kategoriId;
    _nominalController.text = existing?.nominal.toString() ?? '';
    _keteranganController.text = existing?.keterangan ?? '';

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _muatKategori(_jenis);
    });
  }

  @override
  void dispose() {
    _nominalController.dispose();
    _keteranganController.dispose();
    super.dispose();
  }

  Future<void> _muatKategori(JenisTransaksi jenis) async {
    await context.read<TransaksiProvider>().loadKategori(jenis);
    if (!mounted) return;

    final categories = context.read<TransaksiProvider>().kategori;
    setState(() {
      if (!categories.any((category) => category.id == _kategoriId)) {
        _kategoriId = null;
      }
    });
  }

  Future<void> _ubahJenis(JenisTransaksi jenis) async {
    setState(() {
      _jenis = jenis;
      _kategoriId = null;
    });
    await _muatKategori(jenis);
  }

  Future<void> _pilihTanggal() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );

    if (selected != null) {
      setState(() => _tanggal = selected);
    }
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    final nominal = int.tryParse(
      _nominalController.text.replaceAll(RegExp(r'[^0-9]'), ''),
    );
    final kategoriId = _kategoriId;

    if (nominal == null || kategoriId == null) return;

    final transaksi = Transaksi(
      id: widget.transaksi?.id,
      kategoriId: kategoriId,
      jenis: _jenis,
      nominal: nominal,
      tanggal: _tanggal,
      keterangan: _keteranganController.text.trim().isEmpty
          ? null
          : _keteranganController.text.trim(),
    );

    try {
      final provider = context.read<TransaksiProvider>();
      if (widget.transaksi == null) {
        await provider.tambahTransaksi(transaksi);
      } else {
        await provider.ubahTransaksi(transaksi);
      }

      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan transaksi: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.transaksi != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Ubah Transaksi' : 'Tambah Transaksi'),
      ),
      body: Consumer<TransaksiProvider>(
        builder: (context, provider, _) {
          final kategoriAda = provider.kategori.any(
            (item) => item.id == _kategoriId,
          );

          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SegmentedButton<JenisTransaksi>(
                  segments: const [
                    ButtonSegment(
                      value: JenisTransaksi.masuk,
                      label: Text('Kas Masuk'),
                      icon: Icon(Icons.arrow_downward),
                    ),
                    ButtonSegment(
                      value: JenisTransaksi.keluar,
                      label: Text('Kas Keluar'),
                      icon: Icon(Icons.arrow_upward),
                    ),
                  ],
                  selected: {_jenis},
                  onSelectionChanged: (selection) {
                    _ubahJenis(selection.first);
                  },
                ),
                const SizedBox(height: 16),
                if (provider.isLoadingKategori)
                  const Center(child: CircularProgressIndicator())
                else if (provider.errorMessage != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Gagal memuat kategori: ${provider.errorMessage}'),
                      TextButton(
                        onPressed: () => _muatKategori(_jenis),
                        child: const Text('Coba lagi'),
                      ),
                    ],
                  )
                else if (provider.kategori.isEmpty)
                  const Text(
                    'Kategori untuk jenis transaksi ini belum tersedia.',
                  )
                else
                  DropdownButtonFormField<int>(
                    initialValue: kategoriAda ? _kategoriId : null,
                    decoration: const InputDecoration(
                      labelText: 'Kategori',
                      border: OutlineInputBorder(),
                    ),
                    items: provider.kategori
                        .where((item) => item.id != null)
                        .map(
                          (item) => DropdownMenuItem<int>(
                            value: item.id,
                            child: Text(item.nama),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => _kategoriId = value),
                    validator: (value) =>
                        value == null ? 'Pilih kategori transaksi.' : null,
                  ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nominalController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Nominal (Rp)',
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
                  onPressed: _pilihTanggal,
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(
                    'Tanggal: ${_tanggal.day}/${_tanggal.month}/${_tanggal.year}',
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _keteranganController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Keterangan (opsional)',
                    border: OutlineInputBorder(),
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
                      : Text(isEditing ? 'Simpan Perubahan' : 'Simpan'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
