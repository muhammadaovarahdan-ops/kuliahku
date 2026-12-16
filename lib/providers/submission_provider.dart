import 'package:flutter/material.dart';
import '../models/submission_model.dart';
import '../services/submission_service.dart';

class SubmissionProvider extends ChangeNotifier {
  final SubmissionService _service = SubmissionService();

  bool _saving = false;
  bool get saving => _saving;

  Stream<List<SubmissionModel>> streamSemua(
          String classId, String assignmentId) =>
      _service.streamSemua(classId, assignmentId);

  Stream<SubmissionModel?> streamSaya(String classId, String assignmentId) =>
      _service.streamSaya(classId, assignmentId);

  Future<bool> kumpulkan({
    required String classId,
    required String assignmentId,
    required String nama,
    required String teks,
    required String tautan,
    required List<String> foto,
  }) async {
    _saving = true;
    notifyListeners();
    try {
      await _service.kumpulkan(
        classId: classId,
        assignmentId: assignmentId,
        nama: nama,
        teks: teks,
        tautan: tautan,
        foto: foto,
      );
      return true;
    } catch (_) {
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  Future<bool> beriNilai({
    required String classId,
    required String assignmentId,
    required String studentId,
    required int nilai,
    required String komentar,
  }) async {
    _saving = true;
    notifyListeners();
    try {
      await _service.beriNilai(
        classId: classId,
        assignmentId: assignmentId,
        studentId: studentId,
        nilai: nilai,
        komentar: komentar,
      );
      return true;
    } catch (_) {
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}