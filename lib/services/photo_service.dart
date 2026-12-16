import 'dart:convert';
import 'package:image_picker/image_picker.dart';

class PhotoService {
  static final ImagePicker _picker = ImagePicker();

  /// Ambil foto dari kamera/galeri, dikecilkan, lalu dikembalikan
  /// sebagai teks base64 (disimpan langsung di Firestore).
  static Future<String?> ambilBase64(ImageSource sumber) async {
    try {
      final x = await _picker.pickImage(
        source: sumber,
        maxWidth: 1000,
        maxHeight: 1400,
        imageQuality: 55,
      );
      if (x == null) return null;
      final bytes = await x.readAsBytes();
      return base64Encode(bytes);
    } catch (_) {
      return null;
    }
  }
}