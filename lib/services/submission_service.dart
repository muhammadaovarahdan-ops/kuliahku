import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import '../models/submission_model.dart';

class SubmissionService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> _col(
          String classId, String assignmentId) =>
      _db
          .collection('classes')
          .doc(classId)
          .collection('assignments')
          .doc(assignmentId)
          .collection('submissions');

  /// Untuk dosen: semua pengumpulan pada satu tugas.
  Stream<List<SubmissionModel>> streamSemua(
      String classId, String assignmentId) {
    return _col(classId, assignmentId).snapshots().map((snap) => snap.docs
        .map((d) => SubmissionModel.fromMap(d.id, d.data()))
        .toList());
  }

  /// Untuk mahasiswa: pengumpulan milik sendiri (null bila belum ada).
  Stream<SubmissionModel?> streamSaya(String classId, String assignmentId) {
    return _col(classId, assignmentId).doc(_uid).snapshots().map((d) =>
        d.exists ? SubmissionModel.fromMap(d.id, d.data()!) : null);
  }

  Future<void> kumpulkan({
    required String classId,
    required String assignmentId,
    required String nama,
    required String teks,
    required String tautan,
    required List<String> foto,
  }) {
    return _col(classId, assignmentId).doc(_uid).set({
      'nama': nama,
      'teks': teks,
      'tautan': tautan,
      'foto': foto,
      'waktu': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> beriNilai({
    required String classId,
    required String assignmentId,
    required String studentId,
    required int nilai,
    required String komentar,
  }) {
    return _col(classId, assignmentId)
        .doc(studentId)
        .update({'nilai': nilai, 'komentar': komentar});
  }
}