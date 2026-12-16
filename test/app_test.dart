import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuliahku/models/assignment_model.dart';
import 'package:kuliahku/models/course_model.dart';
import 'package:kuliahku/models/schedule_model.dart';
import 'package:kuliahku/models/submission_model.dart';
import 'package:kuliahku/models/user_model.dart';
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

  group('UserModel', () {
    test('peran dosen dikenali', () {
      final u = UserModel.fromMap(
          'u1', {'nama': 'Dosen', 'email': 'd@x.id', 'role': 'dosen'});
      expect(u.isDosen, true);
    });

    test('peran bawaan adalah mahasiswa', () {
      final u = UserModel.fromMap('u2', {'nama': 'Mhs', 'email': 'm@x.id'});
      expect(u.isDosen, false);
      expect(u.role, 'mahasiswa');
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
      expect(hasil.sks, 4);
    });
  });

  group('ScheduleModel', () {
    test('fromMap memakai nilai bawaan bila data kosong', () {
      final s = ScheduleModel.fromMap('x', {});
      expect(s.hari, 'Senin');
      expect(s.jamMulai, '00:00');
    });
  });

  group('AssignmentModel', () {
    test('toMap menyimpan tenggat sebagai Timestamp', () {
      final a = AssignmentModel(
        classId: 'c1',
        judul: 'Quiz 1',
        deadline: DateTime(2026, 12, 20, 23, 59),
      );
      expect(a.toMap()['deadline'], isA<Timestamp>());
    });

    test('tugas lewat tenggat ditandai lewat', () {
      final a = AssignmentModel(
        classId: 'c1',
        judul: 'Lama',
        deadline: DateTime.now().subtract(const Duration(days: 1)),
      );
      expect(a.lewat, true);
    });
  });

  group('SubmissionModel', () {
    test('fromMap membaca nilai dan foto', () {
      final s = SubmissionModel.fromMap('s1', {
        'nama': 'Aovar',
        'teks': 'Jawaban',
        'foto': ['abc', 'def'],
        'nilai': 90,
        'komentar': 'Bagus',
      });
      expect(s.nama, 'Aovar');
      expect(s.foto.length, 2);
      expect(s.dinilai, true);
      expect(s.nilai, 90);
    });

    test('pengumpulan tanpa nilai belum dinilai', () {
      final s = SubmissionModel.fromMap('s2', {'nama': 'Budi'});
      expect(s.dinilai, false);
    });
  });
}