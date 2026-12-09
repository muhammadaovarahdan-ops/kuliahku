import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class PhotoService {
  static final ImagePicker _picker = ImagePicker();

  /// Ambil foto dari kamera/galeri, lalu salin ke penyimpanan aplikasi.
  /// Mengembalikan path file, atau null kalau dibatalkan/gagal.
  static Future<String?> ambil(ImageSource sumber) async {
    try {
      final x = await _picker.pickImage(
        source: sumber,
        maxWidth: 1280,
        imageQuality: 80,
      );
      if (x == null) return null;

      final dir = await getApplicationDocumentsDirectory();
      final folder = Directory('${dir.path}/lampiran');
      if (!await folder.exists()) await folder.create(recursive: true);

      final tujuan =
          '${folder.path}/${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(x.path).copy(tujuan);
      return tujuan;
    } catch (_) {
      return null;
    }
  }

  static Future<void> hapus(String path) async {
    if (path.isEmpty) return;
    try {
      final f = File(path);
      if (await f.exists()) await f.delete();
    } catch (_) {}
  }
}