import 'package:flutter/foundation.dart';

import '../models/anggota.dart';
import '../services/anggota_service.dart';

class AnggotaProvider extends ChangeNotifier {
  final AnggotaService _service = AnggotaService();

  List<Anggota> _anggota = [];
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  String? _query;

  List<Anggota> get anggota => List.unmodifiable(_anggota);
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  bool get isEmpty => !_isLoading && _anggota.isEmpty;

  Future<void> loadAnggota({String? query}) async {
    _query = query?.trim();
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _anggota = await _service.getAnggota(pencarian: _query);
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<int> tambahAnggota(Anggota anggota) {
    return _runMutation(() => _service.tambahAnggota(anggota));
  }

  Future<void> ubahAnggota(Anggota anggota) {
    return _runMutation(() => _service.ubahAnggota(anggota));
  }

  Future<void> hapusAnggota(int id) {
    return _runMutation(() => _service.hapusAnggota(id));
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> refreshAnggota() => loadAnggota(query: _query);

  Future<T> _runMutation<T>(Future<T> Function() operation) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await operation();
      _anggota = await _service.getAnggota(pencarian: _query);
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
