import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/course_model.dart';
import '../models/schedule_model.dart';
import '../providers/assignment_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/course_provider.dart';
import '../providers/schedule_provider.dart';
import '../utils/format_util.dart';
import '../widgets/fade_in.dart';
import '../widgets/gradient_header.dart';
import '../widgets/tugas_card.dart';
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
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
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

    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _header(nama, now, prov),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _judul('Jadwal hari ini', ket: hariIni),
              if (jadwalHariIni.isEmpty)
                _kosong(Icons.weekend_outlined, 'Tidak ada jadwal kuliah hari ini.')
              else
                for (var i = 0; i < jadwalHariIni.length; i++)
                  FadeIn(
                    index: i,
                    child: _kartuJadwal(jadwalHariIni[i],
                        courseMap[jadwalHariIni[i].courseId], menitSekarang),
                  ),
              const SizedBox(height: 16),
              _judul('Tugas yang belum dikumpulkan'),
              if (!prov.siap)
                _kosong(Icons.hourglass_empty, 'Memuat tugas...')
              else if (belumKumpul.isEmpty)
                _kosong(
                  Icons.celebration_outlined,
                  prov.semua.isEmpty
                      ? 'Belum ada tugas dari dosen.\nGabung kelas lewat tab Kelas.'
                      : 'Semua tugas sudah dikumpulkan. Mantap!',
                )
              else
                for (var i = 0; i < belumKumpul.length; i++)
                  FadeIn(
                    index: i,
                    child: TugasCard(
                      item: belumKumpul[i],
                      termuat: prov.termuat(belumKumpul[i].tugas.id),
                      sub: prov.saya(belumKumpul[i].tugas.id),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AssignmentDetailScreen(
                            kelas: belumKumpul[i].kelas,
                            tugasId: belumKumpul[i].tugas.id,
                          ),
                        ),
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _header(String nama, DateTime now, AssignmentProvider prov) {
    final inisial = nama.isNotEmpty ? nama[0].toUpperCase() : '?';
    return GradientHeader(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: Colors.white.withValues(alpha: 0.22),
                child: Text(inisial,
                    style: const TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Halo,',
                        style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8))),
                    Text(
                      nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.account_circle_outlined,
                    color: Colors.white, size: 28),
                tooltip: 'Profil',
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const ProfileScreen())),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(formatTanggal(now),
              style: TextStyle(color: Colors.white.withValues(alpha: 0.85))),
          const SizedBox(height: 18),
          Row(
            children: [
              _stat('Perlu\ndikerjakan', prov.jumlahPerluDikerjakan,
                  Icons.pending_actions),
              const SizedBox(width: 10),
              _stat('Terlambat', prov.jumlahTerlambat, Icons.warning_amber),
              const SizedBox(width: 10),
              _stat('Terkumpul', prov.jumlahTerkumpul, Icons.check_circle),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, int nilai, IconData ikon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(ikon, color: Colors.white, size: 20),
            const SizedBox(height: 4),
            Text('$nilai',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800)),
            Text(label,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 11.5)),
          ],
        ),
      ),
    );
  }

  Widget _judul(String teks, {String? ket}) {
    final tema = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(teks,
                style: tema.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w800)),
          ),
          if (ket != null)
            Text(ket,
                style: TextStyle(color: tema.colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }

  Widget _kosong(IconData ikon, String teks) {
    final skema = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(ikon, size: 32, color: skema.onSurfaceVariant),
            const SizedBox(height: 8),
            Text(teks,
                textAlign: TextAlign.center,
                style: TextStyle(color: skema.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }

  Widget _kartuJadwal(ScheduleModel s, CourseModel? c, int menitSekarang) {
    final skema = Theme.of(context).colorScheme;
    final berlangsung = menitSekarang >= _menit(s.jamMulai) &&
        menitSekarang < _menit(s.jamSelesai);
    return Card(
      color: berlangsung ? skema.primaryContainer : null,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            SizedBox(
              width: 56,
              child: Column(
                children: [
                  Text(s.jamMulai,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 16)),
                  Text(s.jamSelesai,
                      style: TextStyle(
                          fontSize: 12, color: skema.onSurfaceVariant)),
                ],
              ),
            ),
            Container(
              width: 3,
              height: 36,
              margin: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: skema.primary,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c?.nama ?? 'Mata kuliah tidak ditemukan',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  Text('Ruang ${s.ruang}',
                      style: TextStyle(color: skema.onSurfaceVariant)),
                ],
              ),
            ),
            if (berlangsung)
              Chip(
                label: const Text('Berlangsung'),
                visualDensity: VisualDensity.compact,
                backgroundColor: skema.primary,
                labelStyle: TextStyle(color: skema.onPrimary, fontSize: 12),
                side: BorderSide.none,
              ),
          ],
        ),
      ),
    );
  }
}