class TagihanAnggota {
  const TagihanAnggota({
    this.id,
    required this.tagihanId,
    required this.anggotaId,
    required this.nominalTagihan,
  });

  final int? id;
  final int tagihanId;
  final int anggotaId;
  final int nominalTagihan;

  factory TagihanAnggota.fromMap(Map<String, Object?> map) {
    return TagihanAnggota(
      id: map['id'] as int?,
      tagihanId: map['tagihan_id'] as int,
      anggotaId: map['anggota_id'] as int,
      nominalTagihan: map['nominal_tagihan'] as int,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'tagihan_id': tagihanId,
    'anggota_id': anggotaId,
    'nominal_tagihan': nominalTagihan,
  };
}
