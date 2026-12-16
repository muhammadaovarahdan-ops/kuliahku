import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/assignment_model.dart';
import '../models/class_model.dart';
import '../providers/assignment_provider.dart';
import '../providers/auth_provider.dart';
import '../utils/format_util.dart';
import 'assignment_form_screen.dart';

class AssignmentDetailScreen extends StatefulWidget {
  final ClassModel kelas;
  final String tugasId;
  const AssignmentDetailScreen(
      {super.key, required this.kelas, required this.tugasId});

  @override
  State<AssignmentDetailScreen> createState() =>
      _AssignmentDetailScreenState();
}

class _AssignmentDetailScreenState extends State<AssignmentDetailScreen> {
  late final Stream<List<AssignmentModel>> _stream;
  late final bool _dosen;

  @override
  void initState() {
    super.initState();
    _dosen = context.read<AuthProvider>().isDosen;
    _stream = context.read<AssignmentProvider>().streamKelas(widget.kelas.id);
  }

  Future<void> _hapus() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus tugas?'),
        content: const Text('Tugas akan hilang dari semua mahasiswa.'),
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
    final ok = await context
        .read<AssignmentProvider>()
        .hapus(widget.kelas.id, widget.tugasId);
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menghapus')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return StreamBuilder<List<AssignmentModel>>(
      stream: _stream,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return Scaffold(
            appBar: AppBar(title: const Text('Tugas')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }
        final cocok =
            snapshot.data!.where((e) => e.id == widget.tugasId).toList();
        if (cocok.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Tugas')),
            body: const Center(child: Text('Tugas ini sudah dihapus.')),
          );
        }
        final t = cocok.first;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Detail Tugas'),
            actions: [
              if (_dosen) ...[
                IconButton(
                  icon: const Icon(Icons.edit),
                  tooltip: 'Ubah',
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AssignmentFormScreen(
                          classId: widget.kelas.id, tugas: t),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Hapus',
                  onPressed: _hapus,
                ),
              ],
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(t.judul,
                  style: tema.textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text('${widget.kelas.nama} \u2022 ${widget.kelas.mataKuliah}'),
              Text('Dosen: ${widget.kelas.dosenNama}'),
              const SizedBox(height: 16),
              Card(
                color: t.lewat
                    ? tema.colorScheme.errorContainer
                    : tema.colorScheme.primaryContainer,
                child: ListTile(
                  leading: Icon(t.lewat ? Icons.warning_amber : Icons.event),
                  title: Text(
                      '${formatTanggal(t.deadline)}, ${formatJam(t.deadline)}'),
                  subtitle: Text(sisaWaktu(t.deadline)),
                ),
              ),
              const SizedBox(height: 16),
              Text('Deskripsi',
                  style: tema.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(t.deskripsi.isEmpty
                  ? 'Tidak ada deskripsi.'
                  : t.deskripsi),
              const SizedBox(height: 24),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child: Text(
                        'Pengumpulan dan penilaian akan hadir di tahap berikutnya.'),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}