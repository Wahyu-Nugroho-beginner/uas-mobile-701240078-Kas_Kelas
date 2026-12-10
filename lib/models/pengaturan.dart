class Pengaturan {
  const Pengaturan({
    this.id = 1,
    this.namaBendahara,
    this.namaKelas,
    this.namaSekolah,
    this.tahunAjaran,
    this.saldoAwal = 0,
  });

  final int id;
  final String? namaBendahara;
  final String? namaKelas;
  final String? namaSekolah;
  final String? tahunAjaran;
  final int saldoAwal;

  factory Pengaturan.fromMap(Map<String, Object?> map) {
    return Pengaturan(
      id: map['id'] as int,
      namaBendahara: map['nama_bendahara'] as String?,
      namaKelas: map['nama_kelas'] as String?,
      namaSekolah: map['nama_sekolah'] as String?,
      tahunAjaran: map['tahun_ajaran'] as String?,
      saldoAwal: map['saldo_awal'] as int,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'nama_bendahara': namaBendahara,
    'nama_kelas': namaKelas,
    'nama_sekolah': namaSekolah,
    'tahun_ajaran': tahunAjaran,
    'saldo_awal': saldoAwal,
  };
}
