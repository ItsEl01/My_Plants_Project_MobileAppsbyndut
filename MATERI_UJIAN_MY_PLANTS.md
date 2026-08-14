# Materi Penjelasan Aplikasi My Plants

## 1. Gambaran Umum

My Plants adalah aplikasi mobile berbasis Flutter yang membantu user menyimpan data tanaman, melihat informasi tanaman, dan mencatat perkembangan pertumbuhan tanaman secara berkala.

Aplikasi ini cocok digunakan untuk pengguna yang ingin merawat tanaman hias, tanaman obat, serta tanaman buah dan sayur dengan pencatatan sederhana.

## 2. Teknologi yang Digunakan

- Flutter dan Dart untuk pengembangan aplikasi mobile.
- SQLite dengan package `sqflite` untuk penyimpanan data lokal.
- `image_picker` untuk memilih gambar tanaman dari galeri.
- `path_provider` untuk menyimpan gambar pilihan user ke folder aplikasi.
- `http` untuk mengambil data dari public API.
- Wikimedia/Wikipedia Public API untuk referensi gambar tanaman dari internet.

## 3. Fitur Login dan Register

### Register

User dapat membuat akun baru dengan username dan password.

Validasi pada halaman register:

- Username wajib diisi.
- Username minimal 3 karakter.
- Password wajib diisi.
- Password minimal 6 karakter.
- Konfirmasi password harus sama.
- Username tidak boleh sama dengan username yang sudah terdaftar.

Data user disimpan di SQLite pada tabel `users`.

### Login

User dapat masuk ke aplikasi menggunakan username dan password yang sudah didaftarkan.

Validasi pada halaman login:

- Username dan password wajib diisi.
- Jika data tidak cocok, aplikasi menampilkan pesan error.
- Jika login berhasil, user diarahkan ke halaman Home.

## 4. Fitur CRUD Tanaman

CRUD adalah Create, Read, Update, dan Delete.

### Create

User dapat menambahkan data tanaman baru melalui halaman `Tambah Tanaman`.

Data yang diinput:

- Nama tanaman.
- Kategori tanaman.
- Umur tanaman dalam bulan.
- Tinggi tanaman dalam cm.
- Lokasi tanaman.
- Deskripsi tanaman.
- URL gambar atau gambar dari galeri.

Kategori tanaman dibuat dalam bentuk pilihan tetap:

- Tanaman Hias.
- Tanaman Obat.
- Tanaman Buah & Sayur.

### Read

Data tanaman yang sudah disimpan akan tampil di halaman Home dalam bentuk daftar kartu tanaman.

Setiap kartu menampilkan:

- Foto tanaman.
- Nama tanaman.
- Kategori tanaman.
- Tinggi tanaman.
- Umur tanaman dalam bulan.
- Lokasi tanaman.

User juga dapat membuka detail tanaman untuk melihat informasi lebih lengkap.

### Update

User dapat mengubah data tanaman melalui menu `Edit`.

Data yang dapat diubah:

- Nama tanaman.
- Kategori tanaman.
- Umur tanaman.
- Tinggi tanaman.
- Lokasi.
- Deskripsi.
- Gambar tanaman.

### Delete

User dapat menghapus tanaman melalui menu `Hapus`.

Sebelum data dihapus, aplikasi menampilkan dialog konfirmasi agar user tidak menghapus data secara tidak sengaja.

## 5. Tampilan Daftar Data

Halaman Home menampilkan daftar tanaman milik user yang sedang login.

Jika belum ada data, aplikasi menampilkan empty state dengan tombol untuk menambahkan tanaman pertama.

Jika sudah ada data, aplikasi menampilkan jumlah tanaman yang tersimpan dan daftar kartu tanaman.

Pada setiap kartu terdapat menu:

- Detail.
- Edit.
- Hapus.

## 6. Fitur Catatan Pertumbuhan

Pada halaman detail tanaman, user dapat mencatat pertumbuhan tanaman.

Data pertumbuhan yang dicatat:

- Tanggal pencatatan otomatis.
- Tinggi tanaman dalam cm.
- Jumlah daun.
- Catatan kondisi tanaman.
- Foto pertumbuhan.

