import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/assignment_model.dart';
import '../providers/assignment_provider.dart';
import '../utils/format_util.dart';

class AssignmentFormScreen extends StatefulWidget {
  final String classId;
  final AssignmentModel? tugas;
  const AssignmentFormScreen({super.key, required this.classId, this.tugas});

  @override
  State<AssignmentFormScreen> createState() => _AssignmentFormScreenState();
}

class _AssignmentFormScreenState extends State<AssignmentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judulC;
  late final TextEditingController _deskC;
  DateTime? _tanggal;
  TimeOfDay? _jam;

  bool get _isEdit => widget.tugas != null;

  @override
  void initState() {
    super.initState();
    final t = widget.tugas;
    _judulC = TextEditingController(text: t?.judul ?? '');
    _deskC = TextEditingController(text: t?.deskripsi ?? '');
    if (t != null) {
      _tanggal = DateTime(t.deadline.year, t.deadline.month, t.deadline.day);
      _jam = TimeOfDay(hour: t.deadline.hour, minute: t.deadline.minute);
    }
  }

  @override
  void dispose() {
    _judulC.dispose();
    _deskC.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal ?? DateTime.now(),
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
      _pesan('Tanggal dan jam tenggat wajib diisi');
      return;
    }
    final provider = context.read<AssignmentProvider>();
    final tugas = AssignmentModel(
      id: widget.tugas?.id ?? '',
      classId: widget.classId,
      judul: _judulC.text.trim(),
      deskripsi: _deskC.text.trim(),
      deadline: DateTime(_tanggal!.year, _tanggal!.month, _tanggal!.day,
          _jam!.hour, _jam!.minute),
      dibuat: widget.tugas?.dibuat,
    );
    final ok =
        await provider.simpan(widget.classId, tugas, isEdit: _isEdit);
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(_isEdit ? 'Tugas diperbarui' : 'Tugas dibuat')),
      );
    } else {
      _pesan('Gagal menyimpan. Coba lagi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.watch<AssignmentProvider>().saving;
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Ubah Tugas' : 'Buat Tugas')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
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
                TextFormField(
                  controller: _deskC,
                  maxLines: 5,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Deskripsi dan petunjuk pengerjaan',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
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
                            ? 'Tanggal tenggat'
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
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_isEdit ? 'Simpan Perubahan' : 'Buat Tugas'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}