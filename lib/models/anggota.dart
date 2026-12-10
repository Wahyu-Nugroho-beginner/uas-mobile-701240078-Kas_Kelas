class Anggota {
  const Anggota({
    this.id,
    required this.nama,
    required this.nim,
    this.noHp,
    this.jenisKelamin,
    this.status = 'aktif',
    this.isDeleted = false,
  });

  final int? id;
  final String nama;
  final String nim;
  final String? noHp;
  final String? jenisKelamin;
  final String status;
  final bool isDeleted;

  factory Anggota.fromMap(Map<String, Object?> map) {
    return Anggota(
      id: map['id'] as int?,
      nama: map['nama'] as String,
      nim: map['nim'] as String,
      noHp: map['no_hp'] as String?,
      jenisKelamin: map['jenis_kelamin'] as String?,
      status: map['status'] as String,
      isDeleted: (map['is_deleted'] as int? ?? 0) == 1,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'nama': nama,
    'nim': nim,
    'no_hp': noHp,
    'jenis_kelamin': jenisKelamin,
    'status': status,
    'is_deleted': isDeleted ? 1 : 0,
  };
}
