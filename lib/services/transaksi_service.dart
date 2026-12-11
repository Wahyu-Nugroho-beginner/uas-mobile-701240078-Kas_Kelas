import 'package:sqflite/sqflite.dart';

import '../models/jenis_transaksi.dart';
import '../models/kategori.dart';
import '../models/transaksi.dart';
import 'database_service.dart';

class TransaksiService {
  TransaksiService({DatabaseService? databaseService})
    : _databaseService = databaseService ?? DatabaseService.instance;

  final DatabaseService _databaseService;

  Future<List<Kategori>> getKategori(JenisTransaksi jenis) async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'kategori',
      where: 'jenis = ?',
      whereArgs: [jenis.name],
      orderBy: 'nama COLLATE NOCASE ASC',
    );

    return rows.map(Kategori.fromMap).toList(growable: false);
  }

  Future<List<Map<String, Object?>>> getTransaksi({
    JenisTransaksi? jenis,
  }) async {
    final db = await _databaseService.database;
    final whereJenis = jenis == null ? '' : 'AND tr.jenis = ?';
    final args = jenis == null ? <Object?>[] : <Object?>[jenis.name];

    return db.rawQuery('''
      SELECT
        tr.*,
        k.nama AS kategori_nama
      FROM transaksi tr
      JOIN kategori k ON k.id = tr.kategori_id
      WHERE tr.is_deleted = 0
      $whereJenis
      ORDER BY tr.tanggal DESC, tr.id DESC
      ''', args);
  }

  Future<int> tambahTransaksi(Transaksi transaksi) async {
    _validate(transaksi);

    final db = await _databaseService.database;
    return db.transaction((txn) async {
      await _pastikanKategoriSesuai(txn, transaksi);

      return txn.insert('transaksi', {
        'kategori_id': transaksi.kategoriId,
        'jenis': transaksi.jenis.name,
        'nominal': transaksi.nominal,
        'tanggal': transaksi.tanggal.toIso8601String(),
        'keterangan': _trimOrNull(transaksi.keterangan),
        'is_deleted': 0,
      });
    });
  }

  Future<void> ubahTransaksi(Transaksi transaksi) async {
    _validate(transaksi);

    final id = transaksi.id;
    if (id == null || id <= 0) {
      throw ArgumentError('ID transaksi wajib tersedia untuk mengubah data.');
    }

    final db = await _databaseService.database;
    await db.transaction((txn) async {
      await _pastikanBukanPembayaran(txn, id);
      await _pastikanKategoriSesuai(txn, transaksi);

      final updated = await txn.update(
        'transaksi',
        {
          'kategori_id': transaksi.kategoriId,
          'jenis': transaksi.jenis.name,
          'nominal': transaksi.nominal,
          'tanggal': transaksi.tanggal.toIso8601String(),
          'keterangan': _trimOrNull(transaksi.keterangan),
        },
        where: 'id = ? AND is_deleted = 0',
        whereArgs: [id],
      );

      if (updated == 0) {
        throw StateError('Transaksi tidak ditemukan atau sudah dihapus.');
      }
    });
  }

  Future<void> hapusTransaksi(int id) async {
    if (id <= 0) {
      throw ArgumentError.value(id, 'id', 'ID transaksi tidak valid.');
    }

    final db = await _databaseService.database;
    await db.transaction((txn) async {
      await _pastikanBukanPembayaran(txn, id);

      final updated = await txn.update(
        'transaksi',
        {'is_deleted': 1},
        where: 'id = ? AND is_deleted = 0',
        whereArgs: [id],
      );

      if (updated == 0) {
        throw StateError('Transaksi tidak ditemukan atau sudah dihapus.');
      }
    });
  }

  Future<void> _pastikanKategoriSesuai(
    DatabaseExecutor db,
    Transaksi transaksi,
  ) async {
    final rows = await db.query(
      'kategori',
      columns: ['id', 'jenis'],
      where: 'id = ?',
      whereArgs: [transaksi.kategoriId],
      limit: 1,
    );

    if (rows.isEmpty) {
      throw StateError('Kategori transaksi tidak ditemukan.');
    }

    if (rows.first['jenis'] != transaksi.jenis.name) {
      throw ArgumentError('Jenis kategori harus sama dengan jenis transaksi.');
    }
  }

  Future<void> _pastikanBukanPembayaran(
    DatabaseExecutor db,
    int transaksiId,
  ) async {
    final rows = await db.query(
      'pembayaran',
      columns: ['id'],
      where: 'transaksi_id = ?',
      whereArgs: [transaksiId],
      limit: 1,
    );

    if (rows.isNotEmpty) {
      throw StateError(
        'Transaksi pembayaran anggota tidak dapat diedit atau dihapus di sini.',
      );
    }
  }

  void _validate(Transaksi transaksi) {
    if (transaksi.kategoriId <= 0) {
      throw ArgumentError('Kategori transaksi wajib dipilih.');
    }
    if (transaksi.nominal <= 0) {
      throw ArgumentError('Nominal transaksi harus lebih dari nol.');
    }
  }

  String? _trimOrNull(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
