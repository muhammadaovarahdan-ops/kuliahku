import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/course_model.dart';
import '../models/task_model.dart';
import '../utils/format_util.dart';

class PdfService {
  static Future<Uint8List> rekapTugas({
    required String nama,
    required String filter,
    required List<TaskModel> tugas,
    required Map<String, CourseModel> courseMap,
  }) async {
    final doc = pw.Document();
    final now = DateTime.now();

    final selesai = tugas.where((t) => t.selesai).length;
    final belum = tugas.length - selesai;
    final terlambat =
        tugas.where((t) => !t.selesai && t.deadline.isBefore(now)).length;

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

    String status(TaskModel t) {
      if (t.selesai) return 'Selesai';
      if (t.deadline.isBefore(now)) return 'Terlambat';
      return 'Belum selesai';
    }

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Text(
            'Rekap Tugas Kuliah',
            style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          pw.Text('Aplikasi KuliahKu', style: const pw.TextStyle(fontSize: 10)),
          pw.SizedBox(height: 12),
          pw.Text('Nama: $nama', style: const pw.TextStyle(fontSize: 11)),
          pw.Text('Filter: $filter', style: const pw.TextStyle(fontSize: 11)),
          pw.Text('Dicetak: ${formatTanggal(now)}, ${formatJam(now)}',
              style: const pw.TextStyle(fontSize: 11)),
          pw.SizedBox(height: 12),
          pw.Text(
            'Total: ${tugas.length}   |   Belum selesai: $belum   |   '
            'Selesai: $selesai   |   Terlambat: $terlambat',
            style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 12),
          if (tugas.isEmpty)
            pw.Text('Tidak ada tugas.')
          else
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey600, width: 0.5),
              columnWidths: {
                0: const pw.FixedColumnWidth(24),
                1: const pw.FlexColumnWidth(3),
                2: const pw.FlexColumnWidth(2.5),
                3: const pw.FlexColumnWidth(2.8),
                4: const pw.FixedColumnWidth(48),
                5: const pw.FixedColumnWidth(58),
              },
              children: [
                pw.TableRow(
                  decoration: const pw.BoxDecoration(color: PdfColors.indigo100),
                  children: [
                    sel('No', header: true),
                    sel('Judul', header: true),
                    sel('Mata kuliah', header: true),
                    sel('Tenggat', header: true),
                    sel('Prioritas', header: true),
                    sel('Status', header: true),
                  ],
                ),
                for (var i = 0; i < tugas.length; i++)
                  pw.TableRow(
                    children: [
                      sel('${i + 1}'),
                      sel(tugas[i].judul),
                      sel(courseMap[tugas[i].courseId]?.nama ?? '-'),
                      sel('${formatTanggal(tugas[i].deadline)}, '
                          '${formatJam(tugas[i].deadline)}'),
                      sel(tugas[i].prioritas),
                      sel(status(tugas[i])),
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