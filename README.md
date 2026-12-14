# KuliahKu

Aplikasi mobile pengelola tugas dan jadwal kuliah untuk mahasiswa, dibangun dengan Flutter dan Firebase.

## Masalah yang Diselesaikan

Mahasiswa sering melewatkan tenggat tugas dan lupa jadwal kuliah karena informasinya tersebar. KuliahKu mengumpulkan mata kuliah, jadwal, dan tugas dalam satu aplikasi, lengkap dengan pengingat tenggat.

## Identitas

- Nama: Muhammad Aovar Ahdan
- NIM: 701240048
- Kelas: SI 5B
- Mata kuliah: Pemrograman Mobile (UAS)
- Dosen pengampu: Ahmad Nasukha, S.Hum., M.S.I

## Fitur

- Registrasi, login, dan logout (Firebase Authentication)
- CRUD mata kuliah, jadwal kuliah, dan tugas
- Dashboard: jadwal hari ini dan tugas mendekati tenggat
- Filter tugas (semua, belum selesai, selesai)
- Notifikasi pengingat H-1 sebelum tenggat
- Lampiran foto pada tugas (kamera dan galeri)
- Export rekap tugas ke PDF
- Mode gelap (pilihan tersimpan)
- Penghapusan berantai: menghapus mata kuliah ikut menghapus jadwal dan tugasnya

## Screenshot

| Login | Beranda | Mata Kuliah |
|---|---|---|
| ![Login](screenshots/01-login.png) | ![Beranda](screenshots/02-beranda.png) | ![Matkul](screenshots/03-matkul.png) |

| Jadwal | Tugas | Tugas dengan foto |
|---|---|---|
| ![Jadwal](screenshots/04-jadwal.png) | ![Tugas](screenshots/05-tugas.png) | ![Foto](screenshots/06-tugas-foto.png) |

| Mode gelap | Export PDF |
|---|---|
| ![Gelap](screenshots/07-mode-gelap.png) | ![PDF](screenshots/08-export-pdf.png) |

## Teknologi

- Flutter [ISI versi dari `flutter --version`], Dart 3, Material 3
- State management: Provider
- Backend: Firebase Authentication dan Cloud Firestore
- Paket: `firebase_core`, `firebase_auth`, `cloud_firestore`, `provider`, `flutter_local_notifications`, `timezone`, `shared_preferences`, `image_picker`, `path_provider`, `pdf`, `printing`

## Struktur Folder

```
lib/
  models/      model data (user, course, schedule, task)
  providers/   state management (auth, course, schedule, task, theme)
  services/    akses Firestore, notifikasi, foto, PDF
  screens/     halaman aplikasi
  utils/       fungsi format tanggal dan waktu
```

## Cara Menjalankan

1. Pastikan Flutter terpasang, lalu jalankan `flutter pub get`.
2. Buat project Firebase, aktifkan Authentication (Email/Password) dan Cloud Firestore.
3. Jalankan `flutterfire configure` agar `lib/firebase_options.dart` terbentuk sesuai project-mu.
4. Terapkan Firestore Security Rules:
   ```
   match /users/{userId}/{document=**} {
     allow read, write: if request.auth != null && request.auth.uid == userId;
   }
   ```
5. Hubungkan HP Android, lalu `flutter run`.

## Keamanan

`firebase_options.dart` berisi konfigurasi klien Firebase (bukan kunci rahasia server). Data dilindungi Firestore Security Rules sehingga setiap pengguna hanya dapat mengakses datanya sendiri.

## Unduh APK dan Video

- APK: https://github.com/muhammadaovarahdan-ops/uas-mobile-701240048-Kuliahku/releases/tag/v1.0.0
- Video penjelasan: [ISI tautan YouTube atau Drive]

## Sumber dan Atribusi

- Paket dari pub.dev sesuai daftar di atas
- Ikon aplikasi dibuat dengan bantuan AI (Claude), berupa ilustrasi topi toga
- Sebagian kode dibantu AI (Claude), dicatat lengkap di laporan