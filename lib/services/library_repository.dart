import '../models/book.dart';
import '../models/book_recommendation.dart';
import '../models/book_review.dart';
import '../models/reading_item.dart';
import '../storage/local_database.dart';
import 'firestore_service.dart';
import 'open_library_service.dart';

class SearchBooksResult {
  final List<Book> books;
  final bool isFromCache;
  final String? infoMessage;

  const SearchBooksResult({
    required this.books,
    this.isFromCache = false,
    this.infoMessage,
  });
}

class SyncSummary {
  final int syncedReadingItems;
  final int syncedReviews;

  const SyncSummary({
    required this.syncedReadingItems,
    required this.syncedReviews,
  });

  int get totalSynced => syncedReadingItems + syncedReviews;
}

class LibraryRepository {
  final BookApiService apiService;
  final LocalLibraryStorage localStorage;
  final CloudLibraryService cloudService;

  const LibraryRepository({
    required this.apiService,
    required this.localStorage,
    required this.cloudService,
  });

  /// Pola offline-first: ambil dari API dan cache ke SQLite.
  /// Jika API gagal / offline, tampilkan hasil cache terakhir dari SQLite.
  Future<SearchBooksResult> searchBooks(String query) async {
    try {
      final books = await apiService.searchBooks(query);
      if (books.isNotEmpty) {
        await localStorage.cacheSearchResults(query, books);
      }
      return SearchBooksResult(books: books, isFromCache: false);
    } on ApiException catch (e) {
      final cached = await localStorage.getCachedBooks(query: query);
      if (cached.isNotEmpty) {
        return SearchBooksResult(
          books: cached,
          isFromCache: true,
          infoMessage: '${e.message} (${cached.length} buku dari cache offline)',
        );
      }
      rethrow;
    }
  }

  Future<BookRecommendation> submitRecommendation(
    BookRecommendation recommendation,
  ) {
    return apiService.submitRecommendation(recommendation);
  }

  Future<List<ReadingItem>> loadReadingList() {
    return localStorage.getReadingList();
  }

  Future<ReadingItem> saveReadingItem(
    ReadingItem item, {
    String? uid,
  }) async {
    final localItem = item.copyWith(isSynced: false);
    await localStorage.upsertReadingItem(localItem);

    if (uid != null && cloudService.isAvailable) {
      try {
        await cloudService
            .upsertReadingItem(uid, localItem)
            .timeout(const Duration(seconds: 3));
        await localStorage.markReadingItemSynced(localItem.bookKey);
        return localItem.copyWith(isSynced: true);
      } catch (_) {
        // Tetap tersimpan lokal dengan isSynced = false untuk disinkronkan nanti.
      }
    }
    return localItem;
  }

  Future<void> removeReadingItem(ReadingItem item, {String? uid}) async {
    await localStorage.deleteReadingItem(item.bookKey);
    if (uid != null && cloudService.isAvailable) {
      try {
        await cloudService
            .deleteReadingItem(uid, item.docId)
            .timeout(const Duration(seconds: 3));
      } catch (_) {}
    }
  }

  Future<List<BookReview>> loadReviews({String? bookKey}) {
    return localStorage.getReviews(bookKey: bookKey);
  }

  Future<BookReview> saveReview(
    BookReview review, {
    String? uid,
  }) async {
    final localReview = review.copyWith(isSynced: false);
    await localStorage.upsertReview(localReview);

    if (uid != null && cloudService.isAvailable) {
      try {
        await cloudService
            .upsertReview(uid, localReview)
            .timeout(const Duration(seconds: 3));
        await localStorage.markReviewSynced(localReview.id);
        return localReview.copyWith(isSynced: true);
      } catch (_) {}
    }
    return localReview;
  }

  Future<void> removeReview(String reviewId, {String? uid}) async {
    await localStorage.deleteReview(reviewId);
    if (uid != null && cloudService.isAvailable) {
      try {
        await cloudService
            .deleteReview(uid, reviewId)
            .timeout(const Duration(seconds: 3));
      } catch (_) {}
    }
  }

  /// Sinkronisasi seluruh data yang dibuat/diubah saat offline ke Firestore.
  Future<SyncSummary> syncPendingChanges(String uid) async {
    if (!cloudService.isAvailable) {
      return const SyncSummary(syncedReadingItems: 0, syncedReviews: 0);
    }

    int syncedReading = 0;
    int syncedReviews = 0;

    final pendingReading = await localStorage.getUnsyncedReadingItems();
    for (final item in pendingReading) {
      await cloudService
          .upsertReadingItem(uid, item)
          .timeout(const Duration(seconds: 3));
      await localStorage.markReadingItemSynced(item.bookKey);
      syncedReading++;
    }

    final pendingReviews = await localStorage.getUnsyncedReviews();
    for (final review in pendingReviews) {
      await cloudService
          .upsertReview(uid, review)
          .timeout(const Duration(seconds: 3));
      await localStorage.markReviewSynced(review.id);
      syncedReviews++;
    }

    return SyncSummary(
      syncedReadingItems: syncedReading,
      syncedReviews: syncedReviews,
    );
  }
}