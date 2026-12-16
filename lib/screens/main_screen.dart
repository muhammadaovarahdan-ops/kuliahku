import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/assignment_provider.dart';
import '../providers/auth_provider.dart';
import 'assignment_list_screen.dart';
import 'class_list_screen.dart';
import 'course_list_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'schedule_list_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!context.read<AuthProvider>().isDosen) {
        context.read<AssignmentProvider>().mulai();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final dosen = context.watch<AuthProvider>().isDosen;

    final pages = dosen
        ? const [ClassListScreen(), ProfileScreen()]
        : const [
            HomeScreen(),
            AssignmentListScreen(),
            ScheduleListScreen(),
            CourseListScreen(),
            ClassListScreen(),
          ];

    final tujuan = dosen
        ? const [
            NavigationDestination(icon: Icon(Icons.groups), label: 'Kelas'),
            NavigationDestination(icon: Icon(Icons.person), label: 'Profil'),
          ]
        : const [
            NavigationDestination(icon: Icon(Icons.home), label: 'Beranda'),
            NavigationDestination(icon: Icon(Icons.task_alt), label: 'Tugas'),
            NavigationDestination(
                icon: Icon(Icons.calendar_month), label: 'Jadwal'),
            NavigationDestination(
                icon: Icon(Icons.menu_book), label: 'Matkul'),
            NavigationDestination(icon: Icon(Icons.groups), label: 'Kelas'),
          ];

    final i = _index.clamp(0, pages.length - 1);
    return Scaffold(
      body: IndexedStack(index: i, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: i,
        onDestinationSelected: (v) => setState(() => _index = v),
        destinations: tujuan,
      ),
    );
  }
}