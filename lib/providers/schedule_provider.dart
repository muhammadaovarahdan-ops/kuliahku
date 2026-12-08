import 'package:flutter/material.dart';
import '../models/schedule_model.dart';
import '../services/schedule_service.dart';

class ScheduleProvider extends ChangeNotifier {
  final ScheduleService _service = ScheduleService();

  bool _saving = false;
  bool get saving => _saving;

  Stream<List<ScheduleModel>> streamSchedules() => _service.streamSchedules();

  Future<bool> save(ScheduleModel s, {required bool isEdit}) async {
    _saving = true;
    notifyListeners();
    try {
      if (isEdit) {
        await _service.update(s);
      } else {
        await _service.add(s);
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
      await _service.delete(id);
      return true;
    } catch (_) {
      return false;
    }
  }
}