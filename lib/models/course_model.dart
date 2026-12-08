class CourseModel {
  final String id;
  final String kode;
  final String nama;
  final String dosen;
  final int sks;

  CourseModel({
    this.id = '',
    required this.kode,
    required this.nama,
    required this.dosen,
    required this.sks,
  });

  Map<String, dynamic> toMap() => {
        'kode': kode,
        'nama': nama,
        'dosen': dosen,
        'sks': sks,
      };

  factory CourseModel.fromMap(String id, Map<String, dynamic> map) {
    return CourseModel(
      id: id,
      kode: map['kode'] ?? '',
      nama: map['nama'] ?? '',
      dosen: map['dosen'] ?? '',
      sks: (map['sks'] ?? 0) as int,
    );
  }
}