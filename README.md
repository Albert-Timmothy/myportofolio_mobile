# MyPortfolio Mobile

[![Flutter CI dan APK](https://github.com/Albert-Timmothy/myportofolio_mobile/actions/workflows/main.yaml/badge.svg)](https://github.com/Albert-Timmothy/myportofolio_mobile/actions/workflows/main.yaml)

Nama: Albert Timmothy Ariajaya  
NPM: 2506656381  
Kelas: PBP F

## Tentang proyek

Aplikasi ini adalah versi mobile dari portofolio saya untuk mata kuliah Pemrograman Berbasis Platform. 


## Menjalankan aplikasi

Gunakan Flutter stable dengan Dart yang memenuhi `sdk: ^3.13.7` pada `pubspec.yaml`. Pengembangan awal menggunakan Flutter 3.47.9 dan Dart 3.13.7. Pastikan folder `flutter/bin` sudah ada di PATH dan Chrome tersedia.

```sh
git clone https://github.com/Albert-Timmothy/myportofolio_mobile.git
cd myportofolio_mobile
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter doctor
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
```

Untuk Android, siapkan Android SDK dan emulator atau perangkat fisik terlebih dahulu. Lihat perangkat yang tersedia lewat `flutter devices`, lalu jalankan `flutter run -d <device-id>`. Pengujian proyek ini berfokus pada web dan widget test; kesiapan Android perlu diperiksa terpisah dengan `flutter doctor`.

## Struktur dan pemeriksaan

| Berkas | Isi |
| --- | --- |
| `lib/main.dart` | Entry point, `MyApp`, dan tema aplikasi. |
| `lib/screens/menu.dart` | Halaman `MyHomePage`, `InfoCard`, model `ItemHomepage`, dan `ItemCard`. |
| `test/widget_test.dart` | Pemeriksaan identitas, pesan tiap tombol, warna berbeda, dan layout layar kecil. |
| `lib/models/education.dart` | Model JSON Education dan pemetaan snake_case. |
| `lib/screens/education_list.dart` | Daftar publik, refresh, retry, dan navigasi detail. |
| `lib/services/api_client.dart` | HTTP, JSON, token, dan ApiException. |

```sh
dart format lib test
flutter analyze
flutter test
```

Untuk mencoba secara manual, tekan masing-masing kartu dan periksa pesan yang muncul. Perkecil jendela Chrome untuk mengecek nama lengkap serta menu tetap terbaca. Halaman dapat digulir jika tinggi layar tidak cukup.

### Tugas 7

1. **Widget tree dan hubungan parent-child**

   Menurut saya, widget tree adalah susunan widget yang membentuk tampilan aplikasi secara bertingkat. Widget parent membungkus atau menyusun widget child lewat properti seperti `child`, `children`, `home`, dan `body`. Di aplikasi saya, alurnya dimulai dari `MyApp`, lalu `MaterialApp`, `MyHomePage`, dan `Scaffold`. Bagian body berisi `SingleChildScrollView`, kemudian `Column` yang menyusun baris identitas dan grid menu. Parent memberikan batas ukuran kepada child, lalu child menentukan ukuran yang sesuai dan parent menempatkannya. Jadi, posisi widget di dalam tree memengaruhi layout dan data dari ancestor yang bisa diakses.

2. **Widget yang saya gunakan**

   Berikut semua jenis widget yang secara eksplisit dipakai dalam kode aplikasi saya:

   | Widget | Fungsi dalam proyek |
   | --- | --- |
   | `MyApp` | Widget buatan saya untuk mengembalikan konfigurasi aplikasi. |
   | `MaterialApp` | Menyediakan konfigurasi aplikasi Material, tema, dan halaman awal. |
   | `MyHomePage` | Menyusun halaman utama portofolio tanpa state lokal yang berubah. |
   | `Scaffold` | Kerangka halaman dengan AppBar dan body. |
   | `AppBar` | Menampilkan judul MyPortfolio di atas halaman. |
   | `SingleChildScrollView` | Membuat halaman bisa digulir saat kontennya melebihi tinggi layar. |
   | `Column` | Menyusun elemen secara vertikal, termasuk isi kartu. |
   | `Row` | Menyusun tiga kartu identitas secara horizontal. |
   | `Expanded` | Membagi lebar baris untuk masing-masing kartu identitas. |
   | `InfoCard` | Widget reusable untuk pasangan label dan isi identitas. |
   | `Card` | Permukaan kartu identitas dengan elevasi. |
   | `Padding` | Memberi jarak di sekeliling konten. |
   | `Text` | Menampilkan judul, identitas, nama menu, dan pesan. |
   | `SizedBox` | Memberi jarak antara label dan isi atau ikon dan teks. |
   | `GridView.count` | Menyusun kartu aksi dalam tiga kolom. |
   | `ItemCard` | Widget reusable yang menampilkan dan menangani klik satu menu. |
   | `Material` | Memberi warna, bentuk, dan permukaan efek tinta pada kartu aksi. |
   | `InkWell` | Menangani tap dan menampilkan efek sentuhan. |
   | `Icon` | Menampilkan simbol folder, tambah, dan logout. |
   | `SnackBar` | Menampilkan pesan sementara setelah menu ditekan. |

   `StatelessWidget` adalah kelas dasar widget buatan saya. `Theme` dan `ScaffoldMessenger` diakses melalui `of(context)` untuk mengambil tema dan menampilkan SnackBar dari ancestor yang disediakan aplikasi. `ItemHomepage` sendiri adalah model data, bukan widget. `ThemeData`, `ColorScheme`, `TextStyle`, dan `EdgeInsets` juga merupakan objek konfigurasi, bukan widget tampilan.

3. **Fungsi MaterialApp**

   `MaterialApp` menyatukan konfigurasi yang umum diperlukan aplikasi Material Design, seperti tema, halaman awal, dan navigasi. Pada proyek saya, `title` memberi judul aplikasi, `theme` mengatur warna indigo, dan `home` menunjuk ke `MyHomePage`. Widget ini biasanya ditempatkan dekat akar supaya konfigurasi tersebut dapat dipakai oleh seluruh halaman di bawahnya. Secara tepat, widget yang saya kirim ke `runApp` adalah `MyApp`, kemudian `MyApp` mengembalikan `MaterialApp`. Jadi bukan berarti setiap aplikasi Flutter wajib memiliki `MaterialApp`; ini pilihan yang cocok untuk tampilan Material yang saya gunakan. [Referensi MaterialApp](https://api.flutter.dev/flutter/material/MaterialApp-class.html).

4. **StatelessWidget dan StatefulWidget**

   `StatelessWidget` tidak mempunyai objek `State` untuk menyimpan perubahan lokal. Tampilan dibentuk dari konfigurasi widget dan data yang tersedia saat `build` dipanggil. Widget ini tetap bisa dibangun ulang, misalnya ketika parent memberi konfigurasi baru atau tema berubah. Saya memilihnya untuk `MyHomePage`, `InfoCard`, dan `ItemCard` karena data halaman saat ini tetap.

   `StatefulWidget` memiliki objek `State` yang bertahan sepanjang lifecycle terkait. Ketika nilai di dalam state berubah, `setState` dapat meminta framework membangun ulang tampilan. Contohnya adalah penghitung, status checkbox, atau data form yang perlu diperbarui ketika pengguna berinteraksi. Menekan kartu pada aplikasi saya hanya meminta `ScaffoldMessenger` menampilkan SnackBar, sehingga kartu tidak perlu menyimpan state sendiri. Jadi, adanya tombol tidak otomatis membuat sebuah widget harus stateful.

5. **BuildContext**

   `BuildContext` adalah pegangan ke posisi suatu widget di dalam widget tree. Pada `build(BuildContext context)`, saya menggunakannya untuk mencari layanan atau konfigurasi dari ancestor. Contohnya, `Theme.of(context)` mengambil tema terdekat untuk AppBar, sedangkan `ScaffoldMessenger.of(context)` mencari pengelola SnackBar ketika menu ditekan. Posisi context penting: context milik parent tidak bisa dipakai untuk mencari ancestor yang sebenarnya baru dibuat sebagai child di bawahnya. Jika membutuhkan context di bawah widget tertentu, kita bisa memakai `Builder` atau memisahkan widget. Context juga tidak sebaiknya disimpan sembarangan; setelah operasi asynchronous, periksa `context.mounted` sebelum memakainya kembali. [Referensi BuildContext](https://api.flutter.dev/flutter/widgets/BuildContext-class.html).

6. **Hot reload, hot restart, dan full restart**

   Hot reload memasukkan perubahan kode dan membangun ulang widget tree sambil mempertahankan state aplikasi. Ini cocok ketika saya mengubah teks, warna, atau layout dan ingin langsung melihat hasilnya. Hot reload tidak menjalankan ulang `main()` maupun `initState()`.

   Hot restart memulai ulang aplikasi Flutter dan menghapus state yang sedang tersimpan. Saya memakainya ketika perlu menjalankan ulang inisialisasi, mengubah nilai awal yang masih tertahan dalam state, atau melakukan perubahan struktur yang tidak dapat diterapkan hot reload. Contohnya, perubahan antara enum dan class atau perubahan deklarasi parameter generic dapat memerlukan restart.

   Full restart menghentikan dan menjalankan aplikasi kembali, termasuk membangun ulang bagian platform bila diperlukan. Perubahan kode native Kotlin, Java, Swift, atau Objective-C memerlukan full restart. Pada terminal `flutter run`, `r` digunakan untuk hot reload dan `R` untuk hot restart. Jika ada error kompilasi, kodenya tetap harus diperbaiki; restart bukan pengganti perbaikan error. [Referensi hot reload](https://docs.flutter.dev/tools/hot-reload).




### Tugas 8

1. **Perbedaan navigasi dan alur kembali**

   Menurut saya, `Navigator.push()` menambahkan halaman di atas tumpukan sehingga halaman sebelumnya tetap tersedia. Saya menggunakannya pada kartu Tambah Edukasi. `Navigator.pop()` menghapus route teratas, misalnya saat kembali dari form atau menutup dialog. `Navigator.pushReplacement()` mengganti halaman teratas. Opsi Home pada drawer menutup drawer dengan `pop()`, kemudian mengganti halaman aktif dengan `MyHomePage` menggunakan `pushReplacement()`. Di Chrome, saya bisa menggunakan Home untuk kembali ke halaman utama.

2. **Struktur halaman dan konsistensi tema**

   `Scaffold` menyediakan kerangka halaman, `AppBar` menampilkan judul, dan `Drawer` menyediakan menu navigasi yang sama. Saya memakai `LeftDrawer` pada halaman utama, Tambah Proyek, dan Tambah Edukasi. AppBar halaman utama dan Edukasi sama-sama mengambil `primary` serta `onPrimary` dari `Theme.of(context).colorScheme`, sehingga mengikuti tema indigo dari `MyApp`.

3. **Pemilihan tata letak formulir**

   Saya menggunakan `Column` agar kolom dibaca berurutan dari atas ke bawah. `Padding` memberi jarak dari tepi layar dan `SizedBox` memisahkan input supaya tidak terlalu rapat. `SingleChildScrollView` membuat input serta tombol Simpan tetap bisa dijangkau pada layar sempit atau saat keyboard mengurangi tinggi halaman. `SafeArea` menjaga isi dari area sistem perangkat. Nama institusi dan program studi memakai `TextFormField`, sedangkan jenjang menggunakan dropdown karena pilihannya terbatas.

4. **Peran key dan validasi**

   `GlobalKey<FormState>` memberi akses ke state form. Saat Simpan ditekan, `validate()` menjalankan `validator` setiap input. Jika ada kesalahan, pesan muncul pada kolom dan dialog tidak dibuka. Contohnya, nama institusi berupa tiga spasi ditolak karena hasil `trim()` kosong; teks lebih dari 100 karakter juga ditolak. Setelah semua valid, `save()` mengambil teks yang sudah dirapikan lalu dialog menampilkan institusi, program studi, dan jenjang. Jenis keyboard hanya membantu mengetik, bukan menjamin isi valid, karena pengguna masih dapat menempelkan teks yang salah.

#### Implementasi dan cara mencoba Tugas 8

Form baru berada di `lib/screens/education_form.dart`. Kartu aksi berada di `lib/widgets/project_card.dart`, sedangkan navigasi bersama berada di `lib/widgets/left_drawer.dart`. Pada Tugas 8, form menyimpan isian sementara dan menampilkan ringkasan. Pada Assignment 9, form ini diperbarui untuk menyimpan data ke Django melalui autentikasi token. Langkah berikut mendeskripsikan perilaku versi Tugas 8.

1. Jalankan aplikasi, lalu tekan kartu **Tambah Edukasi**.
2. Tekan **Simpan** dengan kolom kosong atau hanya spasi: pesan kesalahan harus muncul.
3. Isi institusi dan program studi (masing-masing maksimal 100 karakter), lalu pilih jenjang dan tekan **Simpan**. Periksa semua isian dalam dialog.
4. Tekan **Tutup** untuk kembali ke form. Gunakan tombol kembali perangkat, atau menu **Home** pada drawer di Chrome.
5. Buka ulang lewat opsi **Tambah Edukasi** pada drawer dan ulangi pada layar sempit.






### Assignment 9

Bagian yang diintegrasikan adalah **Education**, mengikuti form Tambah Edukasi dari Tugas 8. Backend lokal sebelumnya menyediakan Project dan Skill, sehingga model, serializer, migrasi, endpoint, dan admin Education ditambahkan pada repo Django pendamping. Field kontraknya adalah `id`, `institution`, `study_program`, dan `degree` (default `S1`). ID dibuat oleh server. Endpoint publik: `GET /api/v1/educations/` dan `GET /api/v1/educations/<uuid>/`. `POST /api/v1/educations/` memerlukan token akun pemilik (`is_superuser`), konsisten dengan izin tulis portofolio. Akun biasa mendapat 403.

1. **Model dan serialisasi JSON**

   `@JsonSerializable(fieldRename: FieldRename.snake)` mengubah `studyProgram` di Dart menjadi `study_program` yang dikenali serializer Django. `@JsonKey(includeToJson: false)` membuat ID dari server dapat dibaca tetapi tidak ikut dikirim saat membuat entri. Widget cukup membentuk objek `Education`; pemetaan JSON terpusat di model. Ini mencegah bug salah eja `studyProgram` pada POST yang menyebabkan Django menganggap `study_program` belum diisi, serta mencegah pengiriman ID lama ketika membuat entri baru. `degree` mendapat default `S1` jika tidak disediakan.

2. **Future dan ApiException**

   Future daftar dibuat pada `initState()` supaya rebuild UI tidak memulai GET berulang. Future baru hanya dibuat ketika refresh atau retry, dan ketika kembali dari form. `ApiException` membawa pesan serta status HTTP, sehingga UI membedakan validasi 400, sesi kedaluwarsa 401, izin 403, dan gangguan jaringan. Mengembalikan null akan menyamarkan kegagalan sebagai data kosong atau memicu kesalahan parsing yang tidak menjelaskan penyebabnya. Saat 401, `AuthState` menghapus token dan memberi tahu listener; form membuka login lagi sambil mempertahankan input. Setelah login, pengguna menekan Simpan kembali agar tidak terjadi POST ulang tanpa sengaja.

3. **SessionAuthentication dan TokenAuthentication**

   SessionAuthentication mengenali cookie sesi yang dikirim browser dan memerlukan perlindungan CSRF untuk request tulis. TokenAuthentication mengenali header `Authorization: Token <key>`, cocok untuk aplikasi Flutter yang mengelola token melalui `AuthState` dan `ApiClient`. Backend tetap mengaktifkan session untuk fitur web Django. Endpoint Education secara eksplisit memakai token agar POST mobile mengikuti kontrak tugas dan token tidak valid menghasilkan 401. Token Flutter disimpan di memori, sehingga restart aplikasi meminta login ulang. URL HTTPS digunakan pada deployment. Logout mencoba mencabut token di server dan selalu membersihkan sesi lokal; jika koneksi gagal, pencabutan server belum terjamin.

4. **Pipeline CI/CD dan kode hasil generasi**

   Job `build` memakai `very_good_workflows`: memasang Flutter/dependensi, menjalankan setup generator, memeriksa format, menjalankan analyzer, serta test dengan laporan coverage. `min_coverage: 0` berarti belum ada batas minimum persentase coverage, tetapi test yang gagal tetap menggagalkan job. Job `build_apk` baru berjalan jika `build` sukses, memasang Java/Flutter, mengambil dependensi, menghasilkan JSON, membangun APK release dengan URL backend, dan mengunggah artefak `app-release-apk`. Berkas `*.g.dart` diabaikan Git dan analyzer karena dapat diregenerasi dari model; CI wajib menjalankan generator sebelum analisis/build. Pada build_runner yang terpasang, opsi `--delete-conflicting-outputs` sudah diabaikan oleh tool, tetapi perintah tetap berhasil.

   Referensi: [workflow resmi very_good_workflows v2](https://github.com/VeryGoodOpenSource/very_good_workflows/blob/v2/.github/workflows/flutter_package.yml).

#### Setup backend dan Flutter

- [Repositori backend Django](https://github.com/Albert-Timmothy/myportofolio)
- [Basis API deployment](https://albert-timmothy-myportofolio.pws.cs.ui.ac.id/api/v1/)
- [Daftar Education deployment](https://albert-timmothy-myportofolio.pws.cs.ui.ac.id/api/v1/educations/)

URL deployment merupakan target integrasi; perubahan backend Education harus di-push dan di-deploy sebelum endpoint tersebut dapat digunakan. Keberhasilan deployment dan CI belum diklaim dari pemeriksaan lokal.

Dari folder backend `myportofolio`, aktifkan virtualenv lalu jalankan:

```sh
python -m pip install -r requirements.txt
python manage.py migrate
python manage.py createsuperuser
python manage.py runserver
```

Gunakan akun pemilik yang sudah ada jika tersedia; `createsuperuser` hanya diperlukan jika belum ada. Education juga terdaftar di `/admin/` untuk memverifikasi hasil simpan. Untuk Chrome lokal, gunakan konfigurasi development Django agar CORS localhost diizinkan. Untuk Flutter web terhadap deployment, tambahkan origin Flutter yang tepat pada `CORS_ALLOWED_ORIGINS` backend.

Dari folder Flutter:

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
```

Build debug Android mengizinkan HTTP lokal melalui manifest debug; release tetap menggunakan HTTPS. Android Emulator memakai `http://10.0.2.2:8000` sebagai alamat host, sedangkan perangkat fisik memerlukan alamat LAN komputer. Untuk APK release gunakan HTTPS deployment:

```sh
flutter build apk --release --dart-define=API_BASE_URL=https://albert-timmothy-myportofolio.pws.cs.ui.ac.id
```

Pastikan `dart` berasal dari SDK Flutter yang sama (`where.exe dart` pada Windows). Jika ada Dart lain di PATH, gunakan `C:/src/flutter/bin/dart.bat` atau perbaiki urutan PATH. Android SDK harus terpasang untuk build lokal. Workflow GitHub menyediakan lingkungan build Android. Repository variable `API_BASE_URL` dapat mengganti URL default workflow.

#### Hasil verifikasi lokal

- `flutter analyze`: tidak ada isu.
- `flutter test`: 13 tes lulus.
- Django `check` dan pemeriksaan migrasi: lulus; 3 tes API Education lulus.
- Pemeriksaan gabungan dengan tes Project lama: 15 dari 16 lulus. Satu tes Project masih mengharapkan 403 untuk tamu, sedangkan konfigurasi TokenAuthentication menghasilkan 401. Tes Education tidak terpengaruh.
- Build APK lokal belum berhasil karena Android SDK belum tersedia. CI, artefak APK, dan integrasi deployment perlu diverifikasi setelah push/deploy; belum ada commit atau push yang dilakukan.

#### Pengujian

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

Tes otomatis meliputi pemetaan JSON, GET publik tanpa token, POST dengan token, validasi 400, penghapusan sesi 401, error jaringan/server, logout, daftar/detail/refresh, serta login ulang dan penyimpanan form. Tes Django Education berada di `main/tests_education_api.py` pada repo backend:

```sh
python manage.py check
python manage.py makemigrations --check --dry-run
python manage.py test main.tests_education_api
```

Untuk pemeriksaan manual, buka Lihat Edukasi tanpa login, ketuk item untuk melihat semua field, lalu tarik daftar untuk refresh. Isi Tambah Edukasi dan tekan Simpan: aplikasi meminta login sebelum POST. Setelah berhasil, daftar terbaru terbuka. Verifikasi entri melalui Django Admin. Untuk menguji 401, cabut token setelah login melalui Django Admin/shell, kemudian kirim form: login dibuka kembali dan isian tetap ada. Uji pula server mati, daftar kosong, input tidak valid, serta logout.

Setelah commit dan push sendiri, buka Actions, pastikan kedua job hijau, dan unduh `app-release-apk`. Badge di atas menampilkan status aktual GitHub, bukan hasil tes lokal. Tautan pengumpulan harus menuju commit akhir. Panduan tiga kelompok feat ada di `docs/commit-plan.md`.

## AI Disclosure

Saya menggunakan ChatGPT/Codex untuk membantu membaca tugas, test. Strategi prompting saya bertahap: meminta pengecekan progres, mengikuti panduan instalasi, meminta untuk mengjarkan dan memandu mengerjakan tugas. Terkadang masih tidak mengerti tetapi meminta bantuan AI untuk memberi arahan kode saya secara otomatis dengan membaca tutorial juga sebagai acuan supaya mengerti
