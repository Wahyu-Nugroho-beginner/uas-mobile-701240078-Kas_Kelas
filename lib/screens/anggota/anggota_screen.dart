import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/anggota.dart';
import '../../providers/anggota_provider.dart';
import 'anggota_detail_screen.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

class AnggotaScreen extends StatefulWidget {
  const AnggotaScreen({super.key});

  @override
  State<AnggotaScreen> createState() => _AnggotaScreenState();
}

class _AnggotaScreenState extends State<AnggotaScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AnggotaProvider>().loadAnggota();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _searchController,
            onChanged: (value) {
              context.read<AnggotaProvider>().loadAnggota(query: value);
            },
            decoration: InputDecoration(
              hintText: 'Cari nama atau NIM/NIS',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                tooltip: 'Hapus pencarian',
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  context.read<AnggotaProvider>().loadAnggota();
                },
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
        Expanded(
          child: Consumer<AnggotaProvider>(
            builder: (context, provider, _) {
              if (provider.isLoading) {
                return const LoadingView(message: 'Memuat anggota...');
              }

              if (provider.errorMessage != null) {
                return ErrorView(
                  message: 'Gagal memuat anggota:\n${provider.errorMessage}',
                  onRetry: () {
                    provider.loadAnggota(query: _searchController.text);
                  },
                );
              }

              if (provider.isEmpty) {
                return const EmptyView(
                  message: 'Belum ada anggota. Tambahkan anggota pertama.',
                  icon: Icons.people_outline,
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                itemCount: provider.anggota.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final Anggota anggota = provider.anggota[index];

                  return Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      leading: CircleAvatar(
                        child: Text(
                          anggota.nama.isEmpty
                              ? '?'
                              : anggota.nama[0].toUpperCase(),
                        ),
                      ),
                      title: Text(
                        anggota.nama,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      subtitle: Text('NIM/NIS: ${anggota.nim}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        Navigator.of(context).push<void>(
                          MaterialPageRoute(
                            builder: (_) =>
                                AnggotaDetailScreen(anggota: anggota),
                          ),
                        );
                      },
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
