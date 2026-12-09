import 'dart:io';
import 'package:flutter/material.dart';

class PhotoViewScreen extends StatelessWidget {
  final String path;
  const PhotoViewScreen({super.key, required this.path});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lampiran foto')),
      body: Center(
        child: InteractiveViewer(
          child: Image.file(
            File(path),
            errorBuilder: (context, error, stack) =>
                const Text('Foto tidak dapat dimuat'),
          ),
        ),
      ),
    );
  }
}