import 'dart:async';

import 'package:buku_kampus/models/book.dart';
import 'package:buku_kampus/models/book_recommendation.dart';
import 'package:buku_kampus/models/book_review.dart';
import 'package:buku_kampus/models/reading_item.dart';
import 'package:buku_kampus/services/firestore_service.dart';
import 'package:buku_kampus/services/open_library_service.dart';
import 'package:buku_kampus/storage/local_database.dart';
import 'package:buku_kampus/storage/preferences_storage.dart';

class FakePreferencesStorage implements PreferencesStorage {
  bool darkMode = false;
  bool gridView = false;
  List<String> history = <String>[];
  String lastQuery = 'software engineering';

  @override
  Future<bool> getDarkMode() async => darkMode;

  @override
  Future<void> setDarkMode(bool value) async => darkMode = value;

  @override
  Future<bool> getGridView() async => gridView;

  @override
  Future<void> setGridView(bool value) async => gridView = value;

  @override
  Future<List<String>> getSearchHistory() async => List<String>.from(history);

  @override
  Future<void> saveSearchHistory(List<String> value) async {
    history = List<String>.from(value);
  }

  @override
  Future<String> getLastQuery() async => lastQuery;

  @override
  Future<void> setLastQuery(String query) async => lastQuery = query;
}

class FakeBookApiService implements BookApiService {
  List<Book> searchResult;
  bool shouldThrowOnSearch;
  String errorMessage;

  FakeBookApiService({
    List<Book>? searchResult,
    this.shouldThrowOnSearch = false,
    this.errorMessage = 'Tidak ada koneksi internet.',
  }) : searchResult = searchResult ??
            const [
              Book(
                key: '/works/OL1W',
                title: 'Clean Code',
                author: 'Robert C. Martin',
                publishYear: 2008,
                subject: 'Software Engineering',
              ),
              Book(
                key: '/works/OL2W',
                title: 'Design Patterns',
                author: 'Erich Gamma',
                publishYear: 1994,
                subject: 'Computer Science',
              ),
            ];

  @override
  Future<List<Book>> searchBooks(String query, {int limit = 20}) async {
    if (shouldThrowOnSearch) {
      throw ApiException(errorMessage);
    }
    return searchResult;
  }

  @override
  Future<BookRecommendation> submitRecommendation(
    BookRecommendation recommendation,
  ) async {
    return BookRecommendation(
      id: 101,
      bookTitle: recommendation.bookTitle,
      author: recommendation.author,
      courseName: recommendation.courseName,
      reason: recommendation.reason,
    );
  }
}

class FakeLocalLibraryStorage implements LocalLibraryStorage {
  final Map<String, List<Book>> _cache = {};
  final Map<String, ReadingItem> _readingList = {};
  final Map<String, BookReview> _reviews = {};

  @override
  Future<void> cacheSearchResults(String query, List<Book> books) async {
    _cache[query.trim().toLowerCase()] = List<Book>.from(books);
  }

  @override
  Future<List<Book>> getCachedBooks({String? query}) async {
    if (query != null) {
      final hit = _cache[query.trim().toLowerCase()];
      if (hit != null && hit.isNotEmpty) return List<Book>.from(hit);
    }
    return _cache.values.expand((e) => e).toList();
  }

  @override
  Future<List<ReadingItem>> getReadingList() async {
    final items = _readingList.values.toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return items;
  }

  @override
  Future<void> upsertReadingItem(ReadingItem item) async {
    _readingList[item.bookKey] = item;
  }

  @override
  Future<void> updateReadingStatus(
    String bookKey,
    ReadingStatus status, {
    bool isSynced = false,
  }) async {
    final existing = _readingList[bookKey];
    if (existing != null) {
      _readingList[bookKey] = existing.copyWith(
        status: status,
        updatedAt: DateTime.now(),
        isSynced: isSynced,
      );
    }
  }

  @override
  Future<void> deleteReadingItem(String bookKey) async {
    _readingList.remove(bookKey);
  }

  @override
  Future<List<ReadingItem>> getUnsyncedReadingItems() async {
    return _readingList.values.where((e) => !e.isSynced).toList();
  }

  @override
  Future<void> markReadingItemSynced(String bookKey) async {
    final existing = _readingList[bookKey];
    if (existing != null) {
      _readingList[bookKey] = existing.copyWith(isSynced: true);
    }
  }

  @override
  Future<List<BookReview>> getReviews({String? bookKey}) async {
    final list = _reviews.values.where(
      (r) => bookKey == null || r.bookKey == bookKey,
    ).toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  @override
  Future<void> upsertReview(BookReview review) async {
    _reviews[review.id] = review;
  }

  @override
  Future<void> deleteReview(String reviewId) async {
    _reviews.remove(reviewId);
  }

  @override
  Future<List<BookReview>> getUnsyncedReviews() async {
    return _reviews.values.where((e) => !e.isSynced).toList();
  }

  @override
  Future<void> markReviewSynced(String reviewId) async {
    final existing = _reviews[reviewId];
    if (existing != null) {
      _reviews[reviewId] = existing.copyWith(isSynced: true);
    }
  }
}

class FakeCloudLibraryService implements CloudLibraryService {
  @override
  bool isAvailable;
  bool shouldFailWrites;

  final Map<String, ReadingItem> cloudReading = {};
  final Map<String, BookReview> cloudReviews = {};
  String? savedFcmToken;

  FakeCloudLibraryService({
    this.isAvailable = false,
    this.shouldFailWrites = false,
  });

  @override
  Stream<List<ReadingItem>> watchReadingList(String uid) =>
      const Stream.empty();

  @override
  Future<void> upsertReadingItem(String uid, ReadingItem item) async {
    if (shouldFailWrites) throw Exception('Offline');
    cloudReading[item.docId] = item.copyWith(isSynced: true);
  }

  @override
  Future<void> deleteReadingItem(String uid, String docId) async {
    if (shouldFailWrites) throw Exception('Offline');
    cloudReading.remove(docId);
  }

  @override
  Stream<List<BookReview>> watchReviews(String uid) => const Stream.empty();

  @override
  Future<void> upsertReview(String uid, BookReview review) async {
    if (shouldFailWrites) throw Exception('Offline');
    cloudReviews[review.id] = review.copyWith(isSynced: true);
  }

  @override
  Future<void> deleteReview(String uid, String reviewId) async {
    if (shouldFailWrites) throw Exception('Offline');
    cloudReviews.remove(reviewId);
  }

  @override
  Future<void> saveFcmToken(String uid, String token) async {
    savedFcmToken = token;
  }
}