Catatan ini disimpan di tabel `growth_records`.

Fitur ini membantu user melihat perkembangan tanaman dari waktu ke waktu.

## 7. Fitur Tips dan Trik Perawatan

Aplikasi menyediakan tips perawatan tanaman dengan ikon lampu.

Tips disesuaikan berdasarkan:

- Nama tanaman tertentu, misalnya Monstera, Lidah Mertua, Kaktus, Anggrek, Sirih Gading, Lidah Buaya, dan lainnya.
- Kategori tanaman jika nama tanaman belum dikenali.

Contoh kategori:

- Tanaman Hias: fokus pada cahaya tidak langsung, tampilan daun, dan rotasi pot.
- Tanaman Obat: fokus pada cahaya, penyiraman, panen, dan keamanan penggunaan herbal.
- Tanaman Buah & Sayur: fokus pada cahaya matahari, nutrisi, penyiraman, dan pemantauan hama.

## 8. Public API yang Digunakan

Aplikasi menggunakan Wikimedia/Wikipedia Public API untuk mengambil referensi gambar tanaman dari internet.

Alur penggunaan API:

1. User mengisi nama tanaman.
2. User menekan tombol `Referensi Internet`.
3. Aplikasi mencari artikel tanaman di Wikipedia Indonesia.
4. Jika tidak ditemukan, aplikasi mencoba Wikipedia Inggris.
5. Aplikasi mengambil thumbnail gambar dari artikel tersebut.
6. URL gambar dimasukkan ke field URL Gambar.

Endpoint yang digunakan:

- MediaWiki Search API:
  `https://id.wikipedia.org/w/api.php?action=query&list=search&format=json`
- Wikimedia REST Page Summary API:
  `https://id.wikipedia.org/api/rest_v1/page/summary/{title}`

Kelebihan API ini:

- Gratis.
- Tidak membutuhkan API key.
- Cocok untuk kebutuhan ujian karena menunjukkan integrasi public API eksternal.
- Data gambar berasal dari artikel, bukan gambar random.

## 9. Database Lokal

Aplikasi menggunakan SQLite lokal.

Tabel utama:

- `users`: menyimpan akun user.
- `plants`: menyimpan data tanaman.
- `growth_records`: menyimpan riwayat pertumbuhan tanaman.

Kelebihan SQLite:

- Bisa digunakan offline.
- Data tersimpan di perangkat.
- Cocok untuk aplikasi pencatatan pribadi.

## 10. Cara Build APK untuk Deploy

Jalankan perintah berikut dari folder project `mobile_myplants`:

```bash
flutter clean
flutter pub get
flutter build apk --release
```

Jika berhasil, file APK berada di:

```text
build/app/outputs/flutter-apk/app-release.apk
```

Untuk debug APK:

```bash
flutter build apk --debug
```

File debug APK berada di:

```text
build/app/outputs/flutter-apk/app-debug.apk
```

## 11. Cara Menyimpan APK ke Google Drive

Cara manual:

1. Build APK menggunakan `flutter build apk --release`.
2. Buka folder `build/app/outputs/flutter-apk/`.
3. Ambil file `app-release.apk`.
4. Upload file tersebut ke Google Drive.
5. Klik kanan file di Google Drive.
6. Pilih `Share`.
7. Ubah akses menjadi `Anyone with the link`.
8. Salin link untuk dikumpulkan atau dibagikan.

Jika hanya untuk ujian/demo, APK debug juga bisa digunakan:

```text
build/app/outputs/flutter-apk/app-debug.apk
```

Namun untuk hasil akhir lebih rapi, gunakan `app-release.apk`.

## 12. Kesimpulan

My Plants adalah aplikasi CRUD tanaman yang dilengkapi login/register, penyimpanan SQLite, pencatatan pertumbuhan, kategori tanaman, tips perawatan, upload gambar, dan integrasi public API untuk referensi gambar tanaman.

Aplikasi ini menunjukkan penggunaan:

- Authentication sederhana.
- CRUD.
- Local database.
- Public API.
- Image picker.
- UI daftar data.
- Detail data dan riwayat pertumbuhan.
