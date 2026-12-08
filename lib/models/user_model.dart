class UserModel {
  final String uid;
  final String nama;
  final String email;

  UserModel({
    required this.uid,
    required this.nama,
    required this.email,
  });

  Map<String, dynamic> toMap() => {
        'nama': nama,
        'email': email,
      };

  factory UserModel.fromMap(String uid, Map<String, dynamic> map) {
    return UserModel(
      uid: uid,
      nama: map['nama'] ?? '',
      email: map['email'] ?? '',
    );
  }
}