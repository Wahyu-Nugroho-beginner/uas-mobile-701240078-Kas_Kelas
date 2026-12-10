import 'jenis_transaksi.dart';

class Kategori {
  const Kategori({
    this.id,
    required this.nama,
    required this.jenis,
    this.isDefault = false,
  });

  final int? id;
  final String nama;
  final JenisTransaksi jenis;
  final bool isDefault;

  factory Kategori.fromMap(Map<String, Object?> map) {
    return Kategori(
      id: map['id'] as int?,
      nama: map['nama'] as String,
      jenis: JenisTransaksi.fromDatabase(map['jenis']),
      isDefault: (map['is_default'] as int? ?? 0) == 1,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'nama': nama,
    'jenis': jenis.name,
    'is_default': isDefault ? 1 : 0,
  };
}
