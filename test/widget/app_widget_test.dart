import 'package:buku_kampus/main.dart';
import 'package:buku_kampus/models/book.dart';
import 'package:buku_kampus/models/reading_item.dart';
import 'package:buku_kampus/pages/book_detail_page.dart';
import 'package:buku_kampus/pages/reading_list_page.dart';
import 'package:buku_kampus/services/fcm_service.dart';
import 'package:buku_kampus/services/library_repository.dart';
import 'package:buku_kampus/state/auth_state.dart';
import 'package:buku_kampus/state/library_state.dart';
import 'package:buku_kampus/state/preferences_storage_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import '../helpers/fakes.dart';

Widget _buildTestApp({
  AppUser? initialUser,
  FakeBookApiService? apiService,
  FakeLocalLibraryStorage? localStorage,
}) {
  final cloud = FakeCloudLibraryService(isAvailable: false);
  final repo = LibraryRepository(
    apiService: apiService ?? FakeBookApiService(),
    localStorage: localStorage ?? FakeLocalLibraryStorage(),
    cloudService: cloud,
  );
  return BukuKampusApp(
    authState: AuthState(firebaseEnabled: false, initialUser: initialUser),
    preferencesState: PreferencesState(FakePreferencesStorage()),
    libraryState: LibraryState(repo),
    fcmService: FcmService(cloudService: cloud, enabled: false),
  );
}

void main() {
  group('Widget Tests BukuKampus', () {
    testWidgets('1. LoginPage memvalidasi input dan berhasil masuk mode demo',
        (tester) async {
      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      expect(find.text('BukuKampus'), findsOneWidget);

      // Submit kosong -> tampil pesan validasi
      final submitBtn = find.byKey(const Key('auth_submit_button'));
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pump();
      expect(find.text('Masukkan email yang valid'), findsOneWidget);

      // Isi email & sandi valid
      await tester.enterText(
        find.byKey(const Key('email_field')),
        'mahasiswa@kampus.ac.id',
      );
      await tester.enterText(
        find.byKey(const Key('password_field')),
        'rahasia123',
      );
      await tester.ensureVisible(submitBtn);
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('Katalog Buku'), findsOneWidget);
    });

    testWidgets('2. CatalogPage menampilkan daftar buku hasil API via FutureBuilder',
        (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          initialUser: const AppUser(
            uid: 'u1',
            email: 'mhs@kampus.ac.id',
            displayName: 'Budi',
            isDemo: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Clean Code'), findsOneWidget);
      expect(find.text('Design Patterns'), findsOneWidget);
    });

    testWidgets(
        '3. Tap buku di CatalogPage berpindah ke BookDetailPage dengan passing object Book',
        (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          initialUser: const AppUser(
            uid: 'u1',
            email: 'mhs@kampus.ac.id',
            displayName: 'Budi',
            isDemo: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Clean Code'));
      await tester.pumpAndSettle();

      expect(find.text('Detail Buku'), findsOneWidget);
      expect(find.text('Robert C. Martin'), findsOneWidget);
      expect(find.text('Status Daftar Bacaan'), findsOneWidget);
    });

    testWidgets('4. BookDetailPage mengubah status bacaan dan menyimpan ulasan',
        (tester) async {
      final cloud = FakeCloudLibraryService(isAvailable: false);
      final repo = LibraryRepository(
        apiService: FakeBookApiService(),
        localStorage: FakeLocalLibraryStorage(),
        cloudService: cloud,
      );
      final libraryState = LibraryState(repo);
      const book = Book(
        key: '/works/OL1W',
        title: 'Clean Code',
        author: 'Robert C. Martin',
        publishYear: 2008,
      );

      await tester.pumpWidget(
        ChangeNotifierProvider<LibraryState>.value(
          value: libraryState,
          child: const MaterialApp(
            home: BookDetailPage(book: book),
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('status_chip_sedang_dibaca')));
      await tester.pumpAndSettle();
      expect(
        libraryState.findReadingItem(book.key)?.status,
        ReadingStatus.reading,
      );

      await tester.tap(find.byKey(const Key('add_review_button')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('review_comment_field')),
        'Buku referensi wajib untuk clean coding.',
      );
      await tester.tap(find.byKey(const Key('save_review_button')));
      await tester.pumpAndSettle();

      expect(
        find.text('Buku referensi wajib untuk clean coding.'),
        findsOneWidget,
      );
    });

    testWidgets('5. ReadingListPage memfilter buku berdasarkan status bacaan',
        (tester) async {
      final cloud = FakeCloudLibraryService(isAvailable: false);
      final repo = LibraryRepository(
        apiService: FakeBookApiService(),
        localStorage: FakeLocalLibraryStorage(),
        cloudService: cloud,
      );
      final libraryState = LibraryState(repo);
      await libraryState.upsertReadingItem(
        const Book(key: '/works/1', title: 'Buku A', author: 'Penulis A'),
        ReadingStatus.wantToRead,
      );
      await libraryState.upsertReadingItem(
        const Book(key: '/works/2', title: 'Buku B', author: 'Penulis B'),
        ReadingStatus.finished,
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthState>(
              create: (_) => AuthState(firebaseEnabled: false),
            ),
            ChangeNotifierProvider<LibraryState>.value(value: libraryState),
          ],
          child: const MaterialApp(
            home: Scaffold(body: ReadingListPage()),
          ),
        ),
      );

      expect(find.text('Buku A'), findsOneWidget);
      expect(find.text('Buku B'), findsOneWidget);

      final selesaiChip = find.byKey(const Key('filter_selesai'));
      await tester.ensureVisible(selesaiChip);
      await tester.tap(selesaiChip);
      await tester.pumpAndSettle();

      expect(find.text('Buku A'), findsNothing);
      expect(find.text('Buku B'), findsOneWidget);
    });
  });
}
