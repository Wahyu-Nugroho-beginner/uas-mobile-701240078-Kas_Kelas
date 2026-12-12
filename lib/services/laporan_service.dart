import '../models/dashboard_data.dart';
import '../models/jenis_transaksi.dart';
import '../models/laporan_data.dart';
import 'database_service.dart';

class LaporanService {
  LaporanService({DatabaseService? databaseService})
    : _databaseService = databaseService ?? DatabaseService.instance;

  final DatabaseService _databaseService;

  Future<LaporanData> getLaporan({
    DateTime? dari,
    DateTime? sampai,
    JenisTransaksi? jenis,
  }) async {
    if (dari != null && sampai != null && dari.isAfter(sampai)) {
      throw ArgumentError('Tanggal mulai tidak boleh melewati tanggal akhir.');
    }

    final db = await _databaseService.database;
    final where = <String>['tr.is_deleted = 0'];
    final args = <Object?>[];

    if (dari != null) {
      final awal = DateTime(dari.year, dari.month, dari.day);
      where.add('tr.tanggal >= ?');
      args.add(awal.toIso8601String());
    }

    if (sampai != null) {
      final akhirEksklusif = DateTime(
        sampai.year,
        sampai.month,
        sampai.day,
      ).add(const Duration(days: 1));
      where.add('tr.tanggal < ?');
      args.add(akhirEksklusif.toIso8601String());
    }

    if (jenis != null) {
      where.add('tr.jenis = ?');
      args.add(jenis.name);
    }

    final whereSql = where.join(' AND ');

    final summaryRows = await db.rawQuery('''
      SELECT
        COALESCE(SUM(
          CASE WHEN tr.jenis = 'masuk' THEN tr.nominal ELSE 0 END
        ), 0) AS total_pemasukan,
        COALESCE(SUM(
          CASE WHEN tr.jenis = 'keluar' THEN tr.nominal ELSE 0 END
        ), 0) AS total_pengeluaran
      FROM transaksi tr
      WHERE $whereSql
      ''', args);

    final rows = await db.rawQuery('''
      SELECT
        tr.id,
        tr.jenis,
        tr.nominal,
        tr.tanggal,
        tr.keterangan,
        k.nama AS kategori_nama,
        a.nama AS anggota_nama,
        a.nim AS anggota_nim
      FROM transaksi tr
      JOIN kategori k ON k.id = tr.kategori_id
      LEFT JOIN pembayaran p ON p.transaksi_id = tr.id
      LEFT JOIN tagihan_anggota ta ON ta.id = p.tagihan_anggota_id
      LEFT JOIN anggota a ON a.id = ta.anggota_id
      WHERE $whereSql
      ORDER BY tr.tanggal DESC, tr.id DESC
      ''', args);

    final settingsRows = await db.query(
      'pengaturan',
      columns: ['saldo_awal'],
      where: 'id = ?',
      whereArgs: [1],
      limit: 1,
    );
    final saldoAwal = settingsRows.isEmpty
        ? 0
        : _toInt(settingsRows.first['saldo_awal']);

    final allTimeRows = await db.rawQuery('''
      SELECT
        COALESCE(SUM(
          CASE WHEN jenis = 'masuk' THEN nominal ELSE 0 END
        ), 0) AS pemasukan,
        COALESCE(SUM(
          CASE WHEN jenis = 'keluar' THEN nominal ELSE 0 END
        ), 0) AS pengeluaran
      FROM transaksi
      WHERE is_deleted = 0
    ''');

    final allTime = allTimeRows.first;
    final saldo =
        saldoAwal +
        _toInt(allTime['pemasukan']) -
        _toInt(allTime['pengeluaran']);

    final now = DateTime.now();
    final monthStart = dari == null
        ? DateTime(now.year, now.month - 11, 1)
        : DateTime(dari.year, dari.month, 1);
    final monthEndExclusive = sampai == null
        ? DateTime(now.year, now.month + 1, 1)
        : DateTime(
            sampai.year,
            sampai.month,
            sampai.day,
          ).add(const Duration(days: 1));

    final chartWhere = <String>[
      'is_deleted = 0',
      'tanggal >= ?',
      'tanggal < ?',
    ];
    final chartArgs = <Object?>[
      monthStart.toIso8601String(),
      monthEndExclusive.toIso8601String(),
    ];

    if (jenis != null) {
      chartWhere.add('jenis = ?');
      chartArgs.add(jenis.name);
    }

    final monthlyRows = await db.rawQuery('''
      SELECT
        substr(tanggal, 1, 7) AS bulan,
        COALESCE(SUM(
          CASE WHEN jenis = 'masuk' THEN nominal ELSE 0 END
        ), 0) AS pemasukan,
        COALESCE(SUM(
          CASE WHEN jenis = 'keluar' THEN nominal ELSE 0 END
        ), 0) AS pengeluaran
      FROM transaksi
      WHERE ${chartWhere.join(' AND ')}
      GROUP BY substr(tanggal, 1, 7)
      ORDER BY bulan ASC
      ''', chartArgs);

    final monthTotals = <String, Map<String, int>>{};
    for (final row in monthlyRows) {
      monthTotals[row['bulan'] as String] = {
        'pemasukan': _toInt(row['pemasukan']),
        'pengeluaran': _toInt(row['pengeluaran']),
      };
    }

    const names = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    final monthly = <ArusKasBulanan>[];
    var month = DateTime(monthStart.year, monthStart.month, 1);

    while (month.isBefore(monthEndExclusive)) {
      final key = '${month.year}-${month.month.toString().padLeft(2, '0')}';
      final totals = monthTotals[key] ?? const <String, int>{};

      monthly.add(
        ArusKasBulanan(
          label: names[month.month - 1],
          pemasukan: totals['pemasukan'] ?? 0,
          pengeluaran: totals['pengeluaran'] ?? 0,
        ),
      );

      month = DateTime(month.year, month.month + 1, 1);
    }

    final summary = summaryRows.first;

    return LaporanData(
      saldo: saldo,
      totalPemasukan: _toInt(summary['total_pemasukan']),
      totalPengeluaran: _toInt(summary['total_pengeluaran']),
      transaksi: rows,
      arusKasBulanan: monthly,
    );
  }

  int _toInt(Object? value) => (value as num?)?.toInt() ?? 0;
}
