# MyPortfolio Mobile

![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart&logoColor=white)
[![CI](https://github.com/wafissh/myportofolio_mobile/actions/workflows/main.yaml/badge.svg)](https://github.com/wafissh/myportofolio_mobile/actions/workflows/main.yaml)
![flutter analyze](https://img.shields.io/badge/flutter%20analyze-passing-brightgreen)
![tests](https://img.shields.io/badge/tests-19%20passing-brightgreen)
![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)

Aplikasi Flutter sederhana untuk menampilkan portofolio pribadi. Proyek ini merupakan
kelanjutan dari **Tutorial 08** dan tetap menggunakan repositori GitHub yang sama,
terpisah dari repositori proyek Django.

Pada **Tutorial 09**, aplikasi dilengkapi drawer menu, navigasi antarhalaman, serta
form tambah proyek dengan validasi input. Kode halaman dipisahkan ke direktori
`lib/screens/`, sedangkan widget yang dapat digunakan ulang berada di `lib/widgets/`.

Pada **Tutorial 10**, ditambahkan formulir baru untuk bagian portofolio **Pendidikan**
dengan input teks, dropdown, dan pemilih tanggal (`showDatePicker`). Formulir memakai
validasi wajib-isi, batas panjang, format URL, serta urutan tanggal, lalu menampilkan
ringkasan melalui `AlertDialog`. Formulir dapat dibuka dari kartu aksi di halaman utama
maupun dari drawer.

Pada iterasi integrasi backend ini, aplikasi terhubung ke REST API Django
(`wafissh/myportofolio`) memakai `http`, `json_serializable`, dan `build_runner`.
Aplikasi menampilkan daftar serta detail **Project** dan **Education**, mengirim data
baru melalui `POST` dengan token autentikasi, serta menangani loading, error, empty
state, refresh, dan sesi kedaluwarsa. Pipeline GitHub Actions memvalidasi kode dan
mengunggah artefak APK release.

## Identitas Pemilik

| Informasi | Nilai |
| --------- | ----- |
| NPM       | 2506624461 |
| Nama      | Wien Muhammad Hafizhurrohman |
| Kelas     | PBP E |

## Fitur

- Tiga `InfoCard` di bagian atas: **NPM**, **Name**, dan **Class**.
- `ItemCard` aksi: **Lihat Proyek**, **Lihat Pendidikan**, **Tambah Proyek**,
  **Tambah Pendidikan**, dan **Login/Logout**.
- Setiap `ItemCard` memiliki warna latar unik agar mudah dibedakan.
- Tombol **Lihat Proyek** membuka `ProjectListScreen`; tombol **Lihat Pendidikan**
  membuka `EducationListScreen`.
- Daftar memakai `FutureBuilder` dengan future yang dibuat di `initState`, dilengkapi
  `RefreshIndicator`, indikator loading, pesan error dengan tombol **Retry**, dan
  empty state.
- Mengetuk item daftar membuka detail yang menampilkan seluruh field dari serializer
  backend (`ProjectSerializer` / `EducationSerializer`).
- Tombol **Tambah Proyek** dan **Tambah Pendidikan** dijaga `ensureLoggedIn(context)`
  sehingga pengguna harus login sebelum membuka atau mengirim formulir.
- Form proyek mengirim `title`, `slug`, `role`, `description`, `thumbnail`,
  `project_url`, dan `is_featured`; `slug` dibuat otomatis dari judul dan tetap bisa
  diedit.
- Form pendidikan mengirim `title`, `education_loc`, `started_at`, dan `ended_at`
  (opsional; kosong berarti pendidikan masih berlangsung).
- Setelah `POST` sukses, dialog konfirmasi menyediakan tombol **Lihat Daftar** agar
  entri baru langsung terlihat, atau **Tutup** untuk tetap di form.
- `ApiException` ditangani dengan `SnackBar`; status `401` menghapus sesi dan meminta
  login kembali.
- Drawer menu (`LeftDrawer`) berisi **Home**, **Projects**, **Educations**,
  **Add Project**, **Add Education**, dan **Login/Logout**.
- Opsi **Home** memakai `Navigator.pushAndRemoveUntil` sehingga kembali ke satu
  halaman utama dari halaman mana pun.
- Halaman utama dan form memakai `SingleChildScrollView` agar semua input serta tombol
  Simpan tetap terjangkau pada layar sempit atau saat papan ketik tampil.
- Widget test mencakup profil, navigasi, daftar/detail Project dan Education,
  validasi form, pengiriman `POST` dengan token, serta penanganan `401`.

## Dokumentasi

| Dokumen | Isi |
| ------- | --- |
| [`docs/weekly-progress.md`](docs/weekly-progress.md) | Progres pengembangan per minggu |
| [`CHANGELOG.md`](CHANGELOG.md) | Riwayat rilis dan perubahan |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | Panduan kontribusi dan konvensi commit |
| [`AI_DISCLOSURE.md`](AI_DISCLOSURE.md) | Keterbukaan penggunaan AI dan verifikasi manual |
| [`LICENSE`](LICENSE) | Lisensi MIT |

## Backend & API

- Repositori backend Django: <https://github.com/wafissh/myportofolio>
- URL API yang di-deploy:
  <https://wien-muhammad51-myportofolio.pws.cs.ui.ac.id>
- Autentikasi memakai `TokenAuthentication`. Login mengambil token dari
  `POST /api/v1/auth/token/`, lalu setiap `POST` mengirim header
  `Authorization: Token <token>`.

Endpoint yang dipakai aplikasi mobile:

| Metode | Endpoint | Keterangan |
| ------ | -------- | ---------- |
| `POST` | `/api/v1/auth/token/` | Mendapatkan token dari username/password |
| `POST` | `/api/v1/auth/logout/` | Menghapus token aktif |
| `GET` | `/api/v1/projects/` | Daftar proyek (publik, paginasi 6 item) |
| `POST` | `/api/v1/projects/` | Menambah proyek (khusus superuser) |
| `GET` | `/api/v1/projects/<uuid>/` | Detail proyek (publik) |
| `GET` | `/api/v1/educations/` | Daftar pendidikan (publik) |
| `POST` | `/api/v1/educations/` | Menambah pendidikan (khusus superuser) |
| `GET` | `/api/v1/educations/<id>/` | Detail pendidikan (publik) |

> Catatan: `POST` hanya diizinkan untuk akun **superuser** pemilik portofolio.
> Akun biasa dapat membaca data, sedangkan editor hanya boleh `PUT/PATCH`.

## Prasyarat

- Flutter SDK 3.50 atau lebih baru (proyek memakai paket `material_ui`).
- Dart 3.14 atau lebih baru (mengikuti Flutter SDK).
- Perangkat/emulator Android, browser (Chrome), atau desktop (Windows/macOS/Linux).
- Backend Django berjalan (lokal atau versi deploy) dan dapat diakses perangkat.

Cek versi yang terpasang:

```bash
flutter --version
flutter doctor
```

## Cara Menjalankan Proyek

1. Clone repositori:

   ```bash
   git clone https://github.com/wafissh/myportofolio_mobile.git
   cd myportofolio_mobile
   ```

2. Pasang dependensi:

   ```bash
   flutter pub get
   ```

3. Lihat perangkat yang tersedia:

   ```bash
   flutter devices
   ```

4. Jalankan aplikasi:

    ```bash
    # Pilih perangkat secara otomatis
    flutter run

    # Atau tentukan perangkat tertentu
    flutter run -d chrome
    flutter run -d windows
    flutter run -d emulator-5554
    ```

 5. Pastikan API_base_url dikirim ke aplikasi:
    ```bash
    flutter run --dart-define=API_BASE_URL=https://wien-muhammad51-myportofolio.pws.cs.ui.ac.id
    ```

 6. Perintah kualitas kode dan pengujian:

    ```bash
    # Generate model dari backend
    dart run build_runner build --delete-conflicting-outputs

    flutter analyze   # harus menampilkan "No issues found!"
    flutter test      # menjalankan widget test
    ```

6. Build aplikasi (opsional):

   ```bash
   flutter build web --release
   flutter build apk --release
   flutter build windows --release
   ```

## Struktur Proyek

```text
myportofolio_mobile/
├── lib/
│   ├── screens/
│   │   ├── menu.dart          # MyHomePage, InfoCard, ItemHomepage
│   │   ├── project_form.dart  # ProjectFormPage dan form tambah proyek
│   │   ├── project_list.dart  # ProjectListScreen
│   │   ├── project_detail.dart # ProjectDetailScreen
│   │   ├── education_form.dart  # EducationFormPage dan form pendidikan
│   │   └── education_list.dart # EducationListScreen
│   │   └── education_detail.dart # EducationDetailScreen
│   ├── utils/
│   │   ├── validators.dart    # Validasi wajib isi, panjang, dan format URL
│   │   └── media_url.dart     # resolveMediaUrl
│   │   └── date_format.dart   # formatDate, formatDateRange
│   ├── models/
│   │   ├── project.dart       # Model Project sesuai serializer DRF Assignment 6
│   │   └── education.dart     # Model Education sesuai serializer DRF Assignment 6
│   ├── services/
│   │   └── api_client.dart    # ApiClient dengan metode GET/POST otentikasi
│   ├── widgets/
│   │   ├── left_drawer.dart   # Drawer menu navigasi
│   │   └── project_card.dart  # ItemCard untuk tombol aksi
│   └── main.dart              # Bootstrap aplikasi: runApp + MaterialApp
├── test/
│   └── widget_test.dart       # Widget test menu, navigasi, dan form
├── docs/
│   └── weekly-progress.md     # Catatan progres mingguan
├── AI_DISCLOSURE.md           # Keterbukaan penggunaan AI
├── CHANGELOG.md               # Riwayat perubahan
├── CONTRIBUTING.md            # Panduan kontribusi
├── LICENSE                    # Lisensi MIT
├── pubspec.yaml               # Dependensi (flutter, material_ui, cupertino_icons)
├── README.md
└── .github/
    └── workflows/
        └── main.yaml
```

## Catatan Implementasi

- Sejak Flutter 3.47, `package:flutter/material.dart` dideprekasi dan digantikan oleh
  `package:material_ui/material_ui.dart`. Proyek ini memakai `material_ui` agar
  `flutter analyze` bersih tanpa peringatan.
- `main.dart` hanya bertugas menjalankan aplikasi dan menyiapkan `MaterialApp`,
  sedangkan halaman berada di `lib/screens/` dan widget bersama di `lib/widgets/`.
- Halaman form memakai `GlobalKey<FormState>` untuk validasi seluruh field sebelum
  menampilkan ringkasan data pada `AlertDialog`.
- Warna setiap tombol disimpan pada model `ItemHomepage` sehingga `ItemCard`
  cukup membaca `item.color`.
- Warna `AppBar` memakai `Theme.of(context).colorScheme.primary` pada halaman utama,
  form proyek, form pendidikan, dan header drawer sehingga tema konsisten.
- Form pendidikan memakai `showDatePicker` untuk tanggal mulai/selesai dan membandingkan
  kedua `DateTime` di validator; pemilih tanggal selesai dibatasi minimal tanggal mulai.
- Fungsi validasi bersama berada di `lib/utils/validators.dart` agar form proyek dan
  form pendidikan memakai aturan yang sama.
- Halaman utama dan kedua form memakai `SingleChildScrollView`; `GridView` di halaman
  utama memakai `physics: NeverScrollableScrollPhysics()` agar hanya satu penggulir aktif.
- Opsi Home di drawer memakai `Navigator.pushAndRemoveUntil` agar tumpukan route
  dibersihkan dan pengguna selalu kembali ke satu halaman utama.

---

## Pertanyaan Reflektif



## Kontribusi

Kontribusi terbuka untuk siapa saja. Baca [`CONTRIBUTING.md`](CONTRIBUTING.md) untuk
alur kerja, konvensi commit, standar kode, dan checklist Pull Request.

Ringkasan sebelum mengirim perubahan:

```bash
dart format lib test
flutter analyze
flutter test
```
---

## AI Disclosure

Proyek ini dikembangkan dengan bantuan AI. AI berperan sebagai alat bantu pikir,
membantu menemukan penyebab masalah, dan menjelaskan langkah penyelesaiannya secara
bertahap. AI digunakan untuk menyusun README yang rapi seperti proyek open-source,
merapikan jawaban reflektif agar mudah dibaca, serta membantu membuat formulir
pendidikan, aturan validasi, pengujian widget, dan penyesuaian tata letak agar tetap
dapat digulir pada layar sempit.

Semua saran AI ditinjau dan diverifikasi secara manual: kode dijalankan melalui
`dart format`, `flutter analyze`, `flutter test`, dan `flutter build web`, lalu alur
formulir diuji dari kartu aksi maupun drawer sebelum di-commit.

## Lisensi

Proyek ini dilisensikan di bawah [MIT License](LICENSE).

