const daftarHari = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];

class ScheduleModel {
  final String id;
  final String courseId;
  final String hari;
  final String jamMulai; // format "HH:mm"
  final String jamSelesai; // format "HH:mm"
  final String ruang;

  ScheduleModel({
    this.id = '',
    required this.courseId,
    required this.hari,
    required this.jamMulai,
    required this.jamSelesai,
    required this.ruang,
  });

  Map<String, dynamic> toMap() => {
        'courseId': courseId,
        'hari': hari,
        'jamMulai': jamMulai,
        'jamSelesai': jamSelesai,
        'ruang': ruang,
      };

  factory ScheduleModel.fromMap(String id, Map<String, dynamic> map) {
    return ScheduleModel(
      id: id,
      courseId: map['courseId'] ?? '',
      hari: map['hari'] ?? 'Senin',
      jamMulai: map['jamMulai'] ?? '00:00',
      jamSelesai: map['jamSelesai'] ?? '00:00',
      ruang: map['ruang'] ?? '',
    );
  }
}