import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import '../models/course_model.dart';

class CourseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> get _userDoc {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return _db.collection('users').doc(uid);
  }

  CollectionReference<Map<String, dynamic>> get _col =>
      _userDoc.collection('courses');

  Stream<List<CourseModel>> streamCourses() {
    return _col.snapshots().map((snap) {
      final list =
          snap.docs.map((d) => CourseModel.fromMap(d.id, d.data())).toList();
      list.sort(
          (a, b) => a.nama.toLowerCase().compareTo(b.nama.toLowerCase()));
      return list;
    });
  }

  Future<void> add(CourseModel c) => _col.add(c.toMap());

  Future<void> update(CourseModel c) => _col.doc(c.id).update(c.toMap());

  /// Hapus mata kuliah beserta jadwal dan tugas terkait.
  Future<void> delete(String id) async {
    final batch = _db.batch();

    final jadwal = await _userDoc
        .collection('schedules')
        .where('courseId', isEqualTo: id)
        .get();
    for (final d in jadwal.docs) {
      batch.delete(d.reference);
    }

    final tugas = await _userDoc
        .collection('tasks')
        .where('courseId', isEqualTo: id)
        .get();
    for (final d in tugas.docs) {
      batch.delete(d.reference);
    }

    batch.delete(_col.doc(id));
    await batch.commit();
  }
}