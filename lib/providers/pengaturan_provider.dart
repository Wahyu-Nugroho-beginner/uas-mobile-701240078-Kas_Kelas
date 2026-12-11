import 'package:flutter/foundation.dart';

import '../models/pengaturan.dart';
import '../services/pengaturan_service.dart';

class PengaturanProvider extends ChangeNotifier {
  PengaturanProvider({PengaturanService? service})
    : _service = service ?? PengaturanService();

  final PengaturanService _service;

  Pengaturan? _pengaturan;
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;

  Pengaturan? get pengaturan => _pengaturan;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;

  Future<void> loadPengaturan() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _pengaturan = await _service.getPengaturan();
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> simpanPengaturan(Pengaturan pengaturan) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _service.simpanPengaturan(pengaturan);
      _pengaturan = await _service.getPengaturan();
    } catch (error) {
      _errorMessage = error.toString();
      rethrow;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }
}
