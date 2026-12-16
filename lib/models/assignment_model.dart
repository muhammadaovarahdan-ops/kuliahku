import 'package:cloud_firestore/cloud_firestore.dart';

class AssignmentModel {
  final String id;
  final String classId;
  final String judul;
  final String deskripsi;
  final DateTime deadline;
  final DateTime dibuat;

  AssignmentModel({
    this.id = '',
    required this.classId,
    required this.judul,
    this.deskripsi = '',
    required this.deadline,
    DateTime? dibuat,
  }) : dibuat = dibuat ?? DateTime.now();

  bool get baru => DateTime.now().difference(dibuat).inDays < 3;
  bool get lewat => deadline.isBefore(DateTime.now());

  Map<String, dynamic> toMap() => {
        'judul': judul,
        'deskripsi': deskripsi,
        'deadline': Timestamp.fromDate(deadline),
      };

  factory AssignmentModel.fromMap(
      String id, String classId, Map<String, dynamic> map) {
    final d = map['deadline'];
    final c = map['dibuat'];
    return AssignmentModel(
      id: id,
      classId: classId,
      judul: map['judul'] ?? '',
      deskripsi: map['deskripsi'] ?? '',
      deadline: d is Timestamp ? d.toDate() : DateTime.now(),
      dibuat: c is Timestamp ? c.toDate() : DateTime.now(),
    );
  }
}