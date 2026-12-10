import 'package:sqflite/sqflite.dart';

import '../models/anggota.dart';
import 'database_service.dart';

class AnggotaService {
  final DatabaseService _databaseService = DatabaseService.instance;

  Future<List<Anggota>> getAnggota({String? pencarian}) async {
    final db = await _databaseService.database;
    final query = pencarian?.trim() ?? '';

    final rows = await db.query(
      'anggota',
      where: query.isEmpty
          ? 'is_deleted = 0'
          : 'is_deleted = 0 AND (nama LIKE ? OR nim LIKE ?)',
      whereArgs: query.isEmpty ? null : ['%$query%', '%$query%'],
      orderBy: 'nama COLLATE NOCASE ASC',
    );

    return rows.map(Anggota.fromMap).toList(growable: false);
  }

  Future<Anggota?> getAnggotaById(int id) async {
    final db = await _databaseService.database;
    final rows = await db.query(
      'anggota',
      where: 'id = ? AND is_deleted = 0',
      whereArgs: [id],
      limit: 1,
    );

    if (rows.isEmpty) return null;
    return Anggota.fromMap(rows.first);
  }

  Future<int> tambahAnggota(Anggota anggota) async {
    _validate(anggota);

    final db = await _databaseService.database;
    final nim = anggota.nim.trim();

    return db.transaction((txn) async {
      await _ensureUniqueNim(txn, nim);

      return txn.insert('anggota', _toDatabaseMap(anggota, nim: nim));
    });
  }

  Future<void> ubahAnggota(Anggota anggota) async {
    _validate(anggota);

    final id = anggota.id;
    if (id == null) {
      throw ArgumentError('ID anggota wajib ada untuk mengubah data.');
    }

    final db = await _databaseService.database;
    final nim = anggota.nim.trim();

    await db.transaction((txn) async {
      await _ensureUniqueNim(txn, nim, kecualiId: id);

      final changes = await txn.update(
        'anggota',
        _toDatabaseMap(anggota, nim: nim),
        where: 'id = ? AND is_deleted = 0',
        whereArgs: [id],
      );

      if (changes == 0) {
        throw StateError('Anggota tidak ditemukan atau sudah dihapus.');
      }
    });
  }

  Future<void> hapusAnggota(int id) async {
    final db = await _databaseService.database;

    final changes = await db.update(
      'anggota',
      {'is_deleted': 1, 'status': 'nonaktif'},
      where: 'id = ? AND is_deleted = 0',
      whereArgs: [id],
    );

    if (changes == 0) {
      throw StateError('Anggota tidak ditemukan atau sudah dihapus.');
    }
  }

  Future<void> _ensureUniqueNim(
    DatabaseExecutor db,
    String nim, {
    int? kecualiId,
  }) async {
    final rows = await db.query(
      'anggota',
      columns: ['id'],
      where: kecualiId == null ? 'nim = ?' : 'nim = ? AND id != ?',
      whereArgs: kecualiId == null ? [nim] : [nim, kecualiId],
      limit: 1,
    );

    if (rows.isNotEmpty) {
      throw ArgumentError.value(nim, 'nim', 'NIM/NIS sudah digunakan.');
    }
  }

  Map<String, Object?> _toDatabaseMap(Anggota anggota, {required String nim}) {
    return {
      'nama': anggota.nama.trim(),
      'nim': nim,
      'no_hp': anggota.noHp?.trim(),
      'jenis_kelamin': anggota.jenisKelamin,
      'status': anggota.status,
      'is_deleted': anggota.isDeleted ? 1 : 0,
    };
  }

  void _validate(Anggota anggota) {
    if (anggota.nama.trim().isEmpty) {
      throw ArgumentError('Nama anggota tidak boleh kosong.');
    }
    if (anggota.nim.trim().isEmpty) {
      throw ArgumentError('NIM/NIS tidak boleh kosong.');
    }
    if (anggota.status != 'aktif' && anggota.status != 'nonaktif') {
      throw ArgumentError('Status anggota tidak valid.');
    }
  }
}
