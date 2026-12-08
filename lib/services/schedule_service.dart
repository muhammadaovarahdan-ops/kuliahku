import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import '../models/schedule_model.dart';

class ScheduleService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _col {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return _db.collection('users').doc(uid).collection('schedules');
  }

  Stream<List<ScheduleModel>> streamSchedules() {
    return _col.snapshots().map((snap) =>
        snap.docs.map((d) => ScheduleModel.fromMap(d.id, d.data())).toList());
  }

  Future<void> add(ScheduleModel s) => _col.add(s.toMap());

  Future<void> update(ScheduleModel s) => _col.doc(s.id).update(s.toMap());

  Future<void> delete(String id) => _col.doc(id).delete();
}