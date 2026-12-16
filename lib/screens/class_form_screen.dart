import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/class_provider.dart';

class ClassFormScreen extends StatefulWidget {
  const ClassFormScreen({super.key});

  @override
  State<ClassFormScreen> createState() => _ClassFormScreenState();
}

class _ClassFormScreenState extends State<ClassFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaC = TextEditingController();
  final _matkulC = TextEditingController();

  @override
  void dispose() {
    _namaC.dispose();
    _matkulC.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final dosenNama = context.read<AuthProvider>().userData?.nama ?? '';
    final kelas = await context.read<ClassProvider>().buat(
          nama: _namaC.text.trim(),
          mataKuliah: _matkulC.text.trim(),
          dosenNama: dosenNama,
        );
    if (!mounted) return;
    if (kelas != null) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Kelas dibuat. Kode gabung: ${kelas.kodeGabung}')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membuat kelas. Coba lagi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.watch<ClassProvider>().saving;
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Kelas')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _namaC,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Nama kelas',
                    hintText: 'Contoh: SI 5B',
                    prefixIcon: Icon(Icons.groups),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Nama kelas wajib diisi'
                      : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _matkulC,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Mata kuliah',
                    hintText: 'Contoh: Pemrograman Mobile',
                    prefixIcon: Icon(Icons.menu_book),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Mata kuliah wajib diisi'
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
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Buat Kelas'),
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