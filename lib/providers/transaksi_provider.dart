import 'package:flutter/foundation.dart';

import '../models/jenis_transaksi.dart';
import '../models/kategori.dart';
import '../models/transaksi.dart';
import '../services/transaksi_service.dart';

class TransaksiProvider extends ChangeNotifier {
  TransaksiProvider({TransaksiService? service})
    : _service = service ?? TransaksiService();

  final TransaksiService _service;

  List<Map<String, Object?>> _transaksi = [];
  List<Kategori> _kategori = [];

  JenisTransaksi? _filterJenis;
  bool _isLoading = false;
  bool _isLoadingKategori = false;
  bool _isSaving = false;
  String? _errorMessage;

  List<Map<String, Object?>> get transaksi => List.unmodifiable(_transaksi);
  List<Kategori> get kategori => List.unmodifiable(_kategori);

  JenisTransaksi? get filterJenis => _filterJenis;
  bool get isLoading => _isLoading;
  bool get isLoadingKategori => _isLoadingKategori;
  bool get isSaving => _isSaving;
  bool get isEmpty => !_isLoading && _transaksi.isEmpty;
  String? get errorMessage => _errorMessage;

  Future<void> loadTransaksi({JenisTransaksi? jenis}) async {
    _filterJenis = jenis;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _transaksi = await _service.getTransaksi(jenis: jenis);
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadKategori(JenisTransaksi jenis) async {
    _isLoadingKategori = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _kategori = await _service.getKategori(jenis);
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoadingKategori = false;
      notifyListeners();
    }
  }

  Future<int> tambahTransaksi(Transaksi item) {
    return _runMutation(() => _service.tambahTransaksi(item));
  }

  Future<void> ubahTransaksi(Transaksi item) {
    return _runMutation(() => _service.ubahTransaksi(item));
  }

  Future<void> hapusTransaksi(int id) {
    return _runMutation(() => _service.hapusTransaksi(id));
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<T> _runMutation<T>(Future<T> Function() operation) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await operation();
      _transaksi = await _service.getTransaksi(jenis: _filterJenis);
      return result;
    } catch (error) {
      _errorMessage = error.toString();
      rethrow;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
