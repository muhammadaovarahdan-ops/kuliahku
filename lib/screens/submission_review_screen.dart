import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/submission_model.dart';
import '../providers/submission_provider.dart';
import '../utils/format_util.dart';
import '../widgets/submission_content.dart';

class SubmissionReviewScreen extends StatefulWidget {
  final String classId;
  final String assignmentId;
  final String judulTugas;
  final DateTime deadline;
  final SubmissionModel sub;
  const SubmissionReviewScreen({
    super.key,
    required this.classId,
    required this.assignmentId,
    required this.judulTugas,
    required this.deadline,
    required this.sub,
  });

  @override
  State<SubmissionReviewScreen> createState() => _SubmissionReviewScreenState();
}

class _SubmissionReviewScreenState extends State<SubmissionReviewScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nilaiC;
  late final TextEditingController _komentarC;

  @override
  void initState() {
    super.initState();
    _nilaiC = TextEditingController(text: widget.sub.nilai?.toString() ?? '');
    _komentarC = TextEditingController(text: widget.sub.komentar);
  }

  @override
  void dispose() {
    _nilaiC.dispose();
    _komentarC.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await context.read<SubmissionProvider>().beriNilai(
          classId: widget.classId,
          assignmentId: widget.assignmentId,
          studentId: widget.sub.studentId,
          nilai: int.parse(_nilaiC.text.trim()),
          komentar: _komentarC.text.trim(),
        );
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nilai tersimpan')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan nilai. Coba lagi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final saving = context.watch<SubmissionProvider>().saving;
    final tema = Theme.of(context);
    final waktu = widget.sub.waktu;
    final terlambat = waktu != null && waktu.isAfter(widget.deadline);
    return Scaffold(
      appBar: AppBar(title: const Text('Periksa Jawaban')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(widget.sub.nama,
                style: tema.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            Text(widget.judulTugas),
            const SizedBox(height: 4),
            Text(
              waktu == null
                  ? 'Baru saja dikumpulkan'
                  : 'Dikumpulkan ${formatTanggal(waktu)}, ${formatJam(waktu)}'
                      '${terlambat ? ' (terlambat)' : ''}',
              style: TextStyle(
                  color: terlambat ? tema.colorScheme.error : null),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SubmissionContent(sub: widget.sub),
              ),
            ),
            const SizedBox(height: 16),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nilaiC,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Nilai (0-100)',
                      prefixIcon: Icon(Icons.grade),
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) {
                      final n = int.tryParse(v?.trim() ?? '');
                      if (n == null) return 'Nilai harus berupa angka';
                      if (n < 0 || n > 100) return 'Nilai antara 0 sampai 100';
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _komentarC,
                    maxLines: 3,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(
                      labelText: 'Komentar (opsional)',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      onPressed: saving ? null : _simpan,
                      child: saving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Simpan Nilai'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}