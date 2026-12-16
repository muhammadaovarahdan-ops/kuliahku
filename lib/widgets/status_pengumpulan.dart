import 'package:flutter/material.dart';
import '../models/assignment_model.dart';
import '../models/submission_model.dart';

class StatusPengumpulan extends StatelessWidget {
  final AssignmentModel tugas;
  final bool termuat;
  final SubmissionModel? sub;
  const StatusPengumpulan({
    super.key,
    required this.tugas,
    required this.termuat,
    required this.sub,
  });

  @override
  Widget build(BuildContext context) {
    if (!termuat) return const SizedBox.shrink();
    final w = Theme.of(context).colorScheme;
    String teks;
    Color bg;
    Color fg;
    if (sub == null) {
      if (tugas.lewat) {
        teks = 'Terlambat';
        bg = w.errorContainer;
        fg = w.onErrorContainer;
      } else {
        teks = 'Belum dikumpulkan';
        bg = w.secondaryContainer;
        fg = w.onSecondaryContainer;
      }
    } else if (sub!.dinilai) {
      teks = 'Nilai ${sub!.nilai}';
      bg = w.tertiaryContainer;
      fg = w.onTertiaryContainer;
    } else {
      teks = 'Sudah dikumpulkan';
      bg = w.primaryContainer;
      fg = w.onPrimaryContainer;
    }
    return Chip(
      label: Text(teks, style: TextStyle(color: fg, fontSize: 12)),
      backgroundColor: bg,
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
    );
  }
}