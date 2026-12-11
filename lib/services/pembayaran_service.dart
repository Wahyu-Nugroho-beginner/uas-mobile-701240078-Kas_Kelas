import 'database_service.dart';

class PembayaranService {
  PembayaranService({DatabaseService? databaseService})
    : _databaseService = databaseService ?? DatabaseService.instance;

  final DatabaseService _databaseService;

  Future<int> catatPembayaran({
    required int tagihanAnggotaId,
    required int nominal,
    DateTime? tanggal,
    String? keterangan,
  }) async {
    if (tagihanAnggotaId <= 0) {
      throw ArgumentError.value(
        tagihanAnggotaId,
        'tagihanAnggotaId',
        'ID tagihan anggota tidak valid.',
      );
    }
    if (nominal <= 0) {
      throw ArgumentError.value(
        nominal,
        'nominal',
        'Nominal pembayaran harus lebih dari nol.',
      );
    }

    final tanggalPembayaran = tanggal ?? DateTime.now();
    final db = await _databaseService.database;

    return db.transaction((txn) async {
      final rows = await txn.rawQuery(
        '''
        SELECT
          ta.nominal_tagihan,
          t.is_deleted,
          COALESCE(
            (
              SELECT SUM(p.nominal)
              FROM pembayaran p
              WHERE p.tagihan_anggota_id = ta.id
            ),
            0
          ) AS total_terbayar
        FROM tagihan_anggota ta
        JOIN tagihan t ON t.id = ta.tagihan_id
        WHERE ta.id = ?
        ''',
        [tagihanAnggotaId],
      );

      if (rows.isEmpty) {
        throw StateError('Tagihan anggota tidak ditemukan.');
      }

      final row = rows.first;
      if (row['is_deleted'] == 1) {
        throw StateError('Tagihan sudah diarsipkan.');
      }

      final nominalTagihan = row['nominal_tagihan'] as int;
      final totalTerbayar = row['total_terbayar'] as int;
      final sisaTagihan = nominalTagihan - totalTerbayar;

      if (sisaTagihan <= 0) {
        throw StateError('Tagihan ini sudah lunas.');
      }
      if (nominal > sisaTagihan) {
        throw ArgumentError(
          'Pembayaran melebihi sisa tagihan sebesar Rp$sisaTagihan.',
        );
      }

      final kategoriRows = await txn.query(
        'kategori',
        columns: ['id'],
        where: 'nama = ? AND jenis = ?',
        whereArgs: ['Pembayaran Kas', 'masuk'],
        limit: 1,
      );

      if (kategoriRows.isEmpty) {
        throw StateError(
          'Kategori pemasukan "Pembayaran Kas" tidak ditemukan.',
        );
      }

      final kategoriId = kategoriRows.first['id'] as int;
      final catatan = keterangan?.trim();

      final transaksiId = await txn.insert('transaksi', {
        'kategori_id': kategoriId,
        'jenis': 'masuk',
        'nominal': nominal,
        'tanggal': tanggalPembayaran.toIso8601String(),
        'keterangan': catatan == null || catatan.isEmpty
            ? 'Pembayaran tagihan'
            : catatan,
        'is_deleted': 0,
      });

      return txn.insert('pembayaran', {
        'tagihan_anggota_id': tagihanAnggotaId,
        'transaksi_id': transaksiId,
        'nominal': nominal,
        'tanggal': tanggalPembayaran.toIso8601String(),
      });
    });
  }

  Future<List<Map<String, Object?>>> getRiwayatPembayaran(
    int tagihanAnggotaId,
  ) async {
    if (tagihanAnggotaId <= 0) {
      throw ArgumentError.value(
        tagihanAnggotaId,
        'tagihanAnggotaId',
        'ID tagihan anggota tidak valid.',
      );
    }

    final db = await _databaseService.database;

    return db.rawQuery(
      '''
      SELECT
        p.id,
        p.tagihan_anggota_id,
        p.transaksi_id,
        p.nominal,
        p.tanggal,
        tr.keterangan
      FROM pembayaran p
      JOIN transaksi tr ON tr.id = p.transaksi_id
      WHERE p.tagihan_anggota_id = ?
      ORDER BY p.tanggal DESC, p.id DESC
      ''',
      [tagihanAnggotaId],
    );
  }
}
