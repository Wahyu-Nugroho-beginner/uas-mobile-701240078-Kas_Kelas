import 'package:flutter_test/flutter_test.dart';
import 'package:kas_kelas/models/anggota.dart';
import 'package:kas_kelas/models/dashboard_data.dart';
import 'package:kas_kelas/models/jenis_transaksi.dart';
import 'package:kas_kelas/models/transaksi.dart';

void main() {
  group('DashboardData', () {
    test('saldo dihitung dari saldo awal, pemasukan, dan pengeluaran', () {
      const dashboard = DashboardData(
        saldoAwal: 50000,
        totalPemasukan: 25000,
        totalPengeluaran: 12000,
        jumlahAnggota: 10,
        anggotaLunas: 3,
        anggotaBelumLunas: 2,
        transaksiTerbaru: [],
        arusKasBulanan: [],
      );

      expect(dashboard.saldo, 63000);
    });
  });

  group('Model serialization', () {
    test('Anggota dapat dikonversi ke map dan kembali', () {
      const anggota = Anggota(
        id: 7,
        nama: 'Budi Santoso',
        nim: '12345',
        noHp: '08123456789',
        jenisKelamin: 'Laki-laki',
      );

      final restored = Anggota.fromMap(anggota.toMap());

      expect(restored.id, anggota.id);
      expect(restored.nama, anggota.nama);
      expect(restored.nim, anggota.nim);
      expect(restored.noHp, anggota.noHp);
      expect(restored.jenisKelamin, anggota.jenisKelamin);
      expect(restored.isDeleted, isFalse);
    });

    test('Transaksi mempertahankan data saat round-trip map', () {
      final transaksi = Transaksi(
        id: 3,
        kategoriId: 2,
        jenis: JenisTransaksi.keluar,
        nominal: 15000,
        tanggal: DateTime(2026, 12, 11, 9, 30),
        keterangan: 'Perlengkapan kelas',
      );

      final restored = Transaksi.fromMap(transaksi.toMap());

      expect(restored.id, transaksi.id);
      expect(restored.kategoriId, transaksi.kategoriId);
      expect(restored.jenis, transaksi.jenis);
      expect(restored.nominal, transaksi.nominal);
      expect(restored.tanggal, transaksi.tanggal);
      expect(restored.keterangan, transaksi.keterangan);
    });
  });

  test('JenisTransaksi menolak nilai database yang tidak dikenal', () {
    expect(
      () => JenisTransaksi.fromDatabase('lainnya'),
      throwsA(isA<FormatException>()),
    );
  });
}
