import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/course_model.dart';
import '../models/schedule_model.dart';
import '../providers/course_provider.dart';
import '../providers/schedule_provider.dart';

class ScheduleFormScreen extends StatefulWidget {
  final ScheduleModel? schedule;
  const ScheduleFormScreen({super.key, this.schedule});

  @override
  State<ScheduleFormScreen> createState() => _ScheduleFormScreenState();
}

class _ScheduleFormScreenState extends State<ScheduleFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _ruangC;
  late final Stream<List<CourseModel>> _courseStream;

  String? _courseId;
  String _hari = 'Senin';
  TimeOfDay? _mulai;
  TimeOfDay? _selesai;

  bool get _isEdit => widget.schedule != null;

  @override
  void initState() {
    super.initState();
    final s = widget.schedule;
    _ruangC = TextEditingController(text: s?.ruang ?? '');
    _courseStream = context.read<CourseProvider>().streamCourses();
    if (s != null) {
      _courseId = s.courseId;
      _hari = s.hari;
      _mulai = _parse(s.jamMulai);
      _selesai = _parse(s.jamSelesai);
    }
  }

  @override
  void dispose() {
    _ruangC.dispose();
    super.dispose();
  }

  TimeOfDay _parse(String t) {
    final p = t.split(':');
    return TimeOfDay(hour: int.parse(p[0]), minute: int.parse(p[1]));
  }

  String _fmt(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  int _menit(TimeOfDay t) => t.hour * 60 + t.minute;

  Future<void> _pilihJam(bool mulai) async {
    final hasil = await showTimePicker(
      context: context,
      initialTime:
          (mulai ? _mulai : _selesai) ?? const TimeOfDay(hour: 8, minute: 0),
    );
    if (hasil == null) return;
    setState(() {
      if (mulai) {
        _mulai = hasil;
      } else {
        _selesai = hasil;
      }
    });
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_mulai == null || _selesai == null) {
      _pesan('Jam mulai dan jam selesai wajib diisi');
      return;
    }
    if (_menit(_selesai!) <= _menit(_mulai!)) {
      _pesan('Jam selesai harus setelah jam mulai');
      return;
    }
    final provider = context.read<ScheduleProvider>();
    final jadwal = ScheduleModel(
      id: widget.schedule?.id ?? '',
      courseId: _courseId!,
      hari: _hari,
      jamMulai: _fmt(_mulai!),
      jamSelesai: _fmt(_selesai!),
      ruang: _ruangC.text.trim(),
    );
    final ok = await provider.save(jadwal, isEdit: _isEdit);
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text(_isEdit ? 'Jadwal diperbarui' : 'Jadwal ditambahkan')),
      );
    } else {
      _pesan('Gagal menyimpan. Coba lagi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.watch<ScheduleProvider>().saving;
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Jadwal' : 'Tambah Jadwal'),
      ),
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
                  children: [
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
                      validator: (v) =>
                          v == null ? 'Pilih mata kuliah' : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _hari,
                      decoration: const InputDecoration(
                        labelText: 'Hari',
                        prefixIcon: Icon(Icons.calendar_today),
                        border: OutlineInputBorder(),
                      ),
                      items: daftarHari
                          .map((h) =>
                              DropdownMenuItem(value: h, child: Text(h)))
                          .toList(),
                      onChanged: (v) => setState(() => _hari = v ?? 'Senin'),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _pilihJam(true),
                            icon: const Icon(Icons.access_time),
                            label: Text(_mulai == null
                                ? 'Jam mulai'
                                : _fmt(_mulai!)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _pilihJam(false),
                            icon: const Icon(Icons.access_time_filled),
                            label: Text(_selesai == null
                                ? 'Jam selesai'
                                : _fmt(_selesai!)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _ruangC,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        labelText: 'Ruang',
                        hintText: 'Contoh: R.201 atau Lab 1',
                        prefixIcon: Icon(Icons.meeting_room),
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Ruang wajib diisi'
                          : null,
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