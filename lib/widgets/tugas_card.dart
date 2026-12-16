import 'package:flutter/material.dart';
import '../models/submission_model.dart';
import '../providers/assignment_provider.dart';
import '../utils/format_util.dart';
import 'status_pengumpulan.dart';

class TugasCard extends StatelessWidget {
  final AssignmentItem item;
  final bool termuat;
  final SubmissionModel? sub;
  final VoidCallback onTap;
  const TugasCard({
    super.key,
    required this.item,
    required this.termuat,
    required this.sub,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final t = item.tugas;
    final k = item.kelas;
    final tema = Theme.of(context);
    final skema = tema.colorScheme;
    final sudah = sub != null;
    final lewat = t.lewat && !sudah;
    final warna = sudah ? Colors.green : (lewat ? skema.error : skema.primary);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 6, color: warna),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              t.judul,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: tema.textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          if (t.baru && !sudah)
                            Container(
                              margin: const EdgeInsets.only(left: 8),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: skema.tertiaryContainer,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text('Baru',
                                  style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: skema.onTertiaryContainer)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${k.nama} \u2022 ${k.mataKuliah}',
                        style: tema.textTheme.bodySmall
                            ?.copyWith(color: skema.onSurfaceVariant),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Icon(Icons.event, size: 16, color: warna),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              '${formatTanggal(t.deadline)}, ${formatJam(t.deadline)}'
                              '${sudah ? '' : ' \u2022 ${sisaWaktu(t.deadline)}'}',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: lewat ? skema.error : null,
                              ),
                            ),
                          ),
                          StatusPengumpulan(
                              tugas: t, termuat: termuat, sub: sub),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}