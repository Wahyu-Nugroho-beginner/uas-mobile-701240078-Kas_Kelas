import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../providers/pembayaran_provider.dart';
import 'tagihan_form_screen.dart';
import 'tagihan_detail_screen.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

class TagihanScreen extends StatefulWidget {
  const TagihanScreen({super.key});

  @override
  State<TagihanScreen> createState() => _TagihanScreenState();
}

class _TagihanScreenState extends State<TagihanScreen> {
  final _rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<PembayaranProvider>().loadTagihan();
    });
  }

  Future<void> _bukaForm() async {
    await Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => const TagihanFormScreen()));
    if (mounted) context.read<PembayaranProvider>().loadTagihan();
  }

  int _toInt(Object? value) => (value as num?)?.toInt() ?? 0;

  @override
  Widget build(BuildContext context) {
    return Consumer<PembayaranProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading && provider.tagihan.isEmpty) {
          return const LoadingView(message: 'Memuat tagihan...');
        }

        if (provider.errorMessage != null && provider.tagihan.isEmpty) {
          return ErrorView(
            message: 'Gagal memuat tagihan:\n${provider.errorMessage}',
            onRetry: () {
              provider.loadTagihan();
            },
          );
        }

        if (provider.isEmpty) {
          return EmptyView(
            message: 'Belum ada tagihan.',
            icon: Icons.receipt_long_outlined,
            actionLabel: 'Buat tagihan',
            onAction: _bukaForm,
          );
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(
                children: [
                  Text(
                    'Daftar Tagihan',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: provider.isSaving ? null : _bukaForm,
                    icon: const Icon(Icons.add),
                    label: const Text('Buat'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: provider.loadTagihan,
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: provider.tagihan.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = provider.tagihan[index];
                    final total = _toInt(item['total_tagihan']);
                    final paid = _toInt(item['total_terbayar']);
                    final members = _toInt(item['jumlah_anggota']);
                    final progress = total == 0
                        ? 0.0
                        : (paid / total).clamp(0.0, 1.0);

                    return GestureDetector(
                      onTap: () {
                        final id = item['id'] as int?;
                        if (id == null) return;

                        Navigator.of(context).push<void>(
                          MaterialPageRoute(
                            builder: (_) => TagihanDetailScreen(
                              tagihanId: id,
                              namaTagihan:
                                  item['nama'] as String? ?? 'Detail Tagihan',
                            ),
                          ),
                        );
                      },
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['nama'] as String? ?? 'Tanpa nama',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              const SizedBox(height: 8),
                              Text('$members anggota'),
                              const SizedBox(height: 4),
                              Text(
                                'Terkumpul ${_rupiah.format(paid)} dari ${_rupiah.format(total)}',
                              ),
                              const SizedBox(height: 10),
                              LinearProgressIndicator(value: progress),
                              const SizedBox(height: 6),
                              Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  total == 0
                                      ? 'Belum ada anggota'
                                      : '${(progress * 100).round()}% terbayar',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
