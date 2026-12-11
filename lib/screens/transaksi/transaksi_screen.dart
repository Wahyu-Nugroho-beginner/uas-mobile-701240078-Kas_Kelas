import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/jenis_transaksi.dart';
import '../../models/transaksi.dart';
import '../../providers/transaksi_provider.dart';
import 'transaksi_form_screen.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

class TransaksiScreen extends StatefulWidget {
  const TransaksiScreen({super.key});

  @override
  State<TransaksiScreen> createState() => _TransaksiScreenState();
}

class _TransaksiScreenState extends State<TransaksiScreen> {
  JenisTransaksi? _filter;

  final _rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  final _tanggal = DateFormat('dd/MM/yyyy');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<TransaksiProvider>().loadTransaksi();
    });
  }

  Future<void> _bukaForm({Transaksi? transaksi}) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => TransaksiFormScreen(transaksi: transaksi),
      ),
    );
    if (mounted) {
      context.read<TransaksiProvider>().loadTransaksi(jenis: _filter);
    }
  }

  Future<void> _hapus(TransaksiProvider provider, int id) async {
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus transaksi?'),
        content: const Text(
          'Transaksi akan diarsipkan dan tidak tampil dalam daftar.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;

    try {
      await provider.hapusTransaksi(id);
    } catch (error) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal menghapus transaksi: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<TransaksiProvider>(
      builder: (context, provider, _) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: SegmentedButton<JenisTransaksi?>(
                      segments: const [
                        ButtonSegment(value: null, label: Text('Semua')),
                        ButtonSegment(
                          value: JenisTransaksi.masuk,
                          label: Text('Masuk'),
                        ),
                        ButtonSegment(
                          value: JenisTransaksi.keluar,
                          label: Text('Keluar'),
                        ),
                      ],
                      selected: {_filter},
                      onSelectionChanged: (selection) {
                        setState(() => _filter = selection.first);
                        provider.loadTransaksi(jenis: _filter);
                      },
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: provider.isSaving ? null : () => _bukaForm(),
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah transaksi'),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(child: _buildList(provider)),
          ],
        );
      },
    );
  }

  Widget _buildList(TransaksiProvider provider) {
    if (provider.isLoading && provider.transaksi.isEmpty) {
      return const LoadingView(message: 'Memuat transaksi...');
    }

    if (provider.errorMessage != null && provider.transaksi.isEmpty) {
      return ErrorView(
        message: 'Gagal memuat transaksi:\n${provider.errorMessage}',
        onRetry: () {
          provider.loadTransaksi(jenis: _filter);
        },
      );
    }

    if (provider.isEmpty) {
      return const EmptyView(
        message: 'Belum ada transaksi untuk filter ini.',
        icon: Icons.receipt_long_outlined,
      );
    }

    return RefreshIndicator(
      onRefresh: () => provider.loadTransaksi(jenis: _filter),
      child: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: provider.transaksi.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final row = provider.transaksi[index];
          final id = row['id'] as int?;
          final jenis = JenisTransaksi.fromDatabase(row['jenis']);
          final nominal = (row['nominal'] as num).toInt();
          final tanggal = DateTime.parse(row['tanggal'] as String);
          final transaksi = Transaksi.fromMap(row);

          return Card(
            child: ListTile(
              leading: CircleAvatar(
                child: Icon(
                  jenis == JenisTransaksi.masuk
                      ? Icons.arrow_downward
                      : Icons.arrow_upward,
                ),
              ),
              title: Text(row['kategori_nama'] as String? ?? 'Transaksi'),
              subtitle: Text(
                '${_tanggal.format(tanggal)}'
                '${row['keterangan'] == null ? '' : '\n${row['keterangan']}'}',
              ),
              isThreeLine: row['keterangan'] != null,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${jenis == JenisTransaksi.masuk ? '+' : '-'}'
                    '${_rupiah.format(nominal)}',
                    style: TextStyle(
                      color: jenis == JenisTransaksi.masuk
                          ? Colors.green.shade700
                          : Theme.of(context).colorScheme.error,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (id != null)
                    PopupMenuButton<String>(
                      onSelected: (action) {
                        if (action == 'edit') {
                          _bukaForm(transaksi: transaksi);
                        } else if (action == 'delete') {
                          _hapus(context.read<TransaksiProvider>(), id);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('Ubah')),
                        PopupMenuItem(value: 'delete', child: Text('Hapus')),
                      ],
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
