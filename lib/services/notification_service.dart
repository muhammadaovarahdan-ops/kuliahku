import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../utils/format_util.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const NotificationDetails _detail = NotificationDetails(
    android: AndroidNotificationDetails(
      'pengingat_tugas',
      'Pengingat tenggat tugas',
      channelDescription: 'Pengingat 24 jam sebelum tenggat tugas',
      importance: Importance.high,
      priority: Priority.high,
    ),
  );

  Future<void> init() async {
    try {
      tzdata.initializeTimeZones();
      // Zona waktu WIB (Jambi)
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

      const settings = InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      );
      await _plugin.initialize(settings: settings);

      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await android?.requestNotificationsPermission();
    } catch (_) {
      // Kegagalan notifikasi tidak boleh membuat aplikasi berhenti.
    }
  }

  /// ID notifikasi (int) dibuat dari ID dokumen Firestore (String).
  int _idFor(String taskId) {
    var h = 0;
    for (final c in taskId.codeUnits) {
      h = (h * 31 + c) & 0x7fffffff;
    }
    return h;
  }

  /// Jadwalkan pengingat H-1 (24 jam sebelum tenggat).
  Future<void> scheduleTask({
    required String taskId,
    required String judul,
    required DateTime deadline,
  }) async {
    try {
      await cancelTask(taskId);
      final waktu = deadline.subtract(const Duration(hours: 24));
      if (!waktu.isAfter(DateTime.now())) return; // sudah lewat, lewati

      await _plugin.zonedSchedule(
        id: _idFor(taskId),
        title: 'Pengingat tugas',
        body: '"$judul" jatuh tempo dalam 24 jam '
            '(${formatTanggal(deadline)}, ${formatJam(deadline)})',
        scheduledDate: tz.TZDateTime.from(waktu, tz.local),
        notificationDetails: _detail,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (_) {}
  }

  Future<void> cancelTask(String taskId) async {
    try {
      await _plugin.cancel(id: _idFor(taskId));
    } catch (_) {}
  }

  /// Hanya untuk uji: tampilkan notifikasi sekarang juga.
  Future<void> showTest() async {
    try {
      await _plugin.show(
        id: 999999,
        title: 'Uji notifikasi KuliahKu',
        body: 'Kalau kamu membaca ini, notifikasi berfungsi.',
        notificationDetails: _detail,
      );
    } catch (_) {}
  }
}