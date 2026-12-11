import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/jenis_transaksi.dart';
import '../../providers/laporan_provider.dart';
import '../../services/export_laporan_service.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';

class LaporanScreen extends StatefulWidget {
  const LaporanScreen({super.key});

  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen> {
  DateTime? _dari;
  DateTime? _sampai;
  JenisTransaksi? _jenis;

  final _tanggal = DateFormat('dd/MM/yyyy');
  final _rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  final _exportService = ExportLaporanService();
  bool _isExporting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<LaporanProvider>().loadLaporan();
    });
  }

  Future<void> _pilihTanggal({required bool tanggalMulai}) async {
    final current = tanggalMulai ? _dari : _sampai;
    final selected = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (selected == null || !mounted) return;

    setState(() {
      if (tanggalMulai) {
        _dari = selected;
        if (_sampai != null && selected.isAfter(_sampai!)) {
          _sampai = null;
        }
      } else {
        _sampai = selected;
        if (_dari != null && selected.isBefore(_dari!)) {
          _dari = null;
        }
      }
    });
  }

  Future<void> _terapkanFilter() async {
    await context.read<LaporanProvider>().terapkanFilter(
      dari: _dari,
      sampai: _sampai,
      jenis: _jenis,
    );
  }

  Future<void> _eksporPdf(LaporanProvider provider) async {
    final data = provider.data;
    if (data == null || _isExporting) return;

    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isExporting = true);

    try {
      await _exportService.bagikanPdf(
        data,
        dari: provider.dari,
        sampai: provider.sampai,
      );
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('Laporan PDF siap dibagikan.')),
      );
    } catch (error) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal mengekspor PDF: $error')),
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _eksporExcel(LaporanProvider provider) async {
    final data = provider.data;
    if (data == null || _isExporting) return;

    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isExporting = true);

    try {
      final path = await _exportService.simpanExcel(
        data,
        dari: provider.dari,
        sampai: provider.sampai,
      );
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Excel tersimpan di: $path')),
      );
    } catch (error) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal mengekspor Excel: $error')),
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LaporanProvider>(
      builder: (context, provider, _) {
        final data = provider.data;

        if (provider.isLoading && data == null) {
          return const LoadingView(message: 'Memuat laporan...');
        }

        if (provider.errorMessage != null && data == null) {
          return ErrorView(
            message: 'Gagal memuat laporan:\n${provider.errorMessage}',
            onRetry: () {
              provider.loadLaporan();
            },
          );
        }

        return RefreshIndicator(
          onRefresh: provider.loadLaporan,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildFilterCard(provider),
              if (provider.errorMessage != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Pembaruan laporan gagal: ${provider.errorMessage}',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ],
              if (data == null)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('Data laporan belum tersedia.')),
                )
              else ...[
                const SizedBox(height: 12),
                _SummaryCard(
                  title: 'Saldo Saat Ini',
                  value: _rupiah.format(data.saldo),
                  icon: Icons.account_balance_wallet_outlined,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _SummaryCard(
                        title: 'Pemasukan',
                        value: _rupiah.format(data.totalPemasukan),
                        icon: Icons.arrow_downward,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _SummaryCard(
                        title: 'Pengeluaran',
                        value: _rupiah.format(data.totalPengeluaran),
                        icon: Icons.arrow_upward,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _ChartCard(data: data.arusKasBulanan),
                const SizedBox(height: 16),
                Text(
                  'Riwayat Transaksi',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                if (data.transaksi.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Tidak ada transaksi pada filter ini.'),
                    ),
                  )
                else
                  ...data.transaksi.map((item) {
                    final jenis = item['jenis'] as String? ?? 'masuk';
                    final nominal = (item['nominal'] as num?)?.toInt() ?? 0;
                    final date = DateTime.tryParse(
                      item['tanggal'] as String? ?? '',
                    );

                    return Card(
                      child: ListTile(
                        leading: Icon(
                          jenis == 'masuk'
                              ? Icons.arrow_downward
                              : Icons.arrow_upward,
                        ),
                        title: Text(
                          item['kategori_nama'] as String? ?? 'Transaksi',
                        ),
                        subtitle: Text(
                          [
                            if (date != null) _tanggal.format(date),
                            if (item['keterangan'] != null)
                              item['keterangan'] as String,
                          ].join(' • '),
                        ),
                        trailing: Text(
                          '${jenis == 'masuk' ? '+' : '-'}${_rupiah.format(nominal)}',
                        ),
                      ),
                    );
                  }),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _isExporting
                            ? null
                            : () => _eksporPdf(provider),
                        icon: const Icon(Icons.picture_as_pdf_outlined),
                        label: const Text('Ekspor PDF'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _isExporting
                            ? null
                            : () => _eksporExcel(provider),
                        icon: const Icon(Icons.table_view_outlined),
                        label: const Text('Ekspor Excel'),
                      ),
                    ),
                  ],
                ),
                if (_isExporting)
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Center(child: CircularProgressIndicator()),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildFilterCard(LaporanProvider provider) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Filter Laporan',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _pilihTanggal(tanggalMulai: true),
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(
                    _dari == null ? 'Dari tanggal' : _tanggal.format(_dari!),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => _pilihTanggal(tanggalMulai: false),
                  icon: const Icon(Icons.event_outlined),
                  label: Text(
                    _sampai == null
                        ? 'Sampai tanggal'
                        : _tanggal.format(_sampai!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SegmentedButton<JenisTransaksi?>(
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
              selected: {_jenis},
              onSelectionChanged: (selection) {
                setState(() => _jenis = selection.first);
              },
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _dari = null;
                      _sampai = null;
                      _jenis = null;
                    });
                    provider.resetFilter();
                  },
                  child: const Text('Reset'),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: provider.isLoading ? null : _terapkanFilter,
                  child: provider.isLoading
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Terapkan'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 8),
            Text(title),
            const SizedBox(height: 4),
            Text(
              value,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.data});

  final List<dynamic> data;

  @override
  Widget build(BuildContext context) {
    final maxValue = data.fold<int>(0, (current, month) {
      final values = [
        current,
        month.pemasukan as int,
        month.pengeluaran as int,
      ];
      return values.reduce((a, b) => a > b ? a : b);
    });

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pemasukan & Pengeluaran',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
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
                          if (index < 0 || index >= data.length) {
                            return const SizedBox.shrink();
                          }
                          return SideTitleWidget(
                            meta: meta,
                            child: Text(data[index].label as String),
                          );
                        },
                      ),
                    ),
                  ),
                  barGroups: [
                    for (var index = 0; index < data.length; index++)
                      BarChartGroupData(
                        x: index,
                        barsSpace: 4,
                        barRods: [
                          BarChartRodData(
                            toY: (data[index].pemasukan as int).toDouble(),
                            color: Colors.green,
                            width: 10,
                          ),
                          BarChartRodData(
                            toY: (data[index].pengeluaran as int).toDouble(),
                            color: Colors.orange,
                            width: 10,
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
