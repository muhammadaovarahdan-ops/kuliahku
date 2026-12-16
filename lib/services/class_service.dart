import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth;
import '../models/class_model.dart';

class ClassService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _col =>
      _db.collection('classes');

  String get _uid => FirebaseAuth.instance.currentUser!.uid;

  Stream<List<ClassModel>> streamKelasDosen() =>
      _col.where('dosenUid', isEqualTo: _uid).snapshots().map(_toList);

  Stream<List<ClassModel>> streamKelasMahasiswa() =>
      _col.where('anggota', arrayContains: _uid).snapshots().map(_toList);

  Stream<ClassModel?> streamById(String id) => _col.doc(id).snapshots().map(
      (d) => d.exists ? ClassModel.fromMap(d.id, d.data()!) : null);

  List<ClassModel> _toList(QuerySnapshot<Map<String, dynamic>> snap) {
    final list =
        snap.docs.map((d) => ClassModel.fromMap(d.id, d.data())).toList();
    list.sort((a, b) => a.nama.toLowerCase().compareTo(b.nama.toLowerCase()));
    return list;
  }

  String _kodeAcak() {
    const huruf = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final r = Random.secure();
    return List.generate(6, (_) => huruf[r.nextInt(huruf.length)]).join();
  }

  /// Dosen membuat kelas baru dengan kode gabung unik.
  Future<ClassModel> buat({
    required String nama,
    required String mataKuliah,
    required String dosenNama,
  }) async {
    for (var i = 0; i < 5; i++) {
      final kode = _kodeAcak();
      final codeRef = _db.collection('classCodes').doc(kode);
      if ((await codeRef.get()).exists) continue;

      final ref = _col.doc();
      final data = ClassModel(
        nama: nama,
        mataKuliah: mataKuliah,
        kodeGabung: kode,
        dosenUid: _uid,
        dosenNama: dosenNama,
      ).toMap();

      final batch = _db.batch();
      batch.set(ref, data);
      batch.set(codeRef, {'classId': ref.id});
      await batch.commit();
      return ClassModel.fromMap(ref.id, data);
    }
    throw Exception('Gagal membuat kode gabung');
  }

  /// Mahasiswa bergabung memakai kode kelas.
  Future<void> gabung(String kode, String nama) async {
    final snap =
        await _db.collection('classCodes').doc(kode.trim().toUpperCase()).get();
    if (!snap.exists) throw Exception('Kode kelas tidak ditemukan');
    final classId = snap.data()!['classId'] as String;
    await _col.doc(classId).update({
      'anggota': FieldValue.arrayUnion([_uid]),
      'anggotaNama.$_uid': nama,
    });
  }
}