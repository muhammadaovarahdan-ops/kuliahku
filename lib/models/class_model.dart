class ClassModel {
  final String id;
  final String nama;
  final String mataKuliah;
  final String kodeGabung;
  final String dosenUid;
  final String dosenNama;
  final List<String> anggota;
  final Map<String, String> anggotaNama;

  ClassModel({
    this.id = '',
    required this.nama,
    required this.mataKuliah,
    required this.kodeGabung,
    required this.dosenUid,
    required this.dosenNama,
    this.anggota = const [],
    this.anggotaNama = const {},
  });

  Map<String, dynamic> toMap() => {
        'nama': nama,
        'mataKuliah': mataKuliah,
        'kodeGabung': kodeGabung,
        'dosenUid': dosenUid,
        'dosenNama': dosenNama,
        'anggota': anggota,
        'anggotaNama': anggotaNama,
      };

  factory ClassModel.fromMap(String id, Map<String, dynamic> map) {
    return ClassModel(
      id: id,
      nama: map['nama'] ?? '',
      mataKuliah: map['mataKuliah'] ?? '',
      kodeGabung: map['kodeGabung'] ?? '',
      dosenUid: map['dosenUid'] ?? '',
      dosenNama: map['dosenNama'] ?? '',
      anggota: List<String>.from(map['anggota'] ?? []),
      anggotaNama: Map<String, String>.from(map['anggotaNama'] ?? {}),
    );
  }
}