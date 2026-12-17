import 'package:buku_kampus/models/book.dart';
import 'package:buku_kampus/models/reading_item.dart';
import 'package:buku_kampus/services/library_repository.dart';
import 'package:buku_kampus/state/library_state.dart';
import 'package:buku_kampus/state/preferences_storage_state.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/fakes.dart';

void main() {
  group('LibraryState & Offline-First Unit Tests', () {
    late FakeBookApiService fakeApi;
    late FakeLocalLibraryStorage fakeLocal;
    late FakeCloudLibraryService fakeCloud;
    late LibraryState libraryState;

    setUp(() async {
      fakeApi = FakeBookApiService();
      fakeLocal = FakeLocalLibraryStorage();
      fakeCloud = FakeCloudLibraryService(isAvailable: true);
      final repo = LibraryRepository(
        apiService: fakeApi,
        localStorage: fakeLocal,
        cloudService: fakeCloud,
      );
      libraryState = LibraryState(repo);
      await libraryState.initialize(uid: 'user-1');
    });

    test('searchBooks menyimpan cache saat online dan fallback saat offline',
        () async {
      final onlineResult = await libraryState.searchBooks('clean');
      expect(onlineResult.isFromCache, isFalse);
      expect(onlineResult.books.length, 2);

      fakeApi.shouldThrowOnSearch = true;
      final offlineResult = await libraryState.searchBooks('clean');
      expect(offlineResult.isFromCache, isTrue);
      expect(offlineResult.books.length, 2);
    });

    test('upsertReadingItem, updateStatus, dan filter status bekerja benar',
        () async {
      const book = Book(
        key: '/works/OL1W',
        title: 'Clean Code',
        author: 'Robert C. Martin',
      );

      await libraryState.upsertReadingItem(book, ReadingStatus.wantToRead);
      expect(libraryState.readingList.length, 1);
      expect(libraryState.countByStatus(ReadingStatus.wantToRead), 1);

      await libraryState.updateStatus(book.key, ReadingStatus.reading);
      libraryState.setFilter(ReadingStatus.reading);
      expect(libraryState.filteredReadingList.length, 1);

      libraryState.setFilter(ReadingStatus.finished);
      expect(libraryState.filteredReadingList, isEmpty);
    });

    test('data yang dibuat saat offline disinkronkan saat syncNow dipanggil',
        () async {
      fakeCloud.shouldFailWrites = true;
      const book = Book(
        key: '/works/OL2W',
        title: 'Design Patterns',
        author: 'Erich Gamma',
      );

      await libraryState.upsertReadingItem(book, ReadingStatus.wantToRead);
      await libraryState.saveReview(
        book: book,
        rating: 5,
        comment: 'Wajib dibaca mahasiswa SE',
      );

      expect(libraryState.unsyncedCount, 2);

      fakeCloud.shouldFailWrites = false;
      final summary = await libraryState.syncNow();

      expect(summary.syncedReadingItems, 1);
      expect(summary.syncedReviews, 1);
      expect(libraryState.unsyncedCount, 0);
      expect(fakeCloud.cloudReading.length, 1);
      expect(fakeCloud.cloudReviews.length, 1);
    });
  });

  group('PreferencesState Unit Tests', () {
    test('menyimpan preferensi tema, grid, dan riwayat pencarian', () async {
      final storage = FakePreferencesStorage();
      final pref = PreferencesState(storage);
      await pref.loadPreferences();

      await pref.toggleDarkMode(true);
      await pref.toggleGridView(true);
      await pref.recordSearchQuery('flutter');
      await pref.recordSearchQuery('algorithms');
      await pref.recordSearchQuery('flutter');

      expect(pref.isDarkMode, isTrue);
      expect(pref.isGridView, isTrue);
      expect(pref.searchHistory, ['flutter', 'algorithms']);

      await pref.clearSearchHistory();
      expect(pref.searchHistory, isEmpty);
    });
  });
}
