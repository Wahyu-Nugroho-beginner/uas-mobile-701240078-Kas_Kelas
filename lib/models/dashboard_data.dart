class ArusKasBulanan {
  const ArusKasBulanan({
    required this.label,
    required this.pemasukan,
    required this.pengeluaran,
  });

  final String label;
  final int pemasukan;
  final int pengeluaran;
}

class DashboardData {
  const DashboardData({
    required this.saldoAwal,
    required this.totalPemasukan,
    required this.totalPengeluaran,
    required this.jumlahAnggota,
    required this.anggotaLunas,
    required this.anggotaBelumLunas,
    required this.transaksiTerbaru,
    required this.arusKasBulanan,
  });

  final int saldoAwal;
  final int totalPemasukan;
  final int totalPengeluaran;
  final int jumlahAnggota;
  final int anggotaLunas;
  final int anggotaBelumLunas;
  final List<Map<String, Object?>> transaksiTerbaru;
  final List<ArusKasBulanan> arusKasBulanan;

  int get saldo => saldoAwal + totalPemasukan - totalPengeluaran;
}
