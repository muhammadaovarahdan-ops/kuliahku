import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/assignment_provider.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (yes == true && context.mounted) {
      context.read<AssignmentProvider>().reset();
      await context.read<AuthProvider>().logout();
      if (context.mounted) {
        Navigator.of(context).popUntil((r) => r.isFirst);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().userData;
    final theme = context.watch<ThemeProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          const Center(
              child: CircleAvatar(
                  radius: 40, child: Icon(Icons.person, size: 40))),
          const SizedBox(height: 16),
          Center(
            child: Text(user?.nama ?? '...',
                style: Theme.of(context).textTheme.titleLarge),
          ),
          Center(child: Text(user?.email ?? '')),
          const SizedBox(height: 8),
          Center(
            child: Chip(
              avatar: Icon(
                  (user?.isDosen ?? false) ? Icons.person_pin : Icons.school,
                  size: 18),
              label: Text((user?.isDosen ?? false) ? 'Dosen' : 'Mahasiswa'),
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: SwitchListTile(
              secondary:
                  Icon(theme.isDark ? Icons.dark_mode : Icons.light_mode),
              title: const Text('Mode gelap'),
              value: theme.isDark,
              onChanged: (v) => context.read<ThemeProvider>().setDark(v),
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
            label: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}