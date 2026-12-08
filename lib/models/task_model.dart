import 'package:cloud_firestore/cloud_firestore.dart';

const daftarPrioritas = ['Rendah', 'Sedang', 'Tinggi'];

class TaskModel {
  final String id;
  final String judul;
  final String courseId;
  final DateTime deadline;
  final String prioritas;
  final bool selesai;
  final String catatan;
  final String fotoPath; // dipakai nanti untuk lampiran foto

  TaskModel({
    this.id = '',
    required this.judul,
    required this.courseId,
    required this.deadline,
    required this.prioritas,
    this.selesai = false,
    this.catatan = '',
    this.fotoPath = '',
  });

  Map<String, dynamic> toMap() => {
        'judul': judul,
        'courseId': courseId,
        'deadline': Timestamp.fromDate(deadline),
        'prioritas': prioritas,
        'selesai': selesai,
        'catatan': catatan,
        'fotoPath': fotoPath,
      };

  factory TaskModel.fromMap(String id, Map<String, dynamic> map) {
    final ts = map['deadline'];
    return TaskModel(
      id: id,
      judul: map['judul'] ?? '',
      courseId: map['courseId'] ?? '',
      deadline: ts is Timestamp ? ts.toDate() : DateTime.now(),
      prioritas: map['prioritas'] ?? 'Sedang',
      selesai: map['selesai'] ?? false,
      catatan: map['catatan'] ?? '',
      fotoPath: map['fotoPath'] ?? '',
    );
  }
}