import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/assignment_model.dart';
import '../models/class_model.dart';
import '../providers/assignment_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/class_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format_util.dart';
import '../widgets/fade_in.dart';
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
      MaterialPageRoute(builder: (_) => AssignmentFormScreen(classId: k.id)),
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
        final warna = AppColors.untuk(k.nama);
        return Scaffold(
          appBar: AppBar(title: Text(k.nama)),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _kartuInfo(k, warna, anggota.length),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: Text('Tugas kelas',
                        style: tema.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w800)),
                  ),
                  if (_dosen)
                    FilledButton.tonalIcon(
                      onPressed: () => _buatTugas(k),
                      icon: const Icon(Icons.add),
                      label: const Text('Buat tugas'),
                    ),
                ],
              ),
              const SizedBox(height: 10),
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
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Icon(Icons.assignment_outlined,
                                size: 32,
                                color: tema.colorScheme.onSurfaceVariant),
                            const SizedBox(height: 8),
                            Text(
                              _dosen
                                  ? 'Belum ada tugas. Ketuk Buat tugas.'
                                  : 'Belum ada tugas dari dosen.',
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: [
                      for (var i = 0; i < list.length; i++)
                        FadeIn(
                          index: i,
                          child: Card(
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => _bukaTugas(k, list[i]),
                              child: Padding(
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      backgroundColor: list[i].lewat
                                          ? tema.colorScheme.errorContainer
                                          : tema.colorScheme.primaryContainer,
                                      child: Icon(
                                          list[i].lewat
                                              ? Icons.history
                                              : Icons.assignment,
                                          size: 20),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(list[i].judul,
                                              style: const TextStyle(
                                                  fontWeight:
                                                      FontWeight.w700)),
                                          const SizedBox(height: 2),
                                          Text(
                                            '${formatTanggal(list[i].deadline)}, ${formatJam(list[i].deadline)}',
                                            style: const TextStyle(
                                                fontSize: 12.5),
                                          ),
                                          Text(
                                            sisaWaktu(list[i].deadline),
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              color: list[i].lewat
                                                  ? tema.colorScheme.error
                                                  : tema.colorScheme
                                                      .onSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (list[i].baru)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: tema
                                              .colorScheme.tertiaryContainer,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text('Baru',
                                            style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                                color: tema.colorScheme
                                                    .onTertiaryContainer)),
                                      )
                                    else
                                      const Icon(Icons.chevron_right),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              Text('Anggota (${anggota.length})',
                  style: tema.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              if (anggota.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                        child: Text('Belum ada mahasiswa yang bergabung.')),
                  ),
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final nama in anggota)
                      Chip(
                        avatar: CircleAvatar(
                          backgroundColor: AppColors.untuk(nama),
                          child: Text(
                            nama.isNotEmpty ? nama[0].toUpperCase() : '?',
                            style: const TextStyle(
                                color: Colors.white, fontSize: 12),
                          ),
                        ),
                        label: Text(nama),
                      ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _kartuInfo(ClassModel k, Color warna, int jumlah) {
    final tema = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [warna, Color.lerp(warna, Colors.black, 0.28)!],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(k.mataKuliah,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text('Dosen: ${k.dosenNama}',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.9))),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text('$jumlah anggota',
                style: const TextStyle(color: Colors.white, fontSize: 12.5)),
          ),
          if (_dosen) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 6, 10),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Kode gabung',
                            style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 12)),
                        Text(
                          k.kodeGabung,
                          style: tema.textTheme.headlineMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 4),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.copy, color: Colors.white),
                    tooltip: 'Salin kode',
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: k.kodeGabung));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Kode disalin')),
                      );
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.share, color: Colors.white),
                    tooltip: 'Bagikan ke WhatsApp dan lainnya',
                    onPressed: () => _bagikan(k),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}