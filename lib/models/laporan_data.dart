import 'dashboard_data.dart';

class LaporanData {
  const LaporanData({
    required this.saldo,
    required this.totalPemasukan,
    required this.totalPengeluaran,
    required this.transaksi,
    required this.arusKasBulanan,
  });

  final int saldo;
  final int totalPemasukan;
  final int totalPengeluaran;
  final List<Map<String, Object?>> transaksi;
  final List<ArusKasBulanan> arusKasBulanan;
}
