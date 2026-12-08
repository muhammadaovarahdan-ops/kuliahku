import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../services/task_service.dart';

class TaskProvider extends ChangeNotifier {
  final TaskService _service = TaskService();

  bool _saving = false;
  bool get saving => _saving;

  Stream<List<TaskModel>> streamTasks() => _service.streamTasks();

  Future<bool> save(TaskModel t, {required bool isEdit}) async {
    _saving = true;
    notifyListeners();
    try {
      if (isEdit) {
        await _service.update(t);
      } else {
        await _service.add(t);
      }
      return true;
    } catch (_) {
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  Future<bool> setSelesai(String id, bool selesai) async {
    try {
      await _service.setSelesai(id, selesai);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<bool> delete(String id) async {
    try {
      await _service.delete(id);
      return true;
    } catch (_) {
      return false;
    }
  }
}