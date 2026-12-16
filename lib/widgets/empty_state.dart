import 'package:flutter/material.dart';

class EmptyState extends StatelessWidget {
  final IconData ikon;
  final String judul;
  final String? pesan;
  const EmptyState({super.key, required this.ikon, required this.judul, this.pesan});

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: tema.colorScheme.primaryContainer,
              ),
              child: Icon(ikon,
                  size: 44, color: tema.colorScheme.onPrimaryContainer),
            ),
            const SizedBox(height: 20),
            Text(judul,
                textAlign: TextAlign.center,
                style: tema.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            if (pesan != null) ...[
              const SizedBox(height: 8),
              Text(pesan!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: tema.colorScheme.onSurfaceVariant)),
            ],
          ],
        ),
      ),
    );
  }
}