import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/assignment_model.dart';
import '../models/class_model.dart';
import '../providers/assignment_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/class_provider.dart';
import '../utils/format_util.dart';
import 'assignment_detail_screen.dart';
import 'assignment_form_screen.dart';

class ClassDetailScreen extends StatefulWidget {
  final ClassModel kelas;
  const ClassDetailScreen({super.key, required this.kelas});

  @override
  State<ClassDetailScreen> createState() => _ClassDetailScreenState();
}

class _ClassDetailScreenState extends State<ClassDetailScreen> {
  late final bool _dosen;
  late final Stream<ClassModel?> _kelasStream;
  late final Stream<List<AssignmentModel>> _tugasStream;

  @override
  void initState() {
    super.initState();
    _dosen = context.read<AuthProvider>().isDosen;
    _kelasStream = context.read<ClassProvider>().streamById(widget.kelas.id);
    _tugasStream =
        context.read<AssignmentProvider>().streamKelas(widget.kelas.id);
  }

  Future<void> _bagikan(ClassModel k) async {
    final teks = 'Ayo bergabung ke kelas ${k.nama} (${k.mataKuliah}) '
        'di aplikasi KuliahKu.\n\n'
        'Kode kelas: ${k.kodeGabung}\n\n'
        'Unduh aplikasi: '
        'https://github.com/muhammadaovarahdan-ops/uas-mobile-701240048-Kuliahku/releases/latest';
    await Share.share(teks, subject: 'Kode kelas KuliahKu');
  }

  void _buatTugas(ClassModel k) {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => AssignmentFormScreen(classId: k.id)),
    );
  }

  void _bukaTugas(ClassModel k, AssignmentModel t) {
    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (_) => AssignmentDetailScreen(kelas: k, tugasId: t.id)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<ClassModel?>(
      stream: _kelasStream,
      initialData: widget.kelas,
      builder: (context, snapshot) {
        final k = snapshot.data ?? widget.kelas;
        final anggota = k.anggotaNama.values.toList()
          ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
        final tema = Theme.of(context);
        return Scaffold(
          appBar: AppBar(title: Text(k.nama)),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.menu_book)),
                  title: Text(k.mataKuliah),
                  subtitle: Text('Dosen: ${k.dosenNama}'),
                ),
              ),
              if (_dosen)
                Card(
                  color: tema.colorScheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Kode gabung'),
                              Text(
                                k.kodeGabung,
                                style: tema.textTheme.headlineMedium
                                    ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 4),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.copy),
                          tooltip: 'Salin kode',
                          onPressed: () {
                            Clipboard.setData(
                                ClipboardData(text: k.kodeGabung));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Kode disalin')),
                            );
                          },
                        ),
                        IconButton.filled(
                          icon: const Icon(Icons.share),
                          tooltip: 'Bagikan ke WhatsApp dan lainnya',
                          onPressed: () => _bagikan(k),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text('Tugas kelas',
                        style: tema.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold)),
                  ),
                  if (_dosen)
                    FilledButton.tonalIcon(
                      onPressed: () => _buatTugas(k),
                      icon: const Icon(Icons.add),
                      label: const Text('Buat tugas'),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              StreamBuilder<List<AssignmentModel>>(
                stream: _tugasStream,
                builder: (context, snap) {
                  if (snap.hasError) {
                    return const Card(
                      child: Padding(
                        padding: EdgeInsets.all(16),
                        child: Center(child: Text('Gagal memuat tugas.')),
                      ),
                    );
                  }
                  if (!snap.hasData) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  final list = snap.data!;
                  if (list.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Center(
                          child: Text(
                            _dosen
                                ? 'Belum ada tugas. Ketuk Buat tugas.'
                                : 'Belum ada tugas dari dosen.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: [
                      for (final t in list)
                        Card(
                          child: ListTile(
                            onTap: () => _bukaTugas(k, t),
                            leading: CircleAvatar(
                              child: Icon(
                                  t.lewat ? Icons.history : Icons.assignment),
                            ),
                            title: Text(t.judul),
                            subtitle: Text(
                              '${formatTanggal(t.deadline)}, ${formatJam(t.deadline)}\n'
                              '${sisaWaktu(t.deadline)}',
                              style: TextStyle(
                                  color: t.lewat
                                      ? tema.colorScheme.error
                                      : null),
                            ),
                            isThreeLine: true,
                            trailing: t.baru
                                ? Chip(
                                    label: const Text('Baru'),
                                    visualDensity: VisualDensity.compact,
                                    backgroundColor:
                                        tema.colorScheme.tertiaryContainer,
                                  )
                                : const Icon(Icons.chevron_right),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              Text('Anggota (${anggota.length})',
                  style: tema.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              if (anggota.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                        child: Text('Belum ada mahasiswa yang bergabung.')),
                  ),
                )
              else
                for (final nama in anggota)
                  Card(
                    child: ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.person)),
                      title: Text(nama),
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }
}