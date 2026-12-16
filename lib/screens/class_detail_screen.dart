import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/class_model.dart';
import '../providers/auth_provider.dart';
import '../providers/class_provider.dart';

class ClassDetailScreen extends StatelessWidget {
  final ClassModel kelas;
  const ClassDetailScreen({super.key, required this.kelas});

  @override
  Widget build(BuildContext context) {
    final dosen = context.read<AuthProvider>().isDosen;
    return StreamBuilder<ClassModel?>(
      stream: context.read<ClassProvider>().streamById(kelas.id),
      initialData: kelas,
      builder: (context, snapshot) {
        final k = snapshot.data ?? kelas;
        final anggota = k.anggotaNama.values.toList()
          ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
        final tema = Theme.of(context);
        return Scaffold(
          appBar: AppBar(title: Text(k.nama)),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.menu_book)),
                  title: Text(k.mataKuliah),
                  subtitle: Text('Dosen: ${k.dosenNama}'),
                ),
              ),
              if (dosen)
                Card(
                  color: tema.colorScheme.primaryContainer,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Kode gabung'),
                              Text(
                                k.kodeGabung,
                                style: tema.textTheme.headlineMedium
                                    ?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 4),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.copy),
                          tooltip: 'Salin kode',
                          onPressed: () {
                            Clipboard.setData(
                                ClipboardData(text: k.kodeGabung));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Kode disalin')),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Text('Tugas kelas',
                  style: tema.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                      child: Text('Tugas kelas akan hadir di tahap berikutnya.')),
                ),
              ),
              const SizedBox(height: 16),
              Text('Anggota (${anggota.length})',
                  style: tema.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              if (anggota.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                        child: Text('Belum ada mahasiswa yang bergabung.')),
                  ),
                )
              else
                for (final nama in anggota)
                  Card(
                    child: ListTile(
                      leading: const CircleAvatar(child: Icon(Icons.person)),
                      title: Text(nama),
                    ),
                  ),
            ],
          ),
        );
      },
    );
  }
}