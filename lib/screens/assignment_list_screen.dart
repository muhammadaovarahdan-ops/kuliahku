import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/assignment_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/fade_in.dart';
import '../widgets/tugas_card.dart';
import 'assignment_detail_screen.dart';

class AssignmentListScreen extends StatefulWidget {
  const AssignmentListScreen({super.key});

  @override
  State<AssignmentListScreen> createState() => _AssignmentListScreenState();
}

class _AssignmentListScreenState extends State<AssignmentListScreen> {
  int _filter = 0; // 0 semua, 1 belum dikumpulkan, 2 sudah dikumpulkan

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<AssignmentProvider>();

    final daftar = prov.semua.where((e) {
      final sudah = prov.saya(e.tugas.id) != null;
      if (_filter == 1) return !sudah;
      if (_filter == 2) return sudah;
      return true;
    }).toList();
    daftar.sort((a, b) {
      final sa = prov.saya(a.tugas.id) != null;
      final sb = prov.saya(b.tugas.id) != null;
      if (sa != sb) return sa ? 1 : -1;
      return a.tugas.deadline.compareTo(b.tugas.deadline);
    });

    Widget isi;
    if (!prov.siap) {
      isi = const Center(child: CircularProgressIndicator());
    } else if (daftar.isEmpty) {
      isi = EmptyState(
        ikon: Icons.task_alt,
        judul: prov.semua.isEmpty
            ? 'Belum ada tugas dari dosen'
            : 'Tidak ada tugas pada filter ini',
        pesan: prov.semua.isEmpty
            ? 'Gabung kelas lewat tab Kelas untuk menerima tugas.'
            : null,
      );
    } else {
      isi = ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: daftar.length,
        itemBuilder: (context, i) {
          final e = daftar[i];
          return FadeIn(
            index: i,
            child: TugasCard(
              item: e,
              termuat: prov.termuat(e.tugas.id),
              sub: prov.saya(e.tugas.id),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AssignmentDetailScreen(
                      kelas: e.kelas, tugasId: e.tugas.id),
                ),
              ),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Tugas')),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(
              children: [
                for (final (i, label) in [
                  'Semua',
                  'Belum dikumpulkan',
                  'Sudah dikumpulkan'
                ].indexed) ...[
                  ChoiceChip(
                    label: Text(label),
                    selected: _filter == i,
                    onSelected: (_) => setState(() => _filter = i),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          Expanded(child: isi),
        ],
      ),
    );
  }
}