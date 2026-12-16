import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/assignment_provider.dart';
import '../utils/format_util.dart';
import '../widgets/status_pengumpulan.dart';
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
    final tema = Theme.of(context);

    var daftar = prov.semua.where((e) {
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
      isi = Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            prov.semua.isEmpty
                ? 'Belum ada tugas dari dosen.\nGabung kelas lewat tab Kelas.'
                : 'Tidak ada tugas pada filter ini.',
            textAlign: TextAlign.center,
          ),
        ),
      );
    } else {
      isi = ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        itemCount: daftar.length,
        itemBuilder: (context, i) {
          final e = daftar[i];
          final s = prov.saya(e.tugas.id);
          final lewat = e.tugas.lewat && s == null;
          return Card(
            child: ListTile(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AssignmentDetailScreen(
                      kelas: e.kelas, tugasId: e.tugas.id),
                ),
              ),
              leading: CircleAvatar(
                backgroundColor: lewat
                    ? tema.colorScheme.errorContainer
                    : tema.colorScheme.primaryContainer,
                child: Icon(
                    s != null ? Icons.check : Icons.assignment,
                    size: 20),
              ),
              title: Text(e.tugas.judul),
              subtitle: Text(
                '${e.kelas.nama} \u2022 ${e.kelas.mataKuliah}\n'
                '${formatTanggal(e.tugas.deadline)}, ${formatJam(e.tugas.deadline)}'
                '${s == null ? ' \u2022 ${sisaWaktu(e.tugas.deadline)}' : ''}',
                style: TextStyle(color: lewat ? tema.colorScheme.error : null),
              ),
              isThreeLine: true,
              trailing: StatusPengumpulan(
                tugas: e.tugas,
                termuat: prov.termuat(e.tugas.id),
                sub: s,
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
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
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