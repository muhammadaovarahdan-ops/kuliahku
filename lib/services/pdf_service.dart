import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../utils/format_util.dart';

class RekapBaris {
  final String nama;
  final String status;
  final String waktu;
  final int? nilai;
  const RekapBaris({
    required this.nama,
    required this.status,
    required this.waktu,
    this.nilai,
  });
}

class PdfService {
  static Future<Uint8List> rekapNilai({
    required String kelas,
    required String mataKuliah,
    required String dosen,
    required String judulTugas,
    required DateTime deadline,
    required List<RekapBaris> baris,
  }) async {
    final doc = pw.Document();
    final now = DateTime.now();

    final terkumpul = baris.where((b) => b.status != 'Belum mengumpulkan').length;
    final bernilai = baris.where((b) => b.nilai != null).toList();
    final rata = bernilai.isEmpty
        ? '-'
        : (bernilai.fold<int>(0, (a, b) => a + b.nilai!) / bernilai.length)
            .toStringAsFixed(1);

    pw.Widget sel(String teks, {bool header = false}) {
      return pw.Padding(
        padding: const pw.EdgeInsets.all(5),
        child: pw.Text(
          teks,
          style: pw.TextStyle(
            fontSize: 9,
            fontWeight: header ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
      );
    }

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Text(
            'Rekap Pengumpulan dan Nilai',
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          pw.Text('Aplikasi KuliahKu', style: const pw.TextStyle(fontSize: 10)),
          pw.SizedBox(height: 12),
          pw.Text('Tugas: $judulTugas', style: const pw.TextStyle(fontSize: 11)),
          pw.Text('Kelas: $kelas ($mataKuliah)',
              style: const pw.TextStyle(fontSize: 11)),
          pw.Text('Dosen: $dosen', style: const pw.TextStyle(fontSize: 11)),
          pw.Text('Tenggat: ${formatTanggal(deadline)}, ${formatJam(deadline)}',
              style: const pw.TextStyle(fontSize: 11)),
          pw.Text('Dicetak: ${formatTanggal(now)}, ${formatJam(now)}',
              style: const pw.TextStyle(fontSize: 11)),
          pw.SizedBox(height: 12),
          pw.Text(
            'Mahasiswa: ${baris.length}   |   Mengumpulkan: $terkumpul   |   '
            'Belum: ${baris.length - terkumpul}   |   Rata-rata nilai: $rata',
            style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 12),
          if (baris.isEmpty)
            pw.Text('Belum ada mahasiswa di kelas ini.')
          else
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey600, width: 0.5),
              columnWidths: {
                0: const pw.FixedColumnWidth(24),
                1: const pw.FlexColumnWidth(3),
                2: const pw.FlexColumnWidth(2.2),
                3: const pw.FlexColumnWidth(3),
                4: const pw.FixedColumnWidth(40),
              },
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.indigo100),
                  children: [
                    sel('No', header: true),
                    sel('Nama', header: true),
                    sel('Status', header: true),
                    sel('Waktu', header: true),
                    sel('Nilai', header: true),
                  ],
                ),
                for (var i = 0; i < baris.length; i++)
                  pw.TableRow(
                    children: [
                      sel('${i + 1}'),
                      sel(baris[i].nama),
                      sel(baris[i].status),
                      sel(baris[i].waktu),
                      sel(baris[i].nilai?.toString() ?? '-'),
                    ],
                  ),
              ],
            ),
        ],
      ),
    );

    return doc.save();
  }
}