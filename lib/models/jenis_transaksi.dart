enum JenisTransaksi {
  masuk,
  keluar;

  static JenisTransaksi fromDatabase(Object? value) {
    return switch (value) {
      'masuk' => JenisTransaksi.masuk,
      'keluar' => JenisTransaksi.keluar,
      _ => throw FormatException('Jenis transaksi tidak valid: $value'),
    };
  }
}
