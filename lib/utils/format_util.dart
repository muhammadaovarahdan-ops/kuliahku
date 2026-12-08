const _bulan = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];
const _hari = [
  'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu',
];

String _dua(int n) => n.toString().padLeft(2, '0');

String formatTanggal(DateTime d) =>
    '${_hari[d.weekday - 1]}, ${d.day} ${_bulan[d.month - 1]} ${d.year}';

String formatJam(DateTime d) => '${_dua(d.hour)}:${_dua(d.minute)}';

/// Teks sisa waktu menuju deadline, misalnya "3 hari lagi".
String sisaWaktu(DateTime deadline) {
  final diff = deadline.difference(DateTime.now());
  if (diff.isNegative) return 'Lewat deadline';
  if (diff.inDays >= 1) return '${diff.inDays} hari lagi';
  if (diff.inHours >= 1) return '${diff.inHours} jam lagi';
  return '${diff.inMinutes} menit lagi';
}