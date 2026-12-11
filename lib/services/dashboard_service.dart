import '../models/dashboard_data.dart';
import 'database_service.dart';

class DashboardService {
  DashboardService({DatabaseService? databaseService})
    : _databaseService = databaseService ?? DatabaseService.instance;

  final DatabaseService _databaseService;

  Future<DashboardData> getDashboardData() async {
    final db = await _databaseService.database;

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

    final financialRows = await db.rawQuery('''
      SELECT
        COALESCE(SUM(
          CASE WHEN jenis = 'masuk' THEN nominal ELSE 0 END
        ), 0) AS total_pemasukan,
        COALESCE(SUM(
          CASE WHEN jenis = 'keluar' THEN nominal ELSE 0 END
        ), 0) AS total_pengeluaran
      FROM transaksi
      WHERE is_deleted = 0
    ''');
    final financial = financialRows.first;

    final memberRows = await db.rawQuery('''
      SELECT COUNT(*) AS jumlah
      FROM anggota
      WHERE status = 'aktif' AND is_deleted = 0
    ''');
    final jumlahAnggota = _toInt(memberRows.first['jumlah']);

    final obligationRows = await db.rawQuery('''
      SELECT
        ta.anggota_id,
        SUM(ta.nominal_tagihan) AS total_tagihan,
        SUM(
          COALESCE(
            (
              SELECT SUM(p.nominal)
              FROM pembayaran p
              WHERE p.tagihan_anggota_id = ta.id
            ),
            0
          )
        ) AS total_terbayar
      FROM tagihan_anggota ta
      JOIN tagihan t ON t.id = ta.tagihan_id
      JOIN anggota a ON a.id = ta.anggota_id
      WHERE t.is_deleted = 0
        AND a.status = 'aktif'
        AND a.is_deleted = 0
      GROUP BY ta.anggota_id
    ''');

    var anggotaLunas = 0;
    var anggotaBelumLunas = 0;

    for (final row in obligationRows) {
      final totalTagihan = _toInt(row['total_tagihan']);
      final totalTerbayar = _toInt(row['total_terbayar']);

      if (totalTagihan > 0 && totalTerbayar >= totalTagihan) {
        anggotaLunas++;
      } else {
        anggotaBelumLunas++;
      }
    }

    final transaksiTerbaru = await db.rawQuery('''
      SELECT
        tr.id,
        tr.jenis,
        tr.nominal,
        tr.tanggal,
        tr.keterangan,
        k.nama AS kategori_nama
      FROM transaksi tr
      JOIN kategori k ON k.id = tr.kategori_id
      WHERE tr.is_deleted = 0
      ORDER BY tr.tanggal DESC, tr.id DESC
      LIMIT 5
    ''');

    final now = DateTime.now();
    final firstMonth = DateTime(now.year, now.month - 5, 1);
    final startDate =
        '${firstMonth.year}-${firstMonth.month.toString().padLeft(2, '0')}-01';

    final monthlyRows = await db.rawQuery(
      '''
      SELECT
        substr(tanggal, 1, 7) AS bulan,
        COALESCE(SUM(
          CASE WHEN jenis = 'masuk' THEN nominal ELSE 0 END
        ), 0) AS pemasukan,
        COALESCE(SUM(
          CASE WHEN jenis = 'keluar' THEN nominal ELSE 0 END
        ), 0) AS pengeluaran
      FROM transaksi
      WHERE is_deleted = 0 AND tanggal >= ?
      GROUP BY substr(tanggal, 1, 7)
      ORDER BY bulan ASC
      ''',
      [startDate],
    );

    final monthlyByKey = <String, Map<String, int>>{};
    for (final row in monthlyRows) {
      final key = row['bulan'] as String;
      monthlyByKey[key] = {
        'pemasukan': _toInt(row['pemasukan']),
        'pengeluaran': _toInt(row['pengeluaran']),
      };
    }

    const monthNames = [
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

    final arusKasBulanan = List.generate(6, (index) {
      final month = DateTime(firstMonth.year, firstMonth.month + index, 1);
      final key = '${month.year}-${month.month.toString().padLeft(2, '0')}';
      final totals = monthlyByKey[key] ?? const <String, int>{};

      return ArusKasBulanan(
        label: monthNames[month.month - 1],
        pemasukan: totals['pemasukan'] ?? 0,
        pengeluaran: totals['pengeluaran'] ?? 0,
      );
    });

    return DashboardData(
      saldoAwal: saldoAwal,
      totalPemasukan: _toInt(financial['total_pemasukan']),
      totalPengeluaran: _toInt(financial['total_pengeluaran']),
      jumlahAnggota: jumlahAnggota,
      anggotaLunas: anggotaLunas,
      anggotaBelumLunas: anggotaBelumLunas,
      transaksiTerbaru: transaksiTerbaru,
      arusKasBulanan: arusKasBulanan,
    );
  }

  int _toInt(Object? value) => (value as num?)?.toInt() ?? 0;
}
