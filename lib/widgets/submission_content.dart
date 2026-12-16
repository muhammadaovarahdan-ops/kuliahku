import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/submission_model.dart';
import '../screens/photo_view_screen.dart';

class SubmissionContent extends StatelessWidget {
  final SubmissionModel sub;
  const SubmissionContent({super.key, required this.sub});

  Future<void> _bukaTautan(BuildContext context, String url) async {
    var u = url.trim();
    if (!u.startsWith('http')) u = 'https://$u';
    var ok = false;
    try {
      ok = await launchUrl(Uri.parse(u), mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tautan tidak dapat dibuka')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final kosong = sub.teks.isEmpty && sub.tautan.isEmpty && sub.foto.isEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (kosong) const Text('Tidak ada isi jawaban.'),
        if (sub.teks.isNotEmpty) ...[
          Text('Catatan jawaban',
              style: tema.textTheme.labelLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          SelectableText(sub.teks),
          const SizedBox(height: 12),
        ],
        if (sub.tautan.isNotEmpty) ...[
          Text('Tautan',
              style: tema.textTheme.labelLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          InkWell(
            onTap: () => _bukaTautan(context, sub.tautan),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Icon(Icons.link, color: tema.colorScheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      sub.tautan,
                      style: TextStyle(
                        color: tema.colorScheme.primary,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (sub.foto.isNotEmpty) ...[
          Text('Foto (${sub.foto.length})',
              style: tema.textTheme.labelLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final f in sub.foto)
                Builder(builder: (context) {
                  final bytes = base64Decode(f);
                  return GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => PhotoViewScreen(bytes: bytes)),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.memory(
                        bytes,
                        width: 96,
                        height: 96,
                        fit: BoxFit.cover,
                        cacheWidth: 288,
                      ),
                    ),
                  );
                }),
            ],
          ),
        ],
      ],
    );
  }
}