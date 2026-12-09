import 'package:flutter/material.dart';
import '../models/course_model.dart';
import '../services/course_service.dart';
import '../services/notification_service.dart';
import '../services/photo_service.dart';

class CourseProvider extends ChangeNotifier {
  final CourseService _service = CourseService();

  bool _saving = false;
  bool get saving => _saving;

  Stream<List<CourseModel>> streamCourses() => _service.streamCourses();

  Future<bool> save(CourseModel c, {required bool isEdit}) async {
    _saving = true;
    notifyListeners();
    try {
      if (isEdit) {
        await _service.update(c);
      } else {
        await _service.add(c);
      }
      return true;
    } catch (_) {
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  Future<bool> delete(String id) async {
    try {
      final tugas = await _service.delete(id);
      for (final t in tugas) {
        await NotificationService.instance.cancelTask(t.id);
        await PhotoService.hapus(t.fotoPath);
      }
      return true;
    } catch (_) {
      return false;
    }
  }
}