import 'package:flutter/foundation.dart';

import '../models/jenis_transaksi.dart';
import '../models/laporan_data.dart';
import '../services/laporan_service.dart';

class LaporanProvider extends ChangeNotifier {
  LaporanProvider({LaporanService? service})
    : _service = service ?? LaporanService();

  final LaporanService _service;

  LaporanData? _data;
  DateTime? _dari;
  DateTime? _sampai;
  JenisTransaksi? _jenis;
  bool _isLoading = false;
  String? _errorMessage;

  LaporanData? get data => _data;
  DateTime? get dari => _dari;
  DateTime? get sampai => _sampai;
  JenisTransaksi? get jenis => _jenis;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadLaporan() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _data = await _service.getLaporan(
        dari: _dari,
        sampai: _sampai,
        jenis: _jenis,
      );
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> terapkanFilter({
    required DateTime? dari,
    required DateTime? sampai,
    required JenisTransaksi? jenis,
  }) async {
    _dari = dari;
    _sampai = sampai;
    _jenis = jenis;
    await loadLaporan();
  }

  Future<void> resetFilter() async {
    _dari = null;
    _sampai = null;
    _jenis = null;
    await loadLaporan();
  }
}
