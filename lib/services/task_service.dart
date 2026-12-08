import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import '../models/task_model.dart';

class TaskService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _col {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return _db.collection('users').doc(uid).collection('tasks');
  }

  Stream<List<TaskModel>> streamTasks() {
    return _col.snapshots().map((snap) =>
        snap.docs.map((d) => TaskModel.fromMap(d.id, d.data())).toList());
  }

  Future<String> add(TaskModel t) async {
    final ref = await _col.add(t.toMap());
    return ref.id;
  }

  Future<void> update(TaskModel t) => _col.doc(t.id).update(t.toMap());

  Future<void> setSelesai(String id, bool selesai) =>
      _col.doc(id).update({'selesai': selesai});

  Future<void> delete(String id) => _col.doc(id).delete();
}