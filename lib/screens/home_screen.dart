import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/course_model.dart';
import '../models/schedule_model.dart';
import '../providers/assignment_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/course_provider.dart';
import '../providers/schedule_provider.dart';
import '../utils/format_util.dart';
import '../widgets/status_pengumpulan.dart';
import 'assignment_detail_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final Stream<List<CourseModel>> _courseStream;
  late final Stream<List<ScheduleModel>> _scheduleStream;

  @override
  void initState() {
    super.initState();
    _courseStream = context.read<CourseProvider>().streamCourses();
    _scheduleStream = context.read<ScheduleProvider>().streamSchedules();
  }

  int _menit(String t) {
    final p = t.split(':');
    return int.parse(p[0]) * 60 + int.parse(p[1]);
  }

  @override
  Widget build(BuildContext context) {
    final nama = context.watch<AuthProvider>().userData?.nama ?? '';
    return Scaffold(
      appBar: AppBar(
        title: const Text('KuliahKu'),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle),
            tooltip: 'Profil',
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ProfileScreen())),
          ),
        ],
      ),
      body: StreamBuilder<List<CourseModel>>(
        stream: _courseStream,
        builder: (context, courseSnap) {
          return StreamBuilder<List<ScheduleModel>>(
            stream: _scheduleStream,
            builder: (context, schedSnap) {
              if (courseSnap.hasError || schedSnap.hasError) {
                return const Center(child: Text('Gagal memuat data.'));
              }
              if (!courseSnap.hasData || !schedSnap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              return _isi(
                nama,
                {for (final c in courseSnap.data!) c.id: c},
                schedSnap.data!,
              );
            },
          );
        },
      ),
    );
  }

  Widget _isi(
    String nama,
    Map<String, CourseModel> courseMap,
    List<ScheduleModel> semuaJadwal,
  ) {
    final prov = context.watch<AssignmentProvider>();
    final now = DateTime.now();
    final hariIni = daftarHari[now.weekday - 1];
    final menitSekarang = now.hour * 60 + now.minute;

    final jadwalHariIni = semuaJadwal.where((s) => s.hari == hariIni).toList()
      ..sort((a, b) => a.jamMulai.compareTo(b.jamMulai));

    final belumKumpul = prov.semua
        .where((e) => prov.termuat(e.tugas.id) && prov.saya(e.tugas.id) == null)
        .take(5)
        .toList();

    final tema = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Halo, $nama!', style: tema.textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(formatTanggal(now), style: tema.textTheme.bodyMedium),
        const SizedBox(height: 16),
        Row(
          children: [
            _ringkas('Perlu\ndikerjakan', prov.jumlahPerluDikerjakan,
                Icons.pending_actions, tema.colorScheme.primary),
            const SizedBox(width: 8),
            _ringkas('Terlambat', prov.jumlahTerlambat, Icons.warning_amber,
                tema.colorScheme.error),
            const SizedBox(width: 8),
            _ringkas('Terkumpul', prov.jumlahTerkumpul, Icons.check_circle,
                Colors.green),
          ],
        ),
        const SizedBox(height: 24),
        Text('Jadwal hari ini ($hariIni)',
            style: tema.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (jadwalHariIni.isEmpty)
          _kosong('Tidak ada jadwal kuliah hari ini.')
        else
          for (final s in jadwalHariIni)
            _kartuJadwal(s, courseMap[s.courseId], menitSekarang),
        const SizedBox(height: 24),
        Text('Tugas yang belum dikumpulkan',
            style: tema.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (!prov.siap)
          _kosong('Memuat tugas...')
        else if (belumKumpul.isEmpty)
          _kosong(prov.semua.isEmpty
              ? 'Belum ada tugas dari dosen.\nGabung kelas lewat tab Kelas.'
              : 'Semua tugas sudah dikumpulkan. Mantap!')
        else
          for (final e in belumKumpul)
            Card(
              child: ListTile(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AssignmentDetailScreen(
                        kelas: e.kelas, tugasId: e.tugas.id),
                  ),
                ),
                leading: CircleAvatar(
                  backgroundColor: e.tugas.lewat
                      ? tema.colorScheme.errorContainer
                      : tema.colorScheme.tertiaryContainer,
                  child: const Icon(Icons.school, size: 20),
                ),
                title: Text(e.tugas.judul),
                subtitle: Text(
                  '${e.kelas.nama} \u2022 ${e.kelas.mataKuliah}\n'
                  '${formatTanggal(e.tugas.deadline)}, ${formatJam(e.tugas.deadline)} \u2022 ${sisaWaktu(e.tugas.deadline)}',
                  style: TextStyle(
                      color: e.tugas.lewat ? tema.colorScheme.error : null),
                ),
                isThreeLine: true,
                trailing: StatusPengumpulan(
                  tugas: e.tugas,
                  termuat: prov.termuat(e.tugas.id),
                  sub: prov.saya(e.tugas.id),
                ),
              ),
            ),
      ],
    );
  }

  Widget _ringkas(String label, int nilai, IconData ikon, Color warna) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            children: [
              Icon(ikon, color: warna),
              const SizedBox(height: 4),
              Text('$nilai',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
              Text(label,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }

  Widget _kosong(String teks) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(child: Text(teks, textAlign: TextAlign.center)),
      ),
    );
  }

  Widget _kartuJadwal(ScheduleModel s, CourseModel? c, int menitSekarang) {
    final berlangsung = menitSekarang >= _menit(s.jamMulai) &&
        menitSekarang < _menit(s.jamSelesai);
    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.schedule, size: 20)),
        title: Text(c?.nama ?? 'Mata kuliah tidak ditemukan'),
        subtitle: Text('${s.jamMulai} - ${s.jamSelesai} \u2022 ${s.ruang}'),
        trailing: berlangsung
            ? Chip(
                label: const Text('Berlangsung'),
                visualDensity: VisualDensity.compact,
                backgroundColor:
                    Theme.of(context).colorScheme.primaryContainer,
              )
            : null,
      ),
    );
  }
}