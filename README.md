# BukuKampus — Katalog Buku Referensi & Daftar Bacaan Mahasiswa

Aplikasi Flutter Android untuk **Proyek Akhir Pemrograman Mobile (Bab XIV — Soal C: BukuKampus)**. Mahasiswa dapat mencari buku referensi mata kuliah dari Open Library API, menyimpannya ke daftar bacaan pribadi berdasarkan status bacaan, menulis catatan ulasan pribadi, serta mengusulkan buku referensi baru dengan dukungan pola **offline-first** dan integrasi **Firebase**.

## Anggota Kelompok & Pembagian Tugas

| No | Nama | NIM | Pembagian Tugas |
|---|---|---|---|
| 1 | Putri Aulia | 241011056 | UI/Navigasi, State Provider, Integrasi REST API |
| 2 | Elisa Steven Tandilo | 241011078 | SQLite Offline-First, Firebase (Auth, Firestore, Rules, FCM) |
| 3 | Indrianti | 241011112 | Unit/Widget/Integration Test, DevTools, Build Release & Laporan |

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
