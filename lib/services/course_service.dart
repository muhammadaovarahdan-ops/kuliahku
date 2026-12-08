import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import '../models/course_model.dart';

class CourseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _col {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return _db.collection('users').doc(uid).collection('courses');
  }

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

  Future<void> delete(String id) => _col.doc(id).delete();
}