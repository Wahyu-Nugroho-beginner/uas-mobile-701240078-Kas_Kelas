import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../providers/pembayaran_provider.dart';

class TagihanDetailScreen extends StatefulWidget {
  const TagihanDetailScreen({
    super.key,
    required this.tagihanId,
    required this.namaTagihan,
  });

  final int tagihanId;
  final String namaTagihan;

  @override
  State<TagihanDetailScreen> createState() => _TagihanDetailScreenState();
}

class _TagihanDetailScreenState extends State<TagihanDetailScreen> {
  final _rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<PembayaranProvider>().loadAnggotaTagihan(widget.tagihanId);
      }
    });
  }

  int _toInt(Object? value) => (value as num?)?.toInt() ?? 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.namaTagihan)),
      body: Consumer<PembayaranProvider>(
        builder: (context, provider, _) {
          if (provider.isLoadingDetail && provider.anggotaTagihan.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (provider.errorMessage != null &&
              provider.anggotaTagihan.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Gagal memuat detail tagihan:\n${provider.errorMessage}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () =>
                          provider.loadAnggotaTagihan(widget.tagihanId),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (provider.anggotaTagihan.isEmpty) {
            return const Center(
              child: Text('Belum ada anggota pada tagihan ini.'),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.loadAnggotaTagihan(widget.tagihanId),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: provider.anggotaTagihan.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final item = provider.anggotaTagihan[index];
                final nominal = _toInt(item['nominal_tagihan']);
                final dibayar = _toInt(item['total_terbayar']);
                final sisa = (nominal - dibayar).clamp(0, nominal);
                final lunas = sisa == 0;

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(item['nama'] as String? ?? 'Anggota'),
                          subtitle: Text(
                            'NIM/NIS: ${item['nim'] ?? '-'}\n'
                            'Tagihan ${_rupiah.format(nominal)}'
                            ' • Dibayar ${_rupiah.format(dibayar)}',
                          ),
                          isThreeLine: true,
                          trailing: Chip(
                            label: Text(
                              lunas
                                  ? 'Lunas'
                                  : dibayar == 0
                                  ? 'Belum bayar'
                                  : 'Belum lunas',
                            ),
                          ),
                        ),
                        if (!lunas)
                          Align(
                            alignment: Alignment.centerRight,
                            child: FilledButton.tonalIcon(
                              onPressed: provider.isSaving
                                  ? null
                                  : () => _bukaDialogPembayaran(
                                      context,
                                      item,
                                      sisa,
                                    ),
                              icon: const Icon(Icons.payments_outlined),
                              label: Text(
                                'Catat pembayaran (${_rupiah.format(sisa)} tersisa)',
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Future<void> _bukaDialogPembayaran(
    BuildContext context,
    Map<String, Object?> anggotaTagihan,
    int sisa,
  ) {
    return showDialog<void>(
      context: context,
      builder: (_) => _PembayaranDialog(
        tagihanId: widget.tagihanId,
        tagihanAnggotaId: _toInt(anggotaTagihan['tagihan_anggota_id']),
        namaAnggota: anggotaTagihan['nama'] as String? ?? 'Anggota',
        sisaTagihan: sisa,
        formatRupiah: _rupiah.format,
      ),
    );
  }
}

class _PembayaranDialog extends StatefulWidget {
  const _PembayaranDialog({
    required this.tagihanId,
    required this.tagihanAnggotaId,
    required this.namaAnggota,
    required this.sisaTagihan,
    required this.formatRupiah,
  });

  final int tagihanId;
  final int tagihanAnggotaId;
  final String namaAnggota;
  final int sisaTagihan;
  final String Function(num) formatRupiah;

  @override
  State<_PembayaranDialog> createState() => _PembayaranDialogState();
}

class _PembayaranDialogState extends State<_PembayaranDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nominalController = TextEditingController();
  final _keteranganController = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _nominalController.dispose();
    _keteranganController.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;

    final nominal = int.parse(
      _nominalController.text.replaceAll(RegExp(r'[^0-9]'), ''),
    );

    try {
      await context.read<PembayaranProvider>().catatPembayaran(
        tagihanAnggotaId: widget.tagihanAnggotaId,
        nominal: nominal,
        tanggal: DateTime.now(),
        keterangan: _keteranganController.text.trim().isEmpty
            ? null
            : _keteranganController.text.trim(),
        tagihanId: widget.tagihanId,
      );

      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (mounted) setState(() => _errorMessage = error.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Pembayaran ${widget.namaAnggota}'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Sisa tagihan: ${widget.formatRupiah(widget.sisaTagihan)}'),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nominalController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Nominal pembayaran (Rp)',
              ),
              validator: (value) {
                final nominal = int.tryParse(
                  (value ?? '').replaceAll(RegExp(r'[^0-9]'), ''),
                );
                if (nominal == null || nominal <= 0) {
                  return 'Nominal harus lebih besar dari nol.';
                }
                if (nominal > widget.sisaTagihan) {
                  return 'Pembayaran tidak boleh melebihi sisa tagihan.';
                }
                return null;
              },
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _keteranganController,
              decoration: const InputDecoration(
                labelText: 'Keterangan (opsional)',
              ),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 8),
              Text(
                'Gagal mencatat pembayaran: $_errorMessage',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        Consumer<PembayaranProvider>(
          builder: (context, provider, _) => FilledButton(
            onPressed: provider.isSaving ? null : _simpan,
            child: provider.isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Simpan'),
          ),
        ),
      ],
    );
  }
}
