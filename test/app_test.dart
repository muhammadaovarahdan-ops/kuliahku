import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuliahku/models/course_model.dart';
import 'package:kuliahku/models/schedule_model.dart';
import 'package:kuliahku/models/task_model.dart';
import 'package:kuliahku/utils/format_util.dart';

void main() {
  group('format_util', () {
    test('formatJam menambah nol di depan', () {
      expect(formatJam(DateTime(2026, 12, 10, 8, 5)), '08:05');
    });

    test('formatTanggal memakai nama hari dan bulan Indonesia', () {
      expect(formatTanggal(DateTime(2026, 12, 10)), 'Kamis, 10 Des 2026');
    });

    test('sisaWaktu menandai tenggat yang sudah lewat', () {
      final lalu = DateTime.now().subtract(const Duration(hours: 1));
      expect(sisaWaktu(lalu), 'Lewat deadline');
    });

    test('sisaWaktu menghitung hari', () {
      final depan = DateTime.now().add(const Duration(days: 3, hours: 1));
      expect(sisaWaktu(depan), '3 hari lagi');
    });
  });

  group('CourseModel', () {
    test('toMap lalu fromMap menghasilkan data yang sama', () {
      final c = CourseModel(
        kode: 'SI1234',
        nama: 'Pemrograman Mobile',
        dosen: 'Ahmad Nasuha',
        sks: 4,
      );
      final hasil = CourseModel.fromMap('abc', c.toMap());
      expect(hasil.id, 'abc');
      expect(hasil.kode, 'SI1234');
      expect(hasil.nama, 'Pemrograman Mobile');
      expect(hasil.dosen, 'Ahmad Nasuha');
      expect(hasil.sks, 4);
    });
  });

  group('ScheduleModel', () {
    test('fromMap memakai nilai bawaan bila data kosong', () {
      final s = ScheduleModel.fromMap('x', {});
      expect(s.hari, 'Senin');
      expect(s.jamMulai, '00:00');
      expect(s.ruang, '');
    });
  });

  group('TaskModel', () {
    test('toMap lalu fromMap menjaga tenggat dan status', () {
      final deadline = DateTime(2026, 12, 18, 23, 59);
      final t = TaskModel(
        judul: 'Laporan UAS',
        courseId: 'c1',
        deadline: deadline,
        prioritas: 'Tinggi',
      );
      final map = t.toMap();
      expect(map['deadline'], isA<Timestamp>());
      expect(map['selesai'], false);

      final hasil = TaskModel.fromMap('t1', map);
      expect(hasil.judul, 'Laporan UAS');
      expect(hasil.deadline, deadline);
      expect(hasil.prioritas, 'Tinggi');
      expect(hasil.selesai, false);
    });
  });
}