import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/dashboard_data.dart';
import '../../providers/dashboard_provider.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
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
      if (mounted) context.read<DashboardProvider>().loadDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DashboardProvider>(
      builder: (context, provider, _) {
        final data = provider.data;

        if (provider.isLoading && data == null) {
          return const LoadingView(message: 'Memuat ringkasan kas...');
        }

        if (provider.errorMessage != null && data == null) {
          return ErrorView(
            message: 'Gagal memuat dashboard:\n${provider.errorMessage}',
            onRetry: () {
              provider.loadDashboard();
            },
          );
        }

        if (data == null) {
          return const EmptyView(
            message: 'Ringkasan dashboard belum tersedia.',
            icon: Icons.dashboard_outlined,
          );
        }

        return RefreshIndicator(
          onRefresh: provider.loadDashboard,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _SaldoCard(saldo: _rupiah.format(data.saldo)),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, constraints) {
                  final cardWidth = (constraints.maxWidth - 12) / 2;

                  return Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      SizedBox(
                        width: cardWidth,
                        child: _RingkasanCard(
                          judul: 'Pemasukan',
                          nilai: _rupiah.format(data.totalPemasukan),
                          ikon: Icons.arrow_downward,
                          warna: Colors.green,
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _RingkasanCard(
                          judul: 'Pengeluaran',
                          nilai: _rupiah.format(data.totalPengeluaran),
                          ikon: Icons.arrow_upward,
                          warna: Theme.of(context).colorScheme.error,
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _RingkasanCard(
                          judul: 'Jumlah Anggota',
                          nilai: '${data.jumlahAnggota}',
                          ikon: Icons.people_outline,
                          warna: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _RingkasanCard(
                          judul: 'Sudah Lunas',
                          nilai: '${data.anggotaLunas}',
                          ikon: Icons.check_circle_outline,
                          warna: Colors.green,
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _RingkasanCard(
                          judul: 'Belum Lunas',
                          nilai: '${data.anggotaBelumLunas}',
                          ikon: Icons.pending_outlined,
                          warna: Colors.orange,
                        ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              _GrafikCard(data: data),
              const SizedBox(height: 20),
              Text(
                'Transaksi Terbaru',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              if (data.transaksiTerbaru.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Belum ada transaksi.'),
                  ),
                )
              else
                ...data.transaksiTerbaru.map((transaksi) {
                  final jenis = transaksi['jenis'] as String? ?? 'masuk';
                  final nominal = (transaksi['nominal'] as num?)?.toInt() ?? 0;
                  final tanggal = DateTime.tryParse(
                    transaksi['tanggal'] as String? ?? '',
                  );

                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Icon(
                          jenis == 'masuk'
                              ? Icons.arrow_downward
                              : Icons.arrow_upward,
                        ),
                      ),
                      title: Text(
                        transaksi['kategori_nama'] as String? ?? 'Transaksi',
                      ),
                      subtitle: Text(
                        [
                          if (tanggal != null) _tanggal.format(tanggal),
                          if (transaksi['keterangan'] != null)
                            transaksi['keterangan'] as String,
                        ].join(' • '),
                      ),
                      trailing: Text(
                        '${jenis == 'masuk' ? '+' : '-'}${_rupiah.format(nominal)}',
                        style: TextStyle(
                          color: jenis == 'masuk'
                              ? Colors.green.shade700
                              : Theme.of(context).colorScheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  );
                }),
            ],
          ),
        );
      },
    );
  }
}

class _SaldoCard extends StatelessWidget {
  const _SaldoCard({required this.saldo});

  final String saldo;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Total Saldo'),
            const SizedBox(height: 8),
            Text(
              saldo,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class _RingkasanCard extends StatelessWidget {
  const _RingkasanCard({
    required this.judul,
    required this.nilai,
    required this.ikon,
    required this.warna,
  });

  final String judul;
  final String nilai;
  final IconData ikon;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(ikon, color: warna),
            const SizedBox(height: 10),
            Text(judul, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 4),
            Text(
              nilai,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class _GrafikCard extends StatelessWidget {
  const _GrafikCard({required this.data});

  final DashboardData data;

  @override
  Widget build(BuildContext context) {
    final maxValue = data.arusKasBulanan.fold<int>(
      0,
      (current, month) => [
        current,
        month.pemasukan,
        month.pengeluaran,
      ].reduce((a, b) => a > b ? a : b),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pemasukan & Pengeluaran',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            const Wrap(
              spacing: 16,
              children: [
                _LegendaWarna(warna: Colors.green, label: 'Masuk'),
                _LegendaWarna(warna: Colors.orange, label: 'Keluar'),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 190,
              child: BarChart(
                BarChartData(
                  maxY: maxValue == 0 ? 1 : maxValue * 1.2,
                  barTouchData: BarTouchData(enabled: false),
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 ||
                              index >= data.arusKasBulanan.length) {
                            return const SizedBox.shrink();
                          }

                          return SideTitleWidget(
                            meta: meta,
                            child: Text(data.arusKasBulanan[index].label),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: [
                    for (
                      var index = 0;
                      index < data.arusKasBulanan.length;
                      index++
                    )
                      BarChartGroupData(
                        x: index,
                        barsSpace: 4,
                        barRods: [
                          BarChartRodData(
                            toY: data.arusKasBulanan[index].pemasukan
                                .toDouble(),
                            color: Colors.green,
                            width: 10,
                            borderRadius: BorderRadius.circular(3),
                          ),
                          BarChartRodData(
                            toY: data.arusKasBulanan[index].pengeluaran
                                .toDouble(),
                            color: Colors.orange,
                            width: 10,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendaWarna extends StatelessWidget {
  const _LegendaWarna({required this.warna, required this.label});

  final Color warna;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(radius: 5, backgroundColor: warna),
        const SizedBox(width: 6),
        Text(label),
      ],
    );
  }
}
