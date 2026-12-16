import 'dart:async';
import 'package:flutter/material.dart';
import '../models/assignment_model.dart';
import '../models/class_model.dart';
import '../models/submission_model.dart';
import '../services/assignment_service.dart';
import '../services/class_service.dart';
import '../services/notification_service.dart';
import '../services/submission_service.dart';

class AssignmentItem {
  final AssignmentModel tugas;
  final ClassModel kelas;
  AssignmentItem(this.tugas, this.kelas);
}

class AssignmentProvider extends ChangeNotifier {
  final AssignmentService _service = AssignmentService();
  final ClassService _classService = ClassService();
  final SubmissionService _subService = SubmissionService();
  final NotificationService _notif = NotificationService.instance;

  bool _saving = false;
  bool get saving => _saving;

  // ---------- untuk dosen ----------
  Stream<List<AssignmentModel>> streamKelas(String classId) =>
      _service.stream(classId);

  Future<bool> simpan(String classId, AssignmentModel a,
      {required bool isEdit}) async {
    _saving = true;
    notifyListeners();
    try {
      if (isEdit) {
        await _service.update(classId, a);
      } else {
        await _service.add(classId, a);
      }
      return true;
    } catch (_) {
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  Future<bool> hapus(String classId, String id) async {
    try {
      await _service.delete(classId, id);
      return true;
    } catch (_) {
      return false;
    }
  }

  // ---------- untuk mahasiswa ----------
  StreamSubscription<List<ClassModel>>? _kelasSub;
  final Map<String, StreamSubscription<List<AssignmentModel>>> _tugasSubs = {};
  final Map<String, StreamSubscription<SubmissionModel?>> _sayaSubs = {};
  final Map<String, ClassModel> _kelas = {};
  final Map<String, List<AssignmentModel>> _tugas = {};
  final Map<String, SubmissionModel?> _saya = {};
  bool _mulai = false;
  bool _siap = false;

  bool get siap => _siap;

  List<AssignmentItem> get semua {
    final hasil = <AssignmentItem>[];
    _tugas.forEach((classId, list) {
      final k = _kelas[classId];
      if (k == null) return;
      for (final t in list) {
        hasil.add(AssignmentItem(t, k));
      }
    });
    hasil.sort((a, b) => a.tugas.deadline.compareTo(b.tugas.deadline));
    return hasil;
  }

  bool termuat(String assignmentId) => _saya.containsKey(assignmentId);
  SubmissionModel? saya(String assignmentId) => _saya[assignmentId];

  int get jumlahTerkumpul =>
      semua.where((e) => saya(e.tugas.id) != null).length;

  int get jumlahTerlambat => semua
      .where((e) =>
          termuat(e.tugas.id) && saya(e.tugas.id) == null && e.tugas.lewat)
      .length;

  int get jumlahPerluDikerjakan => semua
      .where((e) =>
          termuat(e.tugas.id) && saya(e.tugas.id) == null && !e.tugas.lewat)
      .length;

  void mulai() {
    if (_mulai) return;
    _mulai = true;
    _kelasSub = _classService.streamKelasMahasiswa().listen(
          _onKelas,
          onError: (_) {},
        );
  }

  void _onKelas(List<ClassModel> list) {
    final ids = list.map((e) => e.id).toSet();
    for (final id in _tugasSubs.keys.toList()) {
      if (!ids.contains(id)) {
        _tugasSubs.remove(id)?.cancel();
        _lepasKelas(id);
      }
    }
    for (final k in list) {
      _kelas[k.id] = k;
      if (!_tugasSubs.containsKey(k.id)) {
        _tugasSubs[k.id] = _service.stream(k.id).listen(
              (a) => _onTugas(k.id, a),
              onError: (_) {},
            );
      }
    }
    _siap = true;
    notifyListeners();
  }

  void _onTugas(String classId, List<AssignmentModel> list) {
    final lama = (_tugas[classId] ?? []).map((e) => e.id).toSet();
    final baru = list.map((e) => e.id).toSet();
    for (final id in lama.difference(baru)) {
      _hentikanTugas(id);
    }
    _tugas[classId] = list;
    final namaKelas = _kelas[classId]?.nama ?? '';
    for (final t in list) {
      if (!_sayaSubs.containsKey(t.id)) {
        _sayaSubs[t.id] = _subService.streamSaya(classId, t.id).listen(
              (s) => _onSaya(t.id, s),
              onError: (_) {},
            );
      }
      if (_saya[t.id] == null) {
        _notif.scheduleTask(
          taskId: 'asg_${t.id}',
          judul: '${t.judul} ($namaKelas)',
          deadline: t.deadline,
        );
      }
    }
    notifyListeners();
  }

  void _onSaya(String assignmentId, SubmissionModel? s) {
    _saya[assignmentId] = s;
    if (s != null) _notif.cancelTask('asg_$assignmentId');
    notifyListeners();
  }

  void _hentikanTugas(String assignmentId) {
    _sayaSubs.remove(assignmentId)?.cancel();
    _saya.remove(assignmentId);
    _notif.cancelTask('asg_$assignmentId');
  }

  void _lepasKelas(String classId) {
    for (final t in _tugas[classId] ?? <AssignmentModel>[]) {
      _hentikanTugas(t.id);
    }
    _tugas.remove(classId);
    _kelas.remove(classId);
  }

  /// Dipanggil saat logout.
  void reset() {
    _kelasSub?.cancel();
    _kelasSub = null;
    for (final s in _tugasSubs.values) {
      s.cancel();
    }
    _tugasSubs.clear();
    for (final s in _sayaSubs.values) {
      s.cancel();
    }
    _sayaSubs.clear();
    for (final id in _tugas.keys.toList()) {
      for (final t in _tugas[id] ?? <AssignmentModel>[]) {
        _notif.cancelTask('asg_${t.id}');
      }
    }
    _tugas.clear();
    _kelas.clear();
    _saya.clear();
    _mulai = false;
    _siap = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _kelasSub?.cancel();
    for (final s in _tugasSubs.values) {
      s.cancel();
    }
    for (final s in _sayaSubs.values) {
      s.cancel();
    }
    super.dispose();
  }
}