class UserModel {
  final String uid;
  final String nama;
  final String email;
  final String role; // 'mahasiswa' atau 'dosen'

  UserModel({
    required this.uid,
    required this.nama,
    required this.email,
    this.role = 'mahasiswa',
  });

  bool get isDosen => role == 'dosen';

  Map<String, dynamic> toMap() => {
        'nama': nama,
        'email': email,
        'role': role,
      };

  factory UserModel.fromMap(String uid, Map<String, dynamic> map) {
    return UserModel(
      uid: uid,
      nama: map['nama'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'mahasiswa',
    );
  }
}