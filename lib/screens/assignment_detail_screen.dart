import 'package:flutter/material.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';
import '../models/assignment_model.dart';
import '../models/class_model.dart';
import '../models/submission_model.dart';
import '../providers/assignment_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/class_provider.dart';
import '../providers/submission_provider.dart';
import '../services/pdf_service.dart';
import '../utils/format_util.dart';
import '../widgets/submission_content.dart';
import 'assignment_form_screen.dart';
import 'submission_form_screen.dart';
import 'submission_review_screen.dart';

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
  late final bool _dosen;
  late final Stream<List<AssignmentModel>> _tugasStream;
  late final Stream<ClassModel?> _kelasStream;
  Stream<List<SubmissionModel>>? _semuaStream;
  Stream<SubmissionModel?>? _sayaStream;

  @override
  void initState() {
    super.initState();
    _dosen = context.read<AuthProvider>().isDosen;
    _tugasStream =
        context.read<AssignmentProvider>().streamKelas(widget.kelas.id);
    _kelasStream = context.read<ClassProvider>().streamById(widget.kelas.id);
    final sub = context.read<SubmissionProvider>();
    if (_dosen) {
      _semuaStream = sub.streamSemua(widget.kelas.id, widget.tugasId);
    } else {
      _sayaStream = sub.streamSaya(widget.kelas.id, widget.tugasId);
    }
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

  Future<void> _exportPdf(
    AssignmentModel t,
    ClassModel k,
    List<MapEntry<String, String>> anggota,
    Map<String, SubmissionModel> peta,
  ) async {
    final baris = anggota.map((e) {
      final s = peta[e.key];
      if (s == null) {
        return RekapBaris(
            nama: e.value, status: 'Belum mengumpulkan', waktu: '-');
      }
      final w = s.waktu;
      final terlambat = w != null && w.isAfter(t.deadline);
      return RekapBaris(
        nama: e.value,
        status: terlambat ? 'Terlambat' : 'Tepat waktu',
        waktu: w == null ? '-' : '${formatTanggal(w)}, ${formatJam(w)}',
        nilai: s.nilai,
      );
    }).toList();
    try {
      final bytes = await PdfService.rekapNilai(
        kelas: k.nama,
        mataKuliah: k.mataKuliah,
        dosen: k.dosenNama,
        judulTugas: t.judul,
        deadline: t.deadline,
        baris: baris,
      );
      await Printing.layoutPdf(
        onLayout: (_) async => bytes,
        name: 'Rekap_${k.nama}_${t.judul}',
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membuat PDF')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    return StreamBuilder<List<AssignmentModel>>(
      stream: _tugasStream,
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
              if (_dosen) _bagianDosen(t) else _bagianMahasiswa(t),
            ],
          ),
        );
      },
    );
  }

  // ---------------- dosen ----------------
  Widget _bagianDosen(AssignmentModel t) {
    final tema = Theme.of(context);
    return StreamBuilder<ClassModel?>(
      stream: _kelasStream,
      initialData: widget.kelas,
      builder: (context, kSnap) {
        final k = kSnap.data ?? widget.kelas;
        return StreamBuilder<List<SubmissionModel>>(
          stream: _semuaStream,
          builder: (context, sSnap) {
            if (sSnap.hasError) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(child: Text('Gagal memuat pengumpulan.')),
                ),
              );
            }
            if (!sSnap.hasData) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final peta = {for (final s in sSnap.data!) s.studentId: s};
            final anggota = k.anggotaNama.entries.toList()
              ..sort((a, b) =>
                  a.value.toLowerCase().compareTo(b.value.toLowerCase()));
            final terkumpul =
                anggota.where((e) => peta.containsKey(e.key)).length;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Pengumpulan ($terkumpul/${anggota.length})',
                    style: tema.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: anggota.isEmpty ? 0 : terkumpul / anggota.length,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.tonalIcon(
                    onPressed: () => _exportPdf(t, k, anggota, peta),
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text('Export rekap nilai (PDF)'),
                  ),
                ),
                const SizedBox(height: 8),
                if (anggota.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Center(
                          child: Text('Belum ada mahasiswa di kelas ini.')),
                    ),
                  )
                else
                  for (final e in anggota) _barisMahasiswa(t, k, e, peta[e.key]),
              ],
            );
          },
        );
      },
    );
  }

  Widget _barisMahasiswa(AssignmentModel t, ClassModel k,
      MapEntry<String, String> e, SubmissionModel? s) {
    final tema = Theme.of(context);
    String sub;
    Widget? trailing;
    if (s == null) {
      sub = 'Belum mengumpulkan';
      trailing = const Chip(
        label: Text('Belum'),
        visualDensity: VisualDensity.compact,
      );
    } else {
      final w = s.waktu;
      final terlambat = w != null && w.isAfter(t.deadline);
      sub = w == null
          ? 'Baru saja dikumpulkan'
          : 'Dikumpulkan ${formatTanggal(w)}, ${formatJam(w)}'
              '${terlambat ? ' (terlambat)' : ''}';
      trailing = Chip(
        label: Text(s.dinilai ? 'Nilai ${s.nilai}' : 'Perlu dinilai'),
        visualDensity: VisualDensity.compact,
        backgroundColor: s.dinilai
            ? tema.colorScheme.tertiaryContainer
            : tema.colorScheme.primaryContainer,
        side: BorderSide.none,
      );
    }
    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.person)),
        title: Text(e.value),
        subtitle: Text(sub),
        trailing: trailing,
        onTap: () {
          if (s == null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('${e.value} belum mengumpulkan')),
            );
            return;
          }
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SubmissionReviewScreen(
                classId: k.id,
                assignmentId: t.id,
                judulTugas: t.judul,
                deadline: t.deadline,
                sub: s,
              ),
            ),
          );
        },
      ),
    );
  }

  // ---------------- mahasiswa ----------------
  Widget _bagianMahasiswa(AssignmentModel t) {
    final tema = Theme.of(context);
    return StreamBuilder<SubmissionModel?>(
      stream: _sayaStream,
      builder: (context, snap) {
        if (snap.hasError) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Center(child: Text('Gagal memuat status pengumpulan.')),
            ),
          );
        }
        if (snap.connectionState == ConnectionState.waiting &&
            !snap.hasData) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final s = snap.data;
        if (s == null) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Icon(Icons.upload_file,
                      size: 40, color: tema.colorScheme.primary),
                  const SizedBox(height: 8),
                  Text(
                    t.lewat
                        ? 'Tenggat sudah lewat, tetapi kamu masih bisa mengumpulkan (ditandai terlambat).'
                        : 'Kamu belum mengumpulkan tugas ini.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton.icon(
                      onPressed: () => _bukaFormKumpul(t, null),
                      icon: const Icon(Icons.upload),
                      label: const Text('Kumpulkan tugas'),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        final w = s.waktu;
        final terlambat = w != null && w.isAfter(t.deadline);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pengumpulanmu',
                style: tema.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Card(
              color: tema.colorScheme.primaryContainer,
              child: ListTile(
                leading: const Icon(Icons.check_circle),
                title: Text(terlambat
                    ? 'Dikumpulkan (terlambat)'
                    : 'Sudah dikumpulkan'),
                subtitle: Text(w == null
                    ? 'Baru saja'
                    : '${formatTanggal(w)}, ${formatJam(w)}'),
              ),
            ),
            if (s.dinilai)
              Card(
                color: tema.colorScheme.tertiaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Nilai: ${s.nilai}',
                          style: tema.textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold)),
                      if (s.komentar.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        const Text('Komentar dosen:'),
                        Text(s.komentar),
                      ],
                    ],
                  ),
                ),
              ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SubmissionContent(sub: s),
              ),
            ),
            const SizedBox(height: 8),
            if (s.dinilai)
              const Text('Tugas sudah dinilai sehingga tidak dapat diubah.',
                  style: TextStyle(fontSize: 12))
            else
              OutlinedButton.icon(
                onPressed: () => _bukaFormKumpul(t, s),
                icon: const Icon(Icons.edit),
                label: const Text('Ubah pengumpulan'),
              ),
          ],
        );
      },
    );
  }

  void _bukaFormKumpul(AssignmentModel t, SubmissionModel? lama) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SubmissionFormScreen(
          classId: widget.kelas.id,
          tugas: t,
          lama: lama,
        ),
      ),
    );
  }
}