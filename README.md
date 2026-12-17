# KasKelas

Aplikasi manajemen kas kelas berbasis Flutter untuk mencatat anggota, tagihan,
pembayaran, transaksi pemasukan dan pengeluaran, serta laporan keuangan kelas.

## Masalah yang Diselesaikan

Pencatatan kas kelas sering dilakukan secara manual sehingga sulit memantau
saldo, status pembayaran anggota, dan riwayat transaksi. KasKelas menyediakan
pencatatan terstruktur, dashboard ringkas, status tagihan, serta ekspor laporan
dalam format PDF dan Excel.

## Identitas Pengembang

| Nama | NIM | Kelas |
|---|---|---|
| Tri Wahyu Nugroho | 701240078 | 5C Sistem Informasi |

## Fitur

- Dashboard saldo, pemasukan, pengeluaran, dan status pembayaran
- Grafik pemasukan dan pengeluaran
- Manajemen data anggota
- Pembuatan dan pengelolaan tagihan
- Pencatatan pembayaran anggota
- Pencatatan transaksi pemasukan dan pengeluaran
- Pengelompokan transaksi berdasarkan kategori
- Filter laporan berdasarkan tanggal dan jenis transaksi
- Ekspor laporan ke PDF dan Excel
- Pengaturan profil bendahara, nama kelas, sekolah, dan tahun ajaran
- Penyimpanan data lokal menggunakan SQLite
- Dukungan Android dan Web

## Screenshot

### Dashboard

![Dashboard](screenshots/Dashboard.jpg)

### Anggota

![Anggota](screenshots/Anggota.jpg)

### Tambah Anggota

![Tambah Anggota](screenshots/TambahAnggota.jpg)

### Tagihan

![Tagihan](screenshots/Tagihan.jpg)

### Buat Tagihan

![Buat Tagihan](screenshots/BuatTagihan.jpg)

### Transaksi

![Transaksi](screenshots/Transaksi.jpg)

### Tambah Transaksi

![Tambah Transaksi](screenshots/TambahTransaksi.jpg)

### Laporan

![Laporan](screenshots/Laporan.jpg)

### Pengaturan

![Pengaturan](screenshots/Pengaturan.jpg)

## Teknologi

- Flutter SDK minimum 3.47.0
- Dart SDK minimum 3.13.3
- Material 3
- SQLite untuk penyimpanan data lokal
- Provider untuk state management
- Android Gradle Plugin 9.1.0
- Kotlin 2.4.0
- Gradle 9.3.1
- Java 17

Tidak digunakan Firebase atau API eksternal. Seluruh data disimpan secara lokal
di perangkat.

## Paket Pub.dev

| Paket | Versi |
|---|---|
| cupertino_icons | 1.0.9 |
| excel | 4.0.6 |
| file_saver | 0.7.0 |
| fl_chart | 1.3.2 |
| flutter_launcher_icons | 0.14.4 |
| image_picker | 1.2.4 |
| intl | 0.20.3 |
| path | 1.9.1 |
| path_provider | 2.1.6 |
| pdf | 3.12.0 |
| printing | 5.14.3 |
| provider | 6.1.5+1 |
| shared_preferences | 2.5.6 |
| sqflite | 2.4.6 |
| sqflite_common_ffi_web | 1.3.2 |
| flutter_lints | 6.0.0 |

## Menjalankan Proyek

### Persyaratan

- Flutter SDK terpasang
- Android Studio atau VS Code
- Android SDK
- Java 17
- Perangkat Android atau emulator

### Langkah

1. Clone repository:

```powershell
git clone https://github.com/Wahyu-Nugroho-beginner/uas-mobile-701240078-Kas_Kelas.git
cd uas-mobile-701240078-Kas_Kelas
```

2. Periksa environment:

```powershell
flutter doctor
```

3. Unduh Paket:

```powershell
flutter pub get
```

4. Jalankan Aplikasi:

```powershell
flutter run
```

### Jalankan di Android

```powershell
flutter run -d <devive-id>
```
### Jalankan di Web

```powershell
flutter run -d chrome
```

### Build APK

```powershell
flutter clean
flutter pub get
flutter build apk --release
```

### Hasil APK
build/app/outputs/flutter-apk/app-release.apk

## Unduh APK

[Unduh APK KasKelas v1.0.0](https://github.com/Wahyu-Nugroho-beginner/uas-mobile-701240078-Kas_Kelas/releases/tag/v1.0.0)

## Video Demonstrasi

[Lihat Video](https://youtu.be/9R4hXa-to58)