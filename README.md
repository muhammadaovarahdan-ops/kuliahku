# KuliahKu

Aplikasi mobile tugas dan jadwal kuliah untuk **dosen dan mahasiswa**, dibangun dengan Flutter dan Firebase. Dosen membuat kelas dan tugas, mahasiswa menerima dan mengumpulkan tugas, lalu dosen menilai.

## Masalah yang Diselesaikan

Tugas dari dosen biasanya dibagikan lewat grup percakapan, sehingga mahasiswa mudah melewatkan tenggat, dan dosen sulit memantau siapa yang sudah mengumpulkan. KuliahKu menyatukan pembagian tugas, pengumpulan, penilaian, dan jadwal kuliah dalam satu aplikasi, lengkap dengan pengingat tenggat.

## Identitas

- Nama: Muhammad Aovar Ahdan
- NIM: 701240048
- Kelas: SI 5B
- Mata kuliah: Pemrograman Mobile (UAS)
- Dosen pengampu: Ahmad Nasukha, S.Hum., M.S.I

## Fitur

**Umum**
- Registrasi dengan pilihan peran (mahasiswa atau dosen), login, logout, dan lupa password (Firebase Authentication)
- Mode gelap yang pilihannya tersimpan

**Dosen**
- Membuat kelas dan mendapat kode gabung 6 karakter, dengan tombol salin dan bagikan ke WhatsApp
- Membuat, mengubah, dan menghapus tugas pada kelas
- Memantau status pengumpulan setiap mahasiswa (belum, perlu dinilai, sudah dinilai)
- Memeriksa jawaban (catatan, tautan, foto), memberi nilai dan komentar
- Ekspor rekap nilai per tugas ke PDF

**Mahasiswa**
- Bergabung ke kelas dengan kode
- Menerima tugas dosen, lengkap dengan tenggat dan sisa waktu
- Mengumpulkan tugas (catatan, tautan Google Drive, hingga 3 foto), dan dapat mengubahnya sebelum dinilai
- Melihat nilai dan komentar dosen
- Beranda dengan ringkasan tugas dan jadwal hari ini
- Notifikasi pengingat H-1 sebelum tenggat (dibatalkan otomatis bila tugas sudah dikumpulkan)
- Jadwal kuliah dan mata kuliah pribadi (CRUD)

## Screenshot

| Login | Daftar | Beranda |
|---|---|---|
| ![](screenshots/01-login.png) | ![](screenshots/02-daftar-peran.png) | ![](screenshots/03-beranda-mahasiswa.png) |

| Tugas | Kumpul tugas | Nilai |
|---|---|---|
| ![](screenshots/04-tab-tugas.png) | ![](screenshots/05-kumpul-tugas.png) | ![](screenshots/06-nilai-mahasiswa.png) |

| Jadwal | Kelas (dosen) | Detail kelas |
|---|---|---|
| ![](screenshots/07-jadwal.png) | ![](screenshots/08-kelas-dosen.png) | ![](screenshots/09-detail-kelas.png) |

| Status pengumpulan | Periksa jawaban | Rekap PDF |
|---|---|---|
| ![](screenshots/10-status-pengumpulan.png) | ![](screenshots/11-periksa-jawaban.png) | ![](screenshots/12-rekap-pdf.png) |

| Mode gelap |
|---|
| ![](screenshots/13-mode-gelap.png) |

## Teknologi

- Flutter 3.47.2, Dart 3, Material 3
- State management: Provider
- Backend: Firebase Authentication dan Cloud Firestore
- Paket: `firebase_core`, `firebase_auth`, `cloud_firestore`, `provider`, `flutter_local_notifications`, `timezone`, `shared_preferences`, `image_picker`, `pdf`, `printing`, `share_plus`, `url_launcher`

## Struktur Data (Cloud Firestore)

```
users/{uid}                                  nama, email, role
users/{uid}/courses/{id}                     mata kuliah pribadi
users/{uid}/schedules/{id}                   jadwal pribadi
classes/{id}                                 kelas, kode gabung, anggota
classes/{id}/assignments/{id}                tugas dari dosen
classes/{id}/assignments/{id}/submissions/{uid}   pengumpulan dan nilai
classCodes/{kode}                            pencarian kelas dari kode gabung
```

## Struktur Folder

```
lib/
  models/      model data
  providers/   state management
  services/    akses Firestore, notifikasi, foto, PDF
  screens/     halaman aplikasi
  widgets/     komponen yang dipakai ulang
  theme/       tema aplikasi
  utils/       fungsi bantu
```

## Unduh dan Coba Aplikasi

**APK:** https://github.com/muhammadaovarahdan-ops/uas-mobile-701240048-Kuliahku/releases/tag/v1.0.0

![QR unduh APK](screenshots/qr_unduh_apk.png)

Pindai kode QR dari HP Android, unduh APK, lalu pasang (izinkan "pasang dari sumber ini" bila diminta).

**Video penjelasan:** [ISI tautan YouTube atau Google Drive]

### Akun Uji

| Peran | Email | Password |
|---|---|---|
| Dosen | mhmdahdan79@gmail.com | 123456 |
| Mahasiswa | mhmdahdan10@gmail.com | 123456 |

Kelas demo: **5B**, kode gabung **GH8ZFR**. Dosen penilai dapat mencoba peran mahasiswa dengan akun mahasiswa demo, atau mendaftar akun baru dan bergabung memakai kode kelas.

## Cara Menjalankan Proyek

1. Pasang Flutter, lalu jalankan `flutter pub get`.
2. Buat project Firebase, aktifkan Authentication (Email/Password) dan Cloud Firestore.
3. Jalankan `flutterfire configure` agar `lib/firebase_options.dart` sesuai project-mu.
4. Terapkan aturan Firestore pada tab Rules (lihat bagian Keamanan).
5. Hubungkan HP Android, lalu `flutter run`.

## Keamanan

`firebase_options.dart` berisi konfigurasi klien Firebase (bukan kunci rahasia server). Akses data dibatasi Firestore Security Rules: data pribadi hanya dapat diakses pemiliknya, tugas kelas hanya dapat dibuat dosen pemilik kelas, mahasiswa hanya dapat membaca tugas kelas yang diikuti dan menulis pengumpulannya sendiri, dan hanya dosen pemilik kelas yang dapat memberi nilai.

## Batasan

- Platform Android (diuji pada Realme RMX3760, Android 15).
- Foto jawaban dikompres dan disimpan di Firestore (maksimal 3 foto per pengumpulan) karena Firebase Storage berbayar. File Word atau PDF dikumpulkan lewat tautan Google Drive.
- Pengingat tenggat dijadwalkan di HP mahasiswa saat aplikasi dibuka. Notifikasi dorong (push) dari dosen ke mahasiswa belum tersedia.
- Peran dosen dipilih saat registrasi dan belum diverifikasi admin.

## Sumber dan Atribusi

- Paket dari pub.dev sesuai daftar di atas
- Ikon aplikasi dibuat dengan bantuan AI (Claude)
- Sebagian kode dibantu AI (Claude), dicatat lengkap di laporan