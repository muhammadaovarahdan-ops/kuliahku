import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/course_model.dart';
import '../providers/course_provider.dart';

class CourseFormScreen extends StatefulWidget {
  final CourseModel? course;
  const CourseFormScreen({super.key, this.course});

  @override
  State<CourseFormScreen> createState() => _CourseFormScreenState();
}

class _CourseFormScreenState extends State<CourseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _kodeC;
  late final TextEditingController _namaC;
  late final TextEditingController _dosenC;
  late final TextEditingController _sksC;

  bool get _isEdit => widget.course != null;

  @override
  void initState() {
    super.initState();
    final c = widget.course;
    _kodeC = TextEditingController(text: c?.kode ?? '');
    _namaC = TextEditingController(text: c?.nama ?? '');
    _dosenC = TextEditingController(text: c?.dosen ?? '');
    _sksC = TextEditingController(text: c != null ? c.sks.toString() : '');
  }

  @override
  void dispose() {
    _kodeC.dispose();
    _namaC.dispose();
    _dosenC.dispose();
    _sksC.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<CourseProvider>();
    final course = CourseModel(
      id: widget.course?.id ?? '',
      kode: _kodeC.text.trim().toUpperCase(),
      nama: _namaC.text.trim(),
      dosen: _dosenC.text.trim(),
      sks: int.parse(_sksC.text.trim()),
    );
    final ok = await provider.save(course, isEdit: _isEdit);
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(_isEdit
                ? 'Mata kuliah diperbarui'
                : 'Mata kuliah ditambahkan')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan. Coba lagi.')),
      );
    }
  }

  String? _wajib(String? v, String label) =>
      (v == null || v.trim().isEmpty) ? '$label wajib diisi' : null;

  @override
  Widget build(BuildContext context) {
    final saving = context.watch<CourseProvider>().saving;
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Mata Kuliah' : 'Tambah Mata Kuliah'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _kodeC,
                  textCapitalization: TextCapitalization.characters,
                  decoration: const InputDecoration(
                    labelText: 'Kode mata kuliah',
                    hintText: 'Contoh: SI301',
                    prefixIcon: Icon(Icons.tag),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => _wajib(v, 'Kode'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _namaC,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nama mata kuliah',
                    prefixIcon: Icon(Icons.menu_book),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => _wajib(v, 'Nama'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _dosenC,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Dosen pengampu',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => _wajib(v, 'Dosen'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _sksC,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'SKS',
                    prefixIcon: Icon(Icons.numbers),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) {
                    final n = int.tryParse(v?.trim() ?? '');
                    if (n == null) return 'SKS harus berupa angka';
                    if (n < 1 || n > 6) return 'SKS antara 1 sampai 6';
                    return null;
                  },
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
                        : Text(_isEdit ? 'Simpan Perubahan' : 'Simpan'),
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