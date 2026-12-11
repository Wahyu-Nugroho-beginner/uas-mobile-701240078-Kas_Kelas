import 'dart:io';

import 'package:excel/excel.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/laporan_data.dart';

class ExportLaporanService {
  final NumberFormat _rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  final DateFormat _tanggal = DateFormat('dd/MM/yyyy');

  Future<void> bagikanPdf(
    LaporanData laporan, {
    DateTime? dari,
    DateTime? sampai,
  }) async {
    final document = pw.Document();

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        build: (context) => [
          pw.Text(
            'Laporan Keuangan KasKelas',
            style: pw.TextStyle(
              fontSize: 20,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text(_periode(dari, sampai)),
          pw.SizedBox(height: 16),
          pw.Text('Saldo saat ini: ${_rupiah.format(laporan.saldo)}'),
          pw.Text(
            'Total pemasukan: ${_rupiah.format(laporan.totalPemasukan)}',
          ),
          pw.Text(
            'Total pengeluaran: ${_rupiah.format(laporan.totalPengeluaran)}',
          ),
          pw.SizedBox(height: 16),
          _tabelTransaksi(laporan),
        ],
      ),
    );

    final bytes = await document.save();
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'laporan_kaskelas_${_fileDate(DateTime.now())}.pdf',
    );
  }

  Future<String> simpanExcel(
    LaporanData laporan, {
    DateTime? dari,
    DateTime? sampai,
  }) async {
    final workbook = Excel.createExcel();
    final sheet = workbook['Laporan'];

    sheet.appendRow([TextCellValue('Laporan Keuangan KasKelas')]);
    sheet.appendRow([TextCellValue(_periode(dari, sampai))]);
    sheet.appendRow([TextCellValue('Saldo saat ini'), IntCellValue(laporan.saldo)]);
    sheet.appendRow([
      TextCellValue('Total pemasukan'),
      IntCellValue(laporan.totalPemasukan),
    ]);
    sheet.appendRow([
      TextCellValue('Total pengeluaran'),
      IntCellValue(laporan.totalPengeluaran),
    ]);
    sheet.appendRow([]);

    sheet.appendRow([
      TextCellValue('Tanggal'),
      TextCellValue('Jenis'),
      TextCellValue('Kategori'),
      TextCellValue('Keterangan'),
      TextCellValue('Nominal (Rp)'),
    ]);

    for (final transaksi in laporan.transaksi) {
      final tanggal = DateTime.tryParse(
        transaksi['tanggal'] as String? ?? '',
      );
      final nominal = (transaksi['nominal'] as num?)?.toInt() ?? 0;

      sheet.appendRow([
        TextCellValue(tanggal == null ? '-' : _tanggal.format(tanggal)),
        TextCellValue(transaksi['jenis'] as String? ?? '-'),
        TextCellValue(transaksi['kategori_nama'] as String? ?? '-'),
        TextCellValue(transaksi['keterangan'] as String? ?? ''),
        IntCellValue(nominal),
      ]);
    }

    final bytes = workbook.encode();
    if (bytes == null) {
      throw StateError('Gagal membuat berkas Excel laporan.');
    }

    final directory = await getApplicationDocumentsDirectory();
    final file = File(
      '${directory.path}${Platform.pathSeparator}'
      'laporan_kaskelas_${_fileDate(DateTime.now())}.xlsx',
    );

    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  pw.Widget _tabelTransaksi(LaporanData laporan) {
    final rows = <pw.TableRow>[
      pw.TableRow(
        decoration: const pw.BoxDecoration(color: PdfColors.grey300),
        children: [
          _cell('Tanggal', bold: true),
          _cell('Jenis', bold: true),
          _cell('Kategori', bold: true),
          _cell('Keterangan', bold: true),
          _cell('Nominal', bold: true),
        ],
      ),
      ...laporan.transaksi.map((transaksi) {
        final tanggal = DateTime.tryParse(
          transaksi['tanggal'] as String? ?? '',
        );
        final nominal = (transaksi['nominal'] as num?)?.toInt() ?? 0;

        return pw.TableRow(
          children: [
            _cell(tanggal == null ? '-' : _tanggal.format(tanggal)),
            _cell(transaksi['jenis'] as String? ?? '-'),
            _cell(transaksi['kategori_nama'] as String? ?? '-'),
            _cell(transaksi['keterangan'] as String? ?? '-'),
            _cell(_rupiah.format(nominal)),
          ],
        );
      }),
    ];

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey500, width: 0.5),
      columnWidths: const {
        0: pw.FlexColumnWidth(1.2),
        1: pw.FlexColumnWidth(0.8),
        2: pw.FlexColumnWidth(1.5),
        3: pw.FlexColumnWidth(2),
        4: pw.FlexColumnWidth(1.3),
      },
      children: rows,
    );
  }

  pw.Widget _cell(String text, {bool bold = false}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(6),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: 9,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
      ),
    );
  }

  String _periode(DateTime? dari, DateTime? sampai) {
    if (dari == null && sampai == null) return 'Semua periode';
    if (dari != null && sampai != null) {
      return 'Periode ${_tanggal.format(dari)} - ${_tanggal.format(sampai)}';
    }
    if (dari != null) return 'Mulai ${_tanggal.format(dari)}';
    return 'Sampai ${_tanggal.format(sampai!)}';
  }

  String _fileDate(DateTime date) {
    final year = date.year.toString();
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year$month$day';
  }
}