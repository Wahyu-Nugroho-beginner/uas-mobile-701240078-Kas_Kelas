import 'jenis_transaksi.dart';

class Transaksi {
  const Transaksi({
    this.id,
    required this.kategoriId,
    required this.jenis,
    required this.nominal,
    required this.tanggal,
    this.keterangan,
    this.isDeleted = false,
  });

  final int? id;
  final int kategoriId;
  final JenisTransaksi jenis;
  final int nominal;
  final DateTime tanggal;
  final String? keterangan;
  final bool isDeleted;

  factory Transaksi.fromMap(Map<String, Object?> map) {
    return Transaksi(
      id: map['id'] as int?,
      kategoriId: map['kategori_id'] as int,
      jenis: JenisTransaksi.fromDatabase(map['jenis']),
      nominal: map['nominal'] as int,
      tanggal: DateTime.parse(map['tanggal'] as String),
      keterangan: map['keterangan'] as String?,
      isDeleted: (map['is_deleted'] as int? ?? 0) == 1,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'kategori_id': kategoriId,
    'jenis': jenis.name,
    'nominal': nominal,
    'tanggal': tanggal.toIso8601String(),
    'keterangan': keterangan,
    'is_deleted': isDeleted ? 1 : 0,
  };
}
