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


## 1. `@JsonSerializable(fieldRename: FieldRename.snake)` dan `@JsonKey(includeToJson: false)`

### Mengapa dipakai?

**`fieldRename: FieldRename.snake`**
Backend Django/DRF memakai konvensi `snake_case` (`project_url`, `created_at`), sedangkan Dart memakai `camelCase` (`projectUrl`, `createdAt`). Dengan opsi ini, `json_serializable` otomatis memetakan kedua gaya penamaan tanpa harus menulis `@JsonKey(name: '...')` di setiap field. Hasilnya lebih ringkas dan lebih kecil kemungkinan salah ketik.

**`@JsonKey(includeToJson: false)`**
Field yang hanya boleh dibaca dari server (misalnya `id`, `created_at`, `owner`) tetap bisa di-*parse* lewat `fromJson`, tetapi **tidak ikut dikirim** saat `toJson()`. Payload yang dikirim hanya berisi field yang memang boleh ditulis klien.

### Mengapa tidak mengirim `Map<String, dynamic>` mentah dari widget?

- **Tidak ada type safety.** Salah ketik key atau salah tipe baru ketahuan saat runtime, atau malah tidak ketahuan sama sekali.
- **Widget jadi tahu format API.** Layer UI terikat ke nama field backend. Kalau backend berubah, banyak widget harus diubah.
- **Tidak ada satu sumber kebenaran.** Struktur data tersebar di banyak tempat, bukan terpusat di model.
- **Logika serialisasi terduplikasi** dan sulit diuji.

### Contoh *bug* yang dicegah

Widget form mengirim map mentah:

```dart
ApiClient.post('/projects/', {
  'title': title,
  'projectUrl': url,        // salah: backend mengharapkan project_url
});
```

Django/DRF mengabaikan key yang tidak dikenal, jadi `project_url` tersimpan kosong atau backend membalas 400 karena field wajib tidak ada. Tidak ada error di sisi Dart, jadi bug-nya sulit dilacak.

Bug kedua: model yang di-`toJson()` tanpa `includeToJson: false` ikut mengirim `id`, `created_at`, dan `owner`. Di DRF, field `read_only` biasanya diabaikan diam-diam, tetapi kalau serializer-nya tidak ketat, klien bisa mencoba menimpa data yang seharusnya hanya diatur server. Dengan `includeToJson: false`, field itu tidak pernah keluar dari aplikasi.

Dengan model bertipe, `Project(projectUrl: url).toJson()` selalu menghasilkan key `project_url` yang benar dan compiler langsung menolak kalau nama field salah.

---

## 2. `Future` di `initState()` dan `ApiException` vs `null`

### Mengapa `Future` untuk `FutureBuilder` dibuat di `initState()`?

`build()` bisa dipanggil berkali-kali: saat `setState`, saat parent rebuild, saat keyboard muncul, saat rotasi layar atau ganti tema. Kalau `Future` dibuat langsung di `build()`:

```dart
FutureBuilder(future: api.fetchProjects(), ...)  // dibuat ulang tiap rebuild
```

setiap rebuild membuat `Future` baru, sehingga request HTTP dikirim ulang, UI kembali ke *loading* (berkedip), dan beban jaringan ikut naik. Dalam kasus terburuk bisa jadi loop tak berujung.

Dengan menyimpannya di *state* dan membuatnya sekali di `initState()`:

```dart
late Future<List<Project>> _projects;

@override
void initState() {
  super.initState();
  _projects = api.fetchProjects();
}
```

`FutureBuilder` selalu memantau `Future` yang sama, sehingga request hanya sekali. Kalau perlu refresh, buat `Future` baru di dalam `setState`.

### Mengapa `ApiClient` sebaiknya melempar `ApiException` dan bukan mengembalikan `null` pada respons non-2xx?

- **`null` menghilangkan informasi.** UI tidak bisa membedakan 401 (belum login), 404 (tidak ditemukan), 400 (validasi gagal), 500 (error server), atau masalah jaringan.
- **`null` bisa disalahartikan sebagai "data kosong".** Layar menampilkan daftar kosong padahal sebenarnya request gagal.
- **Exception masuk ke `snapshot.hasError`.** `FutureBuilder` sudah punya jalur penanganan error, jadi UI bisa menampilkan pesan error dan tombol *retry*.
- **Exception bisa membawa konteks** seperti `statusCode` dan `message` dari backend, sehingga debugging dan pesan ke pengguna lebih akurat.
- **Tidak ada `null` yang perlu dicek di mana-mana**, dan *error handling* terpusat di satu tempat.

