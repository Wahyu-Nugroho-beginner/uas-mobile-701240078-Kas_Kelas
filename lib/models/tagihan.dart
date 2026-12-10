class Tagihan {
  const Tagihan({
    this.id,
    required this.nama,
    required this.nominalDefault,
    required this.tanggalDibuat,
    this.batasPembayaran,
    this.keterangan,
    this.isDeleted = false,
  });

  final int? id;
  final String nama;
  final int nominalDefault;
  final DateTime tanggalDibuat;
  final DateTime? batasPembayaran;
  final String? keterangan;
  final bool isDeleted;

  factory Tagihan.fromMap(Map<String, Object?> map) {
    final batas = map['batas_pembayaran'] as String?;

    return Tagihan(
      id: map['id'] as int?,
      nama: map['nama'] as String,
      nominalDefault: map['nominal_default'] as int,
      tanggalDibuat: DateTime.parse(map['tanggal_dibuat'] as String),
      batasPembayaran: batas == null ? null : DateTime.parse(batas),
      keterangan: map['keterangan'] as String?,
      isDeleted: (map['is_deleted'] as int? ?? 0) == 1,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'nama': nama,
    'nominal_default': nominalDefault,
    'tanggal_dibuat': tanggalDibuat.toIso8601String(),
    'batas_pembayaran': batasPembayaran?.toIso8601String(),
    'keterangan': keterangan,
    'is_deleted': isDeleted ? 1 : 0,
  };
}
