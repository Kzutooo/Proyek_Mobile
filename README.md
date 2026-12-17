# BukuKampus — Katalog Buku Referensi & Daftar Bacaan Mahasiswa

Aplikasi Flutter Android untuk **Proyek Akhir Pemrograman Mobile (Bab XIV — Soal C: BukuKampus)**. Mahasiswa dapat mencari buku referensi mata kuliah dari Open Library API, menyimpannya ke daftar bacaan pribadi berdasarkan status bacaan, menulis catatan ulasan pribadi, serta mengusulkan buku referensi baru dengan dukungan pola **offline-first** dan integrasi **Firebase**.

## Anggota Kelompok & Pembagian Tugas
> Silakan lengkapi nama, NIM, dan pembagian tugas kelompok Anda sebelum pengumpulan:

| No | Nama | NIM | Pembagian Tugas |
|---|---|---|---|
| 1 | *(Isi Nama Anggota 1)* | *(NIM)* | UI/Navigasi, State Provider, Integrasi REST API |
| 2 | *(Isi Nama Anggota 2)* | *(NIM)* | SQLite Offline-First, Firebase (Auth, Firestore, Rules, FCM) |
| 3 | *(Isi Nama Anggota 3)* | *(NIM)* | Unit/Widget/Integration Test, DevTools, Build Release & Laporan |

## Fitur Utama
- **Autentikasi & AuthGate**: Login dan registrasi email/kata sandi via Firebase Auth (dilengkapi *Mode Demo Lokal* otomatis bila `flutterfire configure` belum dijalankan).
- **Katalog & Pencarian Buku**: Pencarian buku referensi melalui Open Library Search API menggunakan `FutureBuilder` dengan penanganan loading, error, data kosong, dan timeout, plus toggle tampilan List/Grid serta riwayat pencarian.
- **Detail Buku (Passing Data Object Model)**: Menampilkan detail buku (sampul, judul, penulis, tahun, subjek), pengaturan status daftar bacaan, serta catatan ulasan pribadi.
- **Daftar Bacaan**: Filter status (*Semua*, *Ingin Dibaca*, *Sedang Dibaca*, *Selesai*), pemindahan status cepat, pembacaan realtime Firestore (`StreamBuilder`), dan sinkronisasi data offline.
- **Ulasan Pribadi & Usulan Buku Referensi**: CRUD catatan ulasan dengan rating bintang (1–5) serta formulir kirim usulan buku referensi mata kuliah via REST API (`POST`).
- **Preferensi & Notifikasi FCM**: Penyimpanan preferensi tema gelap/terang, tampilan grid/list, dan riwayat pencarian pada `shared_preferences`, serta manajemen izin, token, dan penerimaan notifikasi FCM (foreground, background, terminated).

## Struktur Folder
```text
buku_kampus/
├── lib/
│   ├── main.dart
│   ├── auth_gate.dart
│   ├── firebase_options.dart
│   ├── models/
│   │   ├── book.dart
│   │   ├── reading_item.dart
│   │   ├── book_review.dart
│   │   └── book_recommendation.dart
│   ├── state/
│   │   ├── auth_state.dart
│   │   ├── library_state.dart
│   │   └── preferences_storage_state.dart
│   ├── services/
│   │   ├── open_library_service.dart
│   │   ├── firestore_service.dart
│   │   ├── fcm_service.dart
│   │   └── library_repository.dart
│   ├── storage/
│   │   ├── preferences_storage.dart
│   │   └── local_database.dart
│   └── pages/
│       ├── login_page.dart
│       ├── home_shell_page.dart
│       ├── catalog_page.dart
│       ├── book_detail_page.dart
│       ├── reading_list_page.dart
│       ├── reviews_page.dart
│       ├── recommend_book_page.dart
│       └── profile_settings_page.dart
├── test/
│   ├── helpers/fakes.dart
│   ├── unit/
│   └── widget/
├── integration_test/app_test.dart
├── firestore.rules
└── README.md
```

## Endpoint REST API
1. **GET** `https://openlibrary.org/search.json?q={keyword}&limit=20&fields=key,title,author_name,first_publish_year,cover_i,subject`
   Digunakan untuk pencarian buku referensi dan di-cache ke tabel `cached_books` SQLite.
2. **POST** `https://jsonplaceholder.typicode.com/posts`
   Digunakan pada halaman **Usulkan Buku Referensi** untuk operasi tulis REST API (`BookRecommendation.toJson()` / `fromJson()`).

## Struktur Data
### SQLite (`buku_kampus.db`)
1. `cached_books`: `book_key` (PK), `query_text`, `title`, `author`, `publish_year`, `cover_url`, `subject`, `cached_at`
2. `reading_list`: `book_key` (PK), `title`, `author`, `publish_year`, `cover_url`, `subject`, `status`, `updated_at`, `is_synced`
3. `reviews`: `id` (PK), `book_key`, `book_title`, `rating`, `comment`, `updated_at`, `is_synced`

### Cloud Firestore
- `users/{uid}`: `{ fcmToken, tokenUpdatedAt }`
- `users/{uid}/reading_list/{bookDocId}`: `{ book_key, title, author, publish_year, cover_url, subject, status, updated_at }`
- `users/{uid}/reviews/{reviewId}`: `{ id, book_key, book_title, rating, comment, updated_at }`

Aturan keamanan tersedia di `firestore.rules` (membatasi akses baca/tulis hanya untuk `request.auth.uid == userId` serta validasi status dan rating 1–5).

## Cara Menjalankan Aplikasi
```bash
flutter pub get
flutter run
```

### Menghubungkan Firebase Asli
1. Buat project di [Firebase Console](https://console.firebase.google.com/), aktifkan **Authentication (Email/Password)**, **Cloud Firestore**, dan **Cloud Messaging**.
2. Jalankan konfigurasi FlutterFire:
   ```bash
   flutterfire configure
   ```
3. Publikasikan isi `firestore.rules` pada tab **Firestore Database → Rules**, lalu uji di **Rules Playground**.

## Cara Menjalankan Quality Gate & Pengujian
```bash
# Analisis statis (wajib 0 error)
flutter analyze

# Unit test (12 test) & Widget test (5 test)
flutter test

# Integration test pada emulator/perangkat Android
flutter test integration_test/app_test.dart
```

## Panduan Build Release (APK & AAB)
1. Buat keystore latihan:
   ```bash
   keytool -genkey -v -keystore android/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. Salin `android/key.properties.example` menjadi `android/key.properties` dan isi kredensial keystore Anda (file ini otomatis diabaikan oleh `.gitignore`).
3. Bangun APK dan AAB release:
   ```bash
   flutter build apk --release
   flutter build appbundle --release
   ```
   Hasil build berada di `build/app/outputs/flutter-apk/app-release.apk` dan `build/app/outputs/bundle/release/app-release.aab`.
