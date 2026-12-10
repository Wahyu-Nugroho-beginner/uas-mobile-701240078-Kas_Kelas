class Pembayaran {
  const Pembayaran({
    this.id,
    required this.tagihanAnggotaId,
    required this.transaksiId,
    required this.nominal,
    required this.tanggal,
  });

  final int? id;
  final int tagihanAnggotaId;
  final int transaksiId;
  final int nominal;
  final DateTime tanggal;

  factory Pembayaran.fromMap(Map<String, Object?> map) {
    return Pembayaran(
      id: map['id'] as int?,
      tagihanAnggotaId: map['tagihan_anggota_id'] as int,
      transaksiId: map['transaksi_id'] as int,
      nominal: map['nominal'] as int,
      tanggal: DateTime.parse(map['tanggal'] as String),
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'tagihan_anggota_id': tagihanAnggotaId,
    'transaksi_id': transaksiId,
    'nominal': nominal,
    'tanggal': tanggal.toIso8601String(),
  };
}
