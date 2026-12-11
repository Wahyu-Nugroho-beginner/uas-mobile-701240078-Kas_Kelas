import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:kas_kelas/main.dart';
import 'package:kas_kelas/providers/anggota_provider.dart';
import 'package:kas_kelas/providers/pembayaran_provider.dart';
import 'package:kas_kelas/providers/transaksi_provider.dart';
import 'package:kas_kelas/models/jenis_transaksi.dart';
import 'package:kas_kelas/models/dashboard_data.dart';
import 'package:kas_kelas/providers/dashboard_provider.dart';
import 'package:kas_kelas/services/dashboard_service.dart';
import 'package:kas_kelas/providers/laporan_provider.dart';

class _FakeAnggotaProvider extends AnggotaProvider {
  @override
  Future<void> loadAnggota({String? query}) async {}
}

class _FakePembayaranProvider extends PembayaranProvider {
  @override
  Future<void> loadTagihan({bool termasukDiarsipkan = false}) async {}
}

class _FakeTransaksiProvider extends TransaksiProvider {
  @override
  Future<void> loadTransaksi({JenisTransaksi? jenis}) async {}

  @override
  Future<void> loadKategori(JenisTransaksi jenis) async {}
}

class _FakeDashboardService extends DashboardService {
  @override
  Future<DashboardData> getDashboardData() async {
    return const DashboardData(
      saldoAwal: 0,
      totalPemasukan: 0,
      totalPengeluaran: 0,
      jumlahAnggota: 0,
      anggotaLunas: 0,
      anggotaBelumLunas: 0,
      transaksiTerbaru: [],
      arusKasBulanan: [],
    );
  }
}

class _FakeDashboardProvider extends DashboardProvider {
  _FakeDashboardProvider() : super(service: _FakeDashboardService());
}

class _FakeLaporanProvider extends LaporanProvider {
  @override
  Future<void> loadLaporan() async {}
}

void main() {
  testWidgets('KasKelas menampilkan dashboard', (tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AnggotaProvider>(
            create: (_) => _FakeAnggotaProvider(),
          ),
          ChangeNotifierProvider<PembayaranProvider>(
            create: (_) => _FakePembayaranProvider(),
          ),
          ChangeNotifierProvider<TransaksiProvider>(
            create: (_) => _FakeTransaksiProvider(),
          ),
          ChangeNotifierProvider<DashboardProvider>(
            create: (_) => _FakeDashboardProvider(),
          ),
          ChangeNotifierProvider<LaporanProvider>(
            create: (_) => _FakeLaporanProvider(),
          ),
        ],
        child: const KasKelasApp(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Total Saldo'), findsOneWidget);
  });
}
