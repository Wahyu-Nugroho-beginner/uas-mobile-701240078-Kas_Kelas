import 'package:sqflite/sqflite.dart';

import '../models/pengaturan.dart';
import 'database_service.dart';

class PengaturanService {
  PengaturanService({DatabaseService? databaseService})
    : _databaseService = databaseService ?? DatabaseService.instance;

  final DatabaseService _databaseService;

  Future<Pengaturan> getPengaturan() async {
    final db = await _databaseService.database;
    var rows = await db.query(
      'pengaturan',
      where: 'id = ?',
      whereArgs: [1],
      limit: 1,
    );

    if (rows.isEmpty) {
      await db.insert('pengaturan', {
        'id': 1,
        'saldo_awal': 0,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
      rows = await db.query(
        'pengaturan',
        where: 'id = ?',
        whereArgs: [1],
        limit: 1,
      );
    }

    if (rows.isEmpty) {
      throw StateError('Data pengaturan tidak dapat dibuat atau dimuat.');
    }

    return Pengaturan.fromMap(rows.first);
  }

  Future<void> simpanPengaturan(Pengaturan pengaturan) async {
    if (pengaturan.id != 1) {
      throw ArgumentError('ID pengaturan harus 1.');
    }
    if (pengaturan.saldoAwal < 0) {
      throw ArgumentError('Saldo awal tidak boleh negatif.');
    }

    final db = await _databaseService.database;

    await db.insert('pengaturan', {
      'id': 1,
      'nama_bendahara': _clean(pengaturan.namaBendahara),
      'nama_kelas': _clean(pengaturan.namaKelas),
      'nama_sekolah': _clean(pengaturan.namaSekolah),
      'tahun_ajaran': _clean(pengaturan.tahunAjaran),
      'saldo_awal': pengaturan.saldoAwal,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  String? _clean(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
