import '../models/tagihan.dart';
import 'database_service.dart';

class TagihanService {
  TagihanService({DatabaseService? databaseService})
    : _databaseService = databaseService ?? DatabaseService.instance;

  final DatabaseService _databaseService;

  Future<List<Map<String, Object?>>> getTagihan({
    bool termasukDiarsipkan = false,
  }) async {
    final db = await _databaseService.database;

    return db.rawQuery('''
      SELECT
        t.*,
        (
          SELECT COUNT(*)
          FROM tagihan_anggota ta
          WHERE ta.tagihan_id = t.id
        ) AS jumlah_anggota,
        (
          SELECT COALESCE(SUM(ta.nominal_tagihan), 0)
          FROM tagihan_anggota ta
          WHERE ta.tagihan_id = t.id
        ) AS total_tagihan,
        (
          SELECT COALESCE(SUM(p.nominal), 0)
          FROM tagihan_anggota ta
          JOIN pembayaran p ON p.tagihan_anggota_id = ta.id
          WHERE ta.tagihan_id = t.id
        ) AS total_terbayar
      FROM tagihan t
      ${termasukDiarsipkan ? '' : 'WHERE t.is_deleted = 0'}
      ORDER BY t.tanggal_dibuat DESC, t.id DESC
      ''');
  }

  Future<int> tambahTagihan(
    Tagihan tagihan, {
    required List<int> anggotaIds,
    Map<int, int>? nominalPerAnggota,
  }) async {
    _validateTagihan(tagihan);

    final anggotaUnik = anggotaIds.toSet();
    if (anggotaUnik.isEmpty) {
      throw ArgumentError('Pilih minimal satu anggota untuk tagihan.');
    }
    if (anggotaUnik.any((id) => id <= 0)) {
      throw ArgumentError('ID anggota tidak valid.');
    }

    final nominalAnggota = nominalPerAnggota ?? const <int, int>{};
    for (final entry in nominalAnggota.entries) {
      if (!anggotaUnik.contains(entry.key)) {
        throw ArgumentError(
          'Nominal diberikan untuk anggota yang tidak dipilih.',
        );
      }
      if (entry.value <= 0) {
        throw ArgumentError('Nominal tagihan anggota harus lebih dari nol.');
      }
    }

    final db = await _databaseService.database;

    return db.transaction((txn) async {
      final placeholders = List.filled(anggotaUnik.length, '?').join(', ');
      final anggotaAktif = await txn.rawQuery('''
        SELECT id
        FROM anggota
        WHERE is_deleted = 0
          AND status = 'aktif'
          AND id IN ($placeholders)
        ''', anggotaUnik.toList());

      if (anggotaAktif.length != anggotaUnik.length) {
        throw StateError(
          'Ada anggota yang tidak ditemukan atau sudah nonaktif.',
        );
      }

      final tagihanId = await txn.insert('tagihan', {
        'nama': tagihan.nama.trim(),
        'nominal_default': tagihan.nominalDefault,
        'tanggal_dibuat': tagihan.tanggalDibuat.toIso8601String(),
        'batas_pembayaran': tagihan.batasPembayaran?.toIso8601String(),
        'keterangan': _nullableTrim(tagihan.keterangan),
        'is_deleted': 0,
      });

      for (final anggotaId in anggotaUnik) {
        await txn.insert('tagihan_anggota', {
          'tagihan_id': tagihanId,
          'anggota_id': anggotaId,
          'nominal_tagihan':
              nominalAnggota[anggotaId] ?? tagihan.nominalDefault,
        });
      }

      return tagihanId;
    });
  }

  Future<List<Map<String, Object?>>> getAnggotaTagihan(int tagihanId) async {
    if (tagihanId <= 0) {
      throw ArgumentError.value(tagihanId, 'tagihanId', 'ID tidak valid.');
    }

    final db = await _databaseService.database;

    return db.rawQuery(
      '''
      SELECT
        ta.id AS tagihan_anggota_id,
        ta.tagihan_id,
        ta.anggota_id,
        ta.nominal_tagihan,
        a.nama,
        a.nim,
        COALESCE(
          (
            SELECT SUM(p.nominal)
            FROM pembayaran p
            WHERE p.tagihan_anggota_id = ta.id
          ),
          0
        ) AS total_terbayar
      FROM tagihan_anggota ta
      JOIN anggota a ON a.id = ta.anggota_id
      WHERE ta.tagihan_id = ?
      ORDER BY a.nama COLLATE NOCASE ASC
      ''',
      [tagihanId],
    );
  }

  Future<void> arsipkanTagihan(int tagihanId) async {
    if (tagihanId <= 0) {
      throw ArgumentError.value(tagihanId, 'tagihanId', 'ID tidak valid.');
    }

    final db = await _databaseService.database;
    final updated = await db.update(
      'tagihan',
      {'is_deleted': 1},
      where: 'id = ? AND is_deleted = 0',
      whereArgs: [tagihanId],
    );

    if (updated == 0) {
      throw StateError('Tagihan tidak ditemukan atau sudah diarsipkan.');
    }
  }

  void _validateTagihan(Tagihan tagihan) {
    if (tagihan.nama.trim().isEmpty) {
      throw ArgumentError('Nama tagihan wajib diisi.');
    }
    if (tagihan.nominalDefault <= 0) {
      throw ArgumentError('Nominal tagihan harus lebih dari nol.');
    }
  }

  String? _nullableTrim(String? value) {
    final trimmed = value?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