---

## 3. `SessionAuthentication` (Django) vs `TokenAuthentication` (DRF)

| Aspek | `SessionAuthentication` | `TokenAuthentication` |
|---|---|---|
| Mekanisme | Cookie `sessionid` disimpan di browser, sesi tersimpan di server | Header `Authorization: Token <key>` pada setiap request |
| CSRF | Wajib (cookie dikirim otomatis oleh browser) | Tidak perlu (token dikirim manual lewat header) |
| Cocok untuk | Web berbasis browser (template Django, admin, Browsable API) | Klien non-browser seperti aplikasi mobile |
| Penyimpanan di klien | Browser mengelola cookie otomatis | Aplikasi menyimpan token sendiri (mis. `flutter_secure_storage`) |

### Mengapa `myportfolio_mobile` memakai `TokenAuthentication`?

- Aplikasi Flutter **bukan browser**: tidak ada *cookie jar* dan tidak ada penanganan CSRF otomatis. Memakai session akan merepotkan karena harus mengelola cookie dan CSRF token manual.
- Token bisa disimpan di penyimpanan aman perangkat dan dikirim eksplisit di header pada tiap request, sehingga alurnya sederhana dan stateless dari sisi klien.
- Karena tidak memakai cookie, serangan CSRF tidak relevan untuk klien mobile.

### Mengapa `SessionAuthentication` tetap diaktifkan di backend?

- **Django admin dan halaman web** dari Tutorial 04/07 tetap memakai login berbasis session.
- **Browsable API DRF** (halaman API di browser) bergantung pada session untuk login.
- DRF mendukung **beberapa kelas autentikasi sekaligus** di `DEFAULT_AUTHENTICATION_CLASSES`. DRF mencoba berurutan, jadi web memakai session dan mobile memakai token, dengan backend yang sama.

**[CEK]** Lihat `REST_FRAMEWORK['DEFAULT_AUTHENTICATION_CLASSES']` di `settings.py` backend untuk memastikan keduanya terdaftar.

---

## 4. Pipeline CI `.github/workflows/main.yaml`

### Peran job `build` (`very_good_workflows`)

Job ini memanggil *reusable workflow* dari **Very Good Workflows** (`VeryGoodOpenSource/very_good_workflows`) sebagai **gerbang kualitas kode**. Biasanya yang dijalankan di balik layar:

1. **Checkout** repo dan **setup Flutter SDK**.
2. **`flutter pub get`** untuk mengunduh dependensi.
3. **Pemeriksaan format** (`dart format --set-exit-if-changed`), gagal jika kode belum terformat.
4. **Analisis statis** (`flutter analyze`), gagal jika ada warning/error lint.
5. **Menjalankan test** (`flutter test`), umumnya dengan laporan *coverage* dan batas minimum coverage.

**[CEK]** Sesuaikan dengan input yang kamu set di workflow (mis. `min_coverage`, `flutter_version`, `working_directory`).

### Peran job `build_apk`

Job ini membangun artefak aplikasi: setup Flutter, `pub get`, men-*generate* kode, lalu `flutter build apk`. Ia dijalankan **setelah `build` lolos** (`needs: build`), sehingga APK hanya dibuat dari kode yang sudah lolos format, analisis, dan test. Hasilnya bisa diunggah sebagai artifact untuk diuji atau didistribusikan. Ini juga memastikan proyek **benar-benar bisa dikompilasi** di lingkungan bersih, bukan hanya di laptop developer.

### Mengapa `*.g.dart` masuk `.gitignore` padahal CI membutuhkannya?

- `*.g.dart` adalah **file hasil generate** dari `build_runner`/`json_serializable`. File itu turunan dari kode sumber (anotasi di model) dan bisa dibuat ulang kapan saja.
- Menyimpannya di Git membuat **diff berisik**, memperbesar repo, dan sering memicu **konflik merge** pada file yang tidak ditulis manusia.
- Prinsipnya: **yang di-commit hanya sumber, bukan hasil build.**

Karena file itu tidak ada di repo, **CI yang meng-generate-nya sendiri** sebelum analisis dan build:

```yaml
- run: dart run build_runner build --delete-conflicting-outputs
```

Tanpa langkah ini, `flutter analyze` dan `flutter build` akan gagal dengan error seperti `Target of URI doesn't exist: 'xxx.g.dart'` karena baris `part 'xxx.g.dart';` merujuk ke file yang belum ada. Jadi "CI membutuhkannya" tidak berarti file harus di-commit, cukup dibuat ulang di dalam pipeline.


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

