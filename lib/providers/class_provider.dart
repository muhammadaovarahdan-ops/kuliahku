import 'package:flutter/material.dart';
import '../models/class_model.dart';
import '../services/class_service.dart';

class ClassProvider extends ChangeNotifier {
  final ClassService _service = ClassService();

  bool _saving = false;
  bool get saving => _saving;

  Stream<List<ClassModel>> streamKelas({required bool dosen}) =>
      dosen ? _service.streamKelasDosen() : _service.streamKelasMahasiswa();

  Stream<ClassModel?> streamById(String id) => _service.streamById(id);

  Future<ClassModel?> buat({
    required String nama,
    required String mataKuliah,
    required String dosenNama,
  }) async {
    _saving = true;
    notifyListeners();
    try {
      return await _service.buat(
          nama: nama, mataKuliah: mataKuliah, dosenNama: dosenNama);
    } catch (_) {
      return null;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  /// Mengembalikan null bila berhasil, atau pesan galat.
  Future<String?> gabung(String kode, String nama) async {
    try {
      await _service.gabung(kode, nama);
      return null;
    } catch (e) {
      if (e.toString().contains('Kode kelas tidak ditemukan')) {
        return 'Kode kelas tidak ditemukan.';
      }
      return 'Gagal bergabung. Periksa koneksi lalu coba lagi.';
    }
  }
}