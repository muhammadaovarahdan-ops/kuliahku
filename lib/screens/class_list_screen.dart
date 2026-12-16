import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/class_model.dart';
import '../providers/auth_provider.dart';
import '../providers/class_provider.dart';
import 'class_detail_screen.dart';
import 'class_form_screen.dart';

class ClassListScreen extends StatefulWidget {
  const ClassListScreen({super.key});

  @override
  State<ClassListScreen> createState() => _ClassListScreenState();
}

class _ClassListScreenState extends State<ClassListScreen> {
  late final bool _dosen;
  late final Stream<List<ClassModel>> _stream;

  @override
  void initState() {
    super.initState();
    _dosen = context.read<AuthProvider>().isDosen;
    _stream = context.read<ClassProvider>().streamKelas(dosen: _dosen);
  }

  Future<void> _gabung() async {
    final kode = await showDialog<String>(
      context: context,
      builder: (_) => const _GabungDialog(),
    );
    if (kode == null || !mounted) return;
    final nama = context.read<AuthProvider>().userData?.nama ?? '';
    final galat = await context.read<ClassProvider>().gabung(kode, nama);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(galat ?? 'Berhasil bergabung ke kelas')),
    );
  }

  void _buka(ClassModel k) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ClassDetailScreen(kelas: k)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_dosen ? 'Kelas Saya' : 'Kelas')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _dosen
            ? () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const ClassFormScreen()))
            : _gabung,
        icon: Icon(_dosen ? Icons.add : Icons.login),
        label: Text(_dosen ? 'Buat kelas' : 'Gabung kelas'),
      ),
      body: StreamBuilder<List<ClassModel>>(
        stream: _stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Gagal memuat data.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snapshot.data!;
          if (list.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  _dosen
                      ? 'Belum ada kelas.\nKetuk Buat kelas, lalu bagikan kodenya ke mahasiswa.'
                      : 'Belum bergabung ke kelas.\nMinta kode kelas dari dosen, lalu ketuk Gabung kelas.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
            itemCount: list.length,
            itemBuilder: (context, i) {
              final k = list[i];
              return Card(
                child: ListTile(
                  onTap: () => _buka(k),
                  leading: const CircleAvatar(child: Icon(Icons.groups)),
                  title: Text(k.nama),
                  subtitle: Text(
                    _dosen
                        ? '${k.mataKuliah}\nKode: ${k.kodeGabung} \u2022 ${k.anggota.length} anggota'
                        : '${k.mataKuliah}\n${k.dosenNama}',
                  ),
                  isThreeLine: true,
                  trailing: const Icon(Icons.chevron_right),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _GabungDialog extends StatefulWidget {
  const _GabungDialog();

  @override
  State<_GabungDialog> createState() => _GabungDialogState();
}

class _GabungDialogState extends State<_GabungDialog> {
  final _c = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _kirim() {
    final kode = _c.text.trim().toUpperCase();
    if (kode.length != 6) {
      setState(() => _error = 'Kode terdiri dari 6 karakter');
      return;
    }
    Navigator.pop(context, kode);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Gabung kelas'),
      content: TextField(
        controller: _c,
        autofocus: true,
        maxLength: 6,
        textCapitalization: TextCapitalization.characters,
        decoration: InputDecoration(
          labelText: 'Kode kelas',
          hintText: 'Contoh: A7K2MX',
          errorText: _error,
          border: const OutlineInputBorder(),
        ),
        onSubmitted: (_) => _kirim(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(onPressed: _kirim, child: const Text('Gabung')),
      ],
    );
  }
}