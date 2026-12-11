import 'package:flutter/foundation.dart';

import '../services/pembayaran_service.dart';
import '../services/tagihan_service.dart';
import '../models/tagihan.dart';

class PembayaranProvider extends ChangeNotifier {
  PembayaranProvider({
    TagihanService? tagihanService,
    PembayaranService? pembayaranService,
  }) : _tagihanService = tagihanService ?? TagihanService(),
       _pembayaranService = pembayaranService ?? PembayaranService();

  final TagihanService _tagihanService;
  final PembayaranService _pembayaranService;

  List<Map<String, Object?>> _tagihan = [];
  List<Map<String, Object?>> _anggotaTagihan = [];
  List<Map<String, Object?>> _riwayatPembayaran = [];

  bool _isLoading = false;
  bool _isSaving = false;
  bool _isLoadingDetail = false;
  String? _errorMessage;

  List<Map<String, Object?>> get tagihan => List.unmodifiable(_tagihan);
  List<Map<String, Object?>> get anggotaTagihan =>
      List.unmodifiable(_anggotaTagihan);
  List<Map<String, Object?>> get riwayatPembayaran =>
      List.unmodifiable(_riwayatPembayaran);

  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get isLoadingDetail => _isLoadingDetail;
  bool get isEmpty => !_isLoading && _tagihan.isEmpty;
  String? get errorMessage => _errorMessage;

  Future<void> loadTagihan({bool termasukDiarsipkan = false}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tagihan = await _tagihanService.getTagihan(
        termasukDiarsipkan: termasukDiarsipkan,
      );
    } catch (error) {
      _errorMessage = error.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadAnggotaTagihan(int tagihanId) async {
    _isLoadingDetail = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _anggotaTagihan = await _tagihanService.getAnggotaTagihan(tagihanId);
      _riwayatPembayaran = [];
    } catch (error) {
      _errorMessage = error.toString();
      rethrow;
    } finally {
      _isLoadingDetail = false;
      notifyListeners();
    }
  }

  Future<void> loadRiwayatPembayaran(int tagihanAnggotaId) async {
    _errorMessage = null;
    notifyListeners();

    try {
      _riwayatPembayaran = await _pembayaranService.getRiwayatPembayaran(
        tagihanAnggotaId,
      );
    } catch (error) {
      _errorMessage = error.toString();
      notifyListeners();
      rethrow;
    }

    notifyListeners();
  }

  Future<int> tambahTagihan({
    required String nama,
    required int nominalDefault,
    required DateTime tanggalDibuat,
    DateTime? batasPembayaran,
    String? keterangan,
    required List<int> anggotaIds,
    Map<int, int>? nominalPerAnggota,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final id = await _tagihanService.tambahTagihan(
        Tagihan(
          nama: nama,
          nominalDefault: nominalDefault,
          tanggalDibuat: tanggalDibuat,
          batasPembayaran: batasPembayaran,
          keterangan: keterangan,
        ),
        anggotaIds: anggotaIds,
        nominalPerAnggota: nominalPerAnggota,
      );

      _tagihan = await _tagihanService.getTagihan();
      return id;
    } catch (error) {
      _errorMessage = error.toString();
      rethrow;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> catatPembayaran({
    required int tagihanAnggotaId,
    required int nominal,
    DateTime? tanggal,
    String? keterangan,
    required int tagihanId,
  }) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _pembayaranService.catatPembayaran(
        tagihanAnggotaId: tagihanAnggotaId,
        nominal: nominal,
        tanggal: tanggal,
        keterangan: keterangan,
      );

      _tagihan = await _tagihanService.getTagihan();
      _anggotaTagihan = await _tagihanService.getAnggotaTagihan(tagihanId);
    } catch (error) {
      _errorMessage = error.toString();
      rethrow;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<void> arsipkanTagihan(int tagihanId) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _tagihanService.arsipkanTagihan(tagihanId);
      _tagihan = await _tagihanService.getTagihan();
    } catch (error) {
      _errorMessage = error.toString();
      rethrow;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
