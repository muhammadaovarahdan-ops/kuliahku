import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/assignment_model.dart';
import '../models/submission_model.dart';
import '../providers/auth_provider.dart';
import '../providers/submission_provider.dart';
import '../services/photo_service.dart';
import '../utils/format_util.dart';

class SubmissionFormScreen extends StatefulWidget {
  final String classId;
  final AssignmentModel tugas;
  final SubmissionModel? lama;
  const SubmissionFormScreen({
    super.key,
    required this.classId,
    required this.tugas,
    this.lama,
  });

  @override
  State<SubmissionFormScreen> createState() => _SubmissionFormScreenState();
}

class _SubmissionFormScreenState extends State<SubmissionFormScreen> {
  static const _batasFoto = 3;
  static const _batasUkuran = 750000; // total karakter base64

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _teksC;
  late final TextEditingController _tautanC;
  late final List<String> _foto;

  bool get _ubah => widget.lama != null;
  int get _ukuran => _foto.fold(0, (a, b) => a + b.length);

  @override
  void initState() {
    super.initState();
    _teksC = TextEditingController(text: widget.lama?.teks ?? '');
    _tautanC = TextEditingController(text: widget.lama?.tautan ?? '');
    _foto = List<String>.from(widget.lama?.foto ?? []);
  }

  @override
  void dispose() {
    _teksC.dispose();
    _tautanC.dispose();
    super.dispose();
  }

  void _pesan(String teks) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
  }

  Future<void> _tambahFoto() async {
    if (_foto.length >= _batasFoto) {
      _pesan('Maksimal $_batasFoto foto');
      return;
    }
    final sumber = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Kamera'),
              onTap: () => Navigator.pop(ctx, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galeri'),
              onTap: () => Navigator.pop(ctx, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (sumber == null) return;
    final b64 = await PhotoService.ambilBase64(sumber);
    if (b64 == null || !mounted) return;
    setState(() => _foto.add(b64));
  }

  Future<void> _kirim() async {
    if (!_formKey.currentState!.validate()) return;
    final teks = _teksC.text.trim();
    final tautan = _tautanC.text.trim();
    if (teks.isEmpty && tautan.isEmpty && _foto.isEmpty) {
      _pesan('Isi catatan, tautan, atau foto terlebih dahulu');
      return;
    }
    if (_ukuran > _batasUkuran) {
      _pesan('Ukuran foto terlalu besar. Kurangi jumlah foto.');
      return;
    }
    final nama = context.read<AuthProvider>().userData?.nama ?? '';
    final ok = await context.read<SubmissionProvider>().kumpulkan(
          classId: widget.classId,
          assignmentId: widget.tugas.id,
          nama: nama,
          teks: teks,
          tautan: tautan,
          foto: _foto,
        );
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(_ubah
                ? 'Pengumpulan diperbarui'
                : 'Tugas berhasil dikumpulkan')),
      );
    } else {
      _pesan('Gagal mengumpulkan. Periksa koneksi lalu coba lagi.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.watch<SubmissionProvider>().saving;
    final tema = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
          title: Text(_ubah ? 'Ubah Pengumpulan' : 'Kumpulkan Tugas')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.tugas.judul,
                    style: tema.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('Tenggat: ${formatTanggal(widget.tugas.deadline)}, '
                    '${formatJam(widget.tugas.deadline)}'),
                if (widget.tugas.lewat) ...[
                  const SizedBox(height: 12),
                  Card(
                    color: tema.colorScheme.errorContainer,
                    child: const Padding(
                      padding: EdgeInsets.all(12),
                      child: Text(
                          'Tenggat sudah lewat. Pengumpulan akan ditandai terlambat.'),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                TextFormField(
                  controller: _teksC,
                  maxLines: 5,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Catatan atau jawaban (opsional)',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _tautanC,
                  keyboardType: TextInputType.url,
                  decoration: const InputDecoration(
                    labelText: 'Tautan file (opsional)',
                    hintText: 'Tempel tautan Google Drive di sini',
                    prefixIcon: Icon(Icons.link),
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) {
                    final t = v?.trim() ?? '';
                    if (t.isEmpty) return null;
                    if (t.contains(' ') || !t.contains('.')) {
                      return 'Tautan tidak valid';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                const Text(
                  'Untuk file Word atau PDF, unggah ke Google Drive, atur akses '
                  '"siapa saja yang memiliki tautan", lalu tempel tautannya.',
                  style: TextStyle(fontSize: 12),
                ),
                const SizedBox(height: 20),
                Text('Foto jawaban (maksimal $_batasFoto)',
                    style: tema.textTheme.labelLarge),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (var i = 0; i < _foto.length; i++)
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.memory(
                              base64Decode(_foto[i]),
                              width: 96,
                              height: 96,
                              fit: BoxFit.cover,
                              cacheWidth: 288,
                            ),
                          ),
                          Positioned(
                            top: 0,
                            right: 0,
                            child: InkWell(
                              onTap: () => setState(() => _foto.removeAt(i)),
                              child: const CircleAvatar(
                                radius: 12,
                                backgroundColor: Colors.black54,
                                child: Icon(Icons.close,
                                    size: 14, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    if (_foto.length < _batasFoto)
                      InkWell(
                        onTap: _tambahFoto,
                        child: Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            border: Border.all(color: tema.colorScheme.outline),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.add_a_photo),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: FilledButton(
                    onPressed: saving ? null : _kirim,
                    child: saving
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_ubah ? 'Simpan Perubahan' : 'Kumpulkan'),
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