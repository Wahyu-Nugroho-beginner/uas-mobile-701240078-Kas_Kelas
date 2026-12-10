import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/anggota.dart';
import '../../providers/anggota_provider.dart';
import 'anggota_form_screen.dart';

class AnggotaDetailScreen extends StatefulWidget {
  const AnggotaDetailScreen({super.key, required this.anggota});

  final Anggota anggota;

  @override
  State<AnggotaDetailScreen> createState() => _AnggotaDetailScreenState();
}

class _AnggotaDetailScreenState extends State<AnggotaDetailScreen> {
  late Anggota _anggota;

  @override
  void initState() {
    super.initState();
    _anggota = widget.anggota;
  }

  Future<void> _ubah() async {
    final updated = await Navigator.of(context).push<Anggota>(
      MaterialPageRoute(builder: (_) => AnggotaFormScreen(anggota: _anggota)),
    );

    if (updated != null && mounted) {
      setState(() => _anggota = updated);
    }
  }

  Future<void> _hapus() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus anggota?'),
        content: Text('Data ${_anggota.nama} akan dinonaktifkan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final id = _anggota.id;
    if (id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ID anggota tidak tersedia.')),
      );
      return;
    }

    try {
      await context.read<AnggotaProvider>().hapusAnggota(id);
      if (mounted) Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Anggota'),
        actions: [
          IconButton(
            tooltip: 'Ubah anggota',
            onPressed: _ubah,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Hapus anggota',
            onPressed: _hapus,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CircleAvatar(
            radius: 36,
            child: Text(
              _anggota.nama.isEmpty ? '?' : _anggota.nama[0].toUpperCase(),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: 20),
          _DetailRow(label: 'Nama', value: _anggota.nama),
          _DetailRow(label: 'NIM/NIS', value: _anggota.nim),
          _DetailRow(label: 'Nomor HP', value: _anggota.noHp ?? '-'),
          _DetailRow(
            label: 'Jenis kelamin',
            value: _anggota.jenisKelamin ?? '-',
          ),
          _DetailRow(label: 'Status', value: _anggota.status),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: Text(value),
    );
  }
}
