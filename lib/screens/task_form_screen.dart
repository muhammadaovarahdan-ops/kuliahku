import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/course_model.dart';
import '../models/task_model.dart';
import '../providers/course_provider.dart';
import '../providers/task_provider.dart';
import '../utils/format_util.dart';

class TaskFormScreen extends StatefulWidget {
  final TaskModel? task;
  const TaskFormScreen({super.key, this.task});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judulC;
  late final TextEditingController _catatanC;
  late final Stream<List<CourseModel>> _courseStream;

  String? _courseId;
  DateTime? _tanggal;
  TimeOfDay? _jam;
  String _prioritas = 'Sedang';

  bool get _isEdit => widget.task != null;

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    _judulC = TextEditingController(text: t?.judul ?? '');
    _catatanC = TextEditingController(text: t?.catatan ?? '');
    _courseStream = context.read<CourseProvider>().streamCourses();
    if (t != null) {
      _courseId = t.courseId;
      _tanggal = DateTime(t.deadline.year, t.deadline.month, t.deadline.day);
      _jam = TimeOfDay(hour: t.deadline.hour, minute: t.deadline.minute);
      _prioritas = t.prioritas;
    }
  }

  @override
  void dispose() {
    _judulC.dispose();
    _catatanC.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final now = DateTime.now();
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal ?? now,
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
    );
    if (hasil != null) setState(() => _tanggal = hasil);
  }

  Future<void> _pilihJam() async {
    final hasil = await showTimePicker(
      context: context,
      initialTime: _jam ?? const TimeOfDay(hour: 23, minute: 59),
    );
    if (hasil != null) setState(() => _jam = hasil);
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_tanggal == null || _jam == null) {
      _pesan('Tanggal dan jam deadline wajib diisi');
      return;
    }
    final provider = context.read<TaskProvider>();
    final tugas = TaskModel(
      id: widget.task?.id ?? '',
      judul: _judulC.text.trim(),
      courseId: _courseId!,
      deadline: DateTime(_tanggal!.year, _tanggal!.month, _tanggal!.day,
          _jam!.hour, _jam!.minute),
      prioritas: _prioritas,
      selesai: widget.task?.selesai ?? false,
      catatan: _catatanC.text.trim(),
      fotoPath: widget.task?.fotoPath ?? '',
    );
    final ok = await provider.save(tugas, isEdit: _isEdit);
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(_isEdit ? 'Tugas diperbarui' : 'Tugas ditambahkan')),
      );
    } else {
      _pesan('Gagal menyimpan. Coba lagi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.watch<TaskProvider>().saving;
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Tugas' : 'Tambah Tugas')),
      body: SafeArea(
        child: StreamBuilder<List<CourseModel>>(
          stream: _courseStream,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final courses = snapshot.data!;
            if (courses.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text(
                    'Belum ada mata kuliah.\nTambahkan mata kuliah dulu di tab Matkul.',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _judulC,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Judul tugas',
                        prefixIcon: Icon(Icons.edit_note),
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Judul wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: courses.any((c) => c.id == _courseId)
                          ? _courseId
                          : null,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Mata kuliah',
                        prefixIcon: Icon(Icons.menu_book),
                        border: OutlineInputBorder(),
                      ),
                      items: courses
                          .map((c) => DropdownMenuItem(
                                value: c.id,
                                child: Text('${c.kode} - ${c.nama}',
                                    overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _courseId = v),
                      validator: (v) => v == null ? 'Pilih mata kuliah' : null,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: OutlinedButton.icon(
                            onPressed: _pilihTanggal,
                            icon: const Icon(Icons.event),
                            label: Text(_tanggal == null
                                ? 'Tanggal'
                                : '${_tanggal!.day}/${_tanggal!.month}/${_tanggal!.year}'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: OutlinedButton.icon(
                            onPressed: _pilihJam,
                            icon: const Icon(Icons.access_time),
                            label: Text(_jam == null
                                ? 'Jam'
                                : formatJam(DateTime(
                                    2000, 1, 1, _jam!.hour, _jam!.minute))),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text('Prioritas',
                        style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: SegmentedButton<String>(
                        segments: daftarPrioritas
                            .map((p) =>
                                ButtonSegment(value: p, label: Text(p)))
                            .toList(),
                        selected: {_prioritas},
                        onSelectionChanged: (s) =>
                            setState(() => _prioritas = s.first),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _catatanC,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Catatan (opsional)',
                        alignLabelWithHint: true,
                        prefixIcon: Padding(
                          padding: EdgeInsets.only(bottom: 56),
                          child: Icon(Icons.notes),
                        ),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: FilledButton(
                        onPressed: saving ? null : _submit,
                        child: saving
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(_isEdit ? 'Simpan Perubahan' : 'Simpan'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}