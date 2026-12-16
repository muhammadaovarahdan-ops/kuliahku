import 'dart:typed_data';
import 'package:flutter/material.dart';

class PhotoViewScreen extends StatelessWidget {
  final Uint8List bytes;
  const PhotoViewScreen({super.key, required this.bytes});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Foto jawaban')),
      body: Center(
        child: InteractiveViewer(
          child: Image.memory(
            bytes,
            errorBuilder: (context, error, stack) =>
                const Text('Foto tidak dapat dimuat'),
          ),
        ),
      ),
    );
  }
}