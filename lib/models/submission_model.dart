import 'package:cloud_firestore/cloud_firestore.dart';

class SubmissionModel {
  final String studentId;
  final String nama;
  final String teks;
  final String tautan;
  final List<String> foto; // base64
  final DateTime? waktu;
  final int? nilai;
  final String komentar;

  SubmissionModel({
    required this.studentId,
    required this.nama,
    this.teks = '',
    this.tautan = '',
    this.foto = const [],
    this.waktu,
    this.nilai,
    this.komentar = '',
  });

  bool get dinilai => nilai != null;

  factory SubmissionModel.fromMap(String studentId, Map<String, dynamic> map) {
    final w = map['waktu'];
    final n = map['nilai'];
    return SubmissionModel(
      studentId: studentId,
      nama: map['nama'] ?? '',
      teks: map['teks'] ?? '',
      tautan: map['tautan'] ?? '',
      foto: List<String>.from(map['foto'] ?? []),
      waktu: w is Timestamp ? w.toDate() : null,
      nilai: n is num ? n.toInt() : null,
      komentar: map['komentar'] ?? '',
    );
  }
}