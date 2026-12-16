import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/assignment_model.dart';

class AssignmentService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _col(String classId) =>
      _db.collection('classes').doc(classId).collection('assignments');

  Stream<List<AssignmentModel>> stream(String classId) {
    return _col(classId).snapshots().map((snap) {
      final list = snap.docs
          .map((d) => AssignmentModel.fromMap(d.id, classId, d.data()))
          .toList();
      list.sort((a, b) => a.deadline.compareTo(b.deadline));
      return list;
    });
  }

  Future<void> add(String classId, AssignmentModel a) => _col(classId)
      .add({...a.toMap(), 'dibuat': FieldValue.serverTimestamp()});

  Future<void> update(String classId, AssignmentModel a) =>
      _col(classId).doc(a.id).update(a.toMap());

  Future<void> delete(String classId, String id) =>
      _col(classId).doc(id).delete();
}