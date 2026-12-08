import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/course_model.dart';
import '../models/schedule_model.dart';
import '../providers/course_provider.dart';
import '../providers/schedule_provider.dart';
import 'schedule_form_screen.dart';

class ScheduleListScreen extends StatefulWidget {
  const ScheduleListScreen({super.key});

  @override
  State<ScheduleListScreen> createState() => _ScheduleListScreenState();
}

class _ScheduleListScreenState extends State<ScheduleListScreen> {
  late final Stream<List<CourseModel>> _courseStream;
  late final Stream<List<ScheduleModel>> _scheduleStream;

  @override
  void initState() {
    super.initState();
    _courseStream = context.read<CourseProvider>().streamCourses();
    _scheduleStream = context.read<ScheduleProvider>().streamSchedules();
  }

  void _openForm([ScheduleModel? s]) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ScheduleFormScreen(schedule: s)),
    );
  }

  Future<void> _confirmDelete(ScheduleModel s, String namaMatkul) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus jadwal?'),
        content: Text('Jadwal $namaMatkul hari ${s.hari} akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    final ok = await context.read<ScheduleProvider>().delete(s.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? 'Jadwal dihapus' : 'Gagal menghapus')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Jadwal Kuliah')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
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
              final courseMap = {
                for (final c in courseSnap.data!) c.id: c,
              };
              final jadwal = schedSnap.data!;
              if (jadwal.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Text(
                      'Belum ada jadwal.\nKetuk tombol Tambah untuk memulai.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }

              final children = <Widget>[];
              for (final hari in daftarHari) {
                final items = jadwal.where((s) => s.hari == hari).toList()
                  ..sort((a, b) => a.jamMulai.compareTo(b.jamMulai));
                if (items.isEmpty) continue;

                children.add(Padding(
                  padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
                  child: Text(
                    hari,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ));

                for (final s in items) {
                  final course = courseMap[s.courseId];
                  final nama = course?.nama ?? 'Mata kuliah tidak ditemukan';
                  children.add(Card(
                    child: ListTile(
                      onTap: () => _openForm(s),
                      leading: const CircleAvatar(
                          child: Icon(Icons.schedule, size: 20)),
                      title: Text(nama),
                      subtitle: Text(
                        '${s.jamMulai} - ${s.jamSelesai} • ${s.ruang}'
                        '${course != null ? '\n${course.dosen}' : ''}',
                      ),
                      isThreeLine: course != null,
                      trailing: PopupMenuButton<String>(
                        onSelected: (v) {
                          if (v == 'edit') _openForm(s);
                          if (v == 'hapus') _confirmDelete(s, nama);
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(value: 'edit', child: Text('Edit')),
                          PopupMenuItem(value: 'hapus', child: Text('Hapus')),
                        ],
                      ),
                    ),
                  ));
                }
              }

              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                children: children,
              );
            },
          );
        },
      ),
    );
  }
}