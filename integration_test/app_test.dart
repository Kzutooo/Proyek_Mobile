import 'package:buku_kampus/main.dart';
import 'package:buku_kampus/services/fcm_service.dart';
import 'package:buku_kampus/services/library_repository.dart';
import 'package:buku_kampus/state/auth_state.dart';
import 'package:buku_kampus/state/library_state.dart';
import 'package:buku_kampus/state/preferences_storage_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/helpers/fakes.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Alur end-to-end: login, lihat detail buku, simpan ke daftar bacaan',
      (tester) async {
    final cloud = FakeCloudLibraryService(isAvailable: false);
    final repo = LibraryRepository(
      apiService: FakeBookApiService(),
      localStorage: FakeLocalLibraryStorage(),
      cloudService: cloud,
    );

    await tester.pumpWidget(
      BukuKampusApp(
        authState: AuthState(firebaseEnabled: false),
        preferencesState: PreferencesState(FakePreferencesStorage()),
        libraryState: LibraryState(repo),
        fcmService: FcmService(cloudService: cloud, enabled: false),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Login
    await tester.enterText(
      find.byKey(const Key('email_field')),
      'mahasiswa@kampus.ac.id',
    );
    await tester.enterText(
      find.byKey(const Key('password_field')),
      '123456',
    );
    final submitBtn = find.byKey(const Key('auth_submit_button'));
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    // 2. Buka detail buku dari katalog
    expect(find.text('Clean Code'), findsOneWidget);
    await tester.tap(find.text('Clean Code'));
    await tester.pumpAndSettle();

    // 3. Tandai sebagai Sedang Dibaca
    await tester.tap(find.byKey(const Key('status_chip_sedang_dibaca')));
    await tester.pumpAndSettle();

    // 4. Kembali ke Home & pindah ke tab Daftar Bacaan
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bacaan'));
    await tester.pumpAndSettle();

    // 5. Pastikan buku tampil di Daftar Bacaan
    expect(find.text('Clean Code'), findsOneWidget);
    expect(find.textContaining('Sedang Dibaca'), findsWidgets);
  });
}
