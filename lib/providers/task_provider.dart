import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../services/notification_service.dart';
import '../services/photo_service.dart';
import '../services/task_service.dart';

class TaskProvider extends ChangeNotifier {
  final TaskService _service = TaskService();
  final NotificationService _notif = NotificationService.instance;

  bool _saving = false;
  bool get saving => _saving;

  Stream<List<TaskModel>> streamTasks() => _service.streamTasks();

  Future<bool> save(TaskModel t, {required bool isEdit}) async {
    _saving = true;
    notifyListeners();
    try {
      final String id;
      if (isEdit) {
        await _service.update(t);
        id = t.id;
      } else {
        id = await _service.add(t);
      }
      if (t.selesai) {
        await _notif.cancelTask(id);
      } else {
        await _notif.scheduleTask(
            taskId: id, judul: t.judul, deadline: t.deadline);
      }
      return true;
    } catch (_) {
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  Future<bool> setSelesai(TaskModel t, bool selesai) async {
    try {
      await _service.setSelesai(t.id, selesai);
      if (selesai) {
        await _notif.cancelTask(t.id);
      } else {
        await _notif.scheduleTask(
            taskId: t.id, judul: t.judul, deadline: t.deadline);
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> delete(TaskModel t) async {
    try {
      await _service.delete(t.id);
      await _notif.cancelTask(t.id);
      await PhotoService.hapus(t.fotoPath);
      return true;
    } catch (_) {
      return false;
    }
  }
}