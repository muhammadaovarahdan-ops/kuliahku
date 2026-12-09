import 'dart:io';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import '../models/course_model.dart';
import '../models/task_model.dart';
import '../providers/auth_provider.dart';
import '../providers/course_provider.dart';
import '../providers/task_provider.dart';
import '../services/pdf_service.dart';
import '../utils/format_util.dart';
import 'photo_view_screen.dart';
import 'task_form_screen.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  late final Stream<List<CourseModel>> _courseStream;
  late final Stream<List<TaskModel>> _taskStream;
  int _filter = 0; // 0 semua, 1 belum selesai, 2 selesai

  static const _labelFilter = [
    'Semua tugas',
    'Tugas belum selesai',
    'Tugas selesai',
  ];

  @override
  void initState() {
    super.initState();
    _courseStream = context.read<CourseProvider>().streamCourses();
    _taskStream = context.read<TaskProvider>().streamTasks();
  }

  void _openForm([TaskModel? t]) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TaskFormScreen(task: t)),
    );
  }

  void _lihatFoto(String path) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PhotoViewScreen(path: path)),
    );
  }

  Color _warnaPrioritas(String p) {
    switch (p) {
      case 'Tinggi':
        return Colors.red;
      case 'Sedang':
        return Colors.orange;
      default:
        return Colors.green;
    }
  }

  Future<void> _exportPdf(
      List<TaskModel> tugas, Map<String, CourseModel> courseMap) async {
    final nama = context.read<AuthProvider>().userData?.nama ?? '';
    try {
      final bytes = await PdfService.rekapTugas(
        nama: nama,
        filter: _labelFilter[_filter],
        tugas: tugas,
        courseMap: courseMap,
      );
      await Printing.layoutPdf(
        onLayout: (_) async => bytes,
        name: 'Rekap_Tugas_KuliahKu',
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membuat PDF')),
      );
    }
  }

  Future<void> _confirmDelete(TaskModel t) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus tugas?'),
        content: Text('"${t.judul}" akan dihapus.'),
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
    final ok = await context.read<TaskProvider>().delete(t);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? 'Tugas dihapus' : 'Gagal menghapus')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tugas')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
      body: StreamBuilder<List<CourseModel>>(
        stream: _courseStream,
        builder: (context, courseSnap) {
          return StreamBuilder<List<TaskModel>>(
            stream: _taskStream,
            builder: (context, taskSnap) {
              if (courseSnap.hasError || taskSnap.hasError) {
                return const Center(child: Text('Gagal memuat data.'));
              }
              if (!courseSnap.hasData || !taskSnap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final courseMap = {for (final c in courseSnap.data!) c.id: c};
              final semua = taskSnap.data!;

              final tampil = semua.where((t) {
                if (_filter == 1) return !t.selesai;
                if (_filter == 2) return t.selesai;
                return true;
              }).toList();
              // belum selesai dulu (deadline terdekat), lalu yang selesai
              tampil.sort((a, b) {
                if (a.selesai != b.selesai) return a.selesai ? 1 : -1;
                return a.deadline.compareTo(b.deadline);
              });

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Row(
                      children: [
                        for (final (i, label) in [
                          'Semua',
                          'Belum selesai',
                          'Selesai'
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
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: TextButton.icon(
                        onPressed: tampil.isEmpty
                            ? null
                            : () => _exportPdf(tampil, courseMap),
                        icon: const Icon(Icons.picture_as_pdf),
                        label: const Text('Export PDF'),
                      ),
                    ),
                  ),
                  Expanded(
                    child: tampil.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.all(32),
                              child: Text(
                                semua.isEmpty
                                    ? 'Belum ada tugas.\nKetuk tombol Tambah untuk memulai.'
                                    : 'Tidak ada tugas pada filter ini.',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 88),
                            itemCount: tampil.length,
                            itemBuilder: (context, i) =>
                                _kartu(tampil[i], courseMap),
                          ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _kartu(TaskModel t, Map<String, CourseModel> courseMap) {
    final course = courseMap[t.courseId];
    final terlambat = !t.selesai && t.deadline.isBefore(DateTime.now());
    final warnaDeadline = terlambat
        ? Theme.of(context).colorScheme.error
        : Theme.of(context).textTheme.bodySmall?.color;
    final adaFoto = t.fotoPath.isNotEmpty && File(t.fotoPath).existsSync();

    return Card(
      child: ListTile(
        onTap: () => _openForm(t),
        leading: Checkbox(
          value: t.selesai,
          onChanged: (v) =>
              context.read<TaskProvider>().setSelesai(t, v ?? false),
        ),
        title: Text(
          t.judul,
          style: TextStyle(
            decoration: t.selesai ? TextDecoration.lineThrough : null,
            color: t.selesai ? Colors.grey : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(course?.nama ?? 'Mata kuliah tidak ditemukan'),
            Text(
              '${formatTanggal(t.deadline)}, ${formatJam(t.deadline)}'
              '${t.selesai ? '' : ' • ${sisaWaktu(t.deadline)}'}',
              style: TextStyle(color: warnaDeadline),
            ),
            if (adaFoto) ...[
              const SizedBox(height: 8),
              GestureDetector(
                onTap: () => _lihatFoto(t.fotoPath),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(
                    File(t.fotoPath),
                    height: 80,
                    width: 80,
                    fit: BoxFit.cover,
                    cacheWidth: 240,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 4),
            Chip(
              label: Text(t.prioritas),
              visualDensity: VisualDensity.compact,
              side: BorderSide(color: _warnaPrioritas(t.prioritas)),
              labelStyle: TextStyle(
                  color: _warnaPrioritas(t.prioritas), fontSize: 12),
            ),
          ],
        ),
        isThreeLine: true,
        trailing: PopupMenuButton<String>(
          onSelected: (v) {
            if (v == 'edit') _openForm(t);
            if (v == 'hapus') _confirmDelete(t);
          },
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'edit', child: Text('Edit')),
            PopupMenuItem(value: 'hapus', child: Text('Hapus')),
          ],
        ),
      ),
    );
  }
}