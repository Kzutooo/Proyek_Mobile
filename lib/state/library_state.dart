import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/book.dart';
import '../models/book_recommendation.dart';
import '../models/book_review.dart';
import '../models/reading_item.dart';
import '../services/library_repository.dart';
import '../storage/local_database.dart';

class LibraryState extends ChangeNotifier {
  final LibraryRepository _repository;

  List<ReadingItem> _readingList = <ReadingItem>[];
  List<BookReview> _reviews = <BookReview>[];
  ReadingStatus? _selectedFilter;
  bool _isLoadingLocal = false;
  bool _isSyncing = false;
  String? _lastSyncMessage;
  String? _currentUid;

  StreamSubscription<List<ReadingItem>>? _cloudReadingSub;
  StreamSubscription<List<BookReview>>? _cloudReviewSub;

  LibraryState(this._repository);

  LibraryRepository get repository => _repository;
  List<ReadingItem> get readingList => List.unmodifiable(_readingList);
  List<BookReview> get reviews => List.unmodifiable(_reviews);
  ReadingStatus? get selectedFilter => _selectedFilter;
  bool get isLoadingLocal => _isLoadingLocal;
  bool get isSyncing => _isSyncing;
  String? get lastSyncMessage => _lastSyncMessage;

  int get unsyncedCount =>
      _readingList.where((e) => !e.isSynced).length +
      _reviews.where((e) => !e.isSynced).length;

  List<ReadingItem> get filteredReadingList {
    if (_selectedFilter == null) return readingList;
    return _readingList
        .where((item) => item.status == _selectedFilter)
        .toList(growable: false);
  }

  ReadingItem? findReadingItem(String bookKey) {
    for (final item in _readingList) {
      if (item.bookKey == bookKey) return item;
    }
    return null;
  }

  List<BookReview> reviewsForBook(String bookKey) {
    return _reviews
        .where((review) => review.bookKey == bookKey)
        .toList(growable: false);
  }

  int countByStatus(ReadingStatus status) {
    return _readingList.where((item) => item.status == status).length;
  }

  void setFilter(ReadingStatus? status) {
    if (_selectedFilter == status) return;
    _selectedFilter = status;
    notifyListeners();
  }

  Future<void> initialize({String? uid}) async {
    _currentUid = uid;
    await _cloudReadingSub?.cancel();
    await _cloudReviewSub?.cancel();
    _readingList = <ReadingItem>[];
    _reviews = <BookReview>[];
    _isLoadingLocal = true;
    notifyListeners();

    final storage = _repository.localStorage;
    if (storage is SqliteLocalDatabase) {
      await storage.useUser(uid);
    }

    try {
      _readingList = await _repository.loadReadingList();
      _reviews = await _repository.loadReviews();
    } finally {
      _isLoadingLocal = false;
      notifyListeners();
    }

    _attachCloudStreams(uid);
  }

  void _attachCloudStreams(String? uid) {
    _cloudReadingSub?.cancel();
    _cloudReviewSub?.cancel();

    if (uid == null || !_repository.cloudService.isAvailable) return;

    _cloudReadingSub = _repository.cloudService
        .watchReadingList(uid)
        .listen((cloudItems) async {
      for (final item in cloudItems) {
        await _repository.localStorage.upsertReadingItem(
          item.copyWith(isSynced: true),
        );
      }
      _readingList = await _repository.loadReadingList();
      notifyListeners();
    }, onError: (_) {});

    _cloudReviewSub = _repository.cloudService
        .watchReviews(uid)
        .listen((cloudReviews) async {
      for (final review in cloudReviews) {
        await _repository.localStorage.upsertReview(
          review.copyWith(isSynced: true),
        );
      }
      _reviews = await _repository.loadReviews();
      notifyListeners();
    }, onError: (_) {});
  }

  Future<SearchBooksResult> searchBooks(String query) {
    return _repository.searchBooks(query);
  }

  Future<BookRecommendation> submitRecommendation(
    BookRecommendation recommendation,
  ) {
    return _repository.submitRecommendation(recommendation);
  }

  Future<void> upsertReadingItem(Book book, ReadingStatus status) async {
    final item = ReadingItem(
      book: book,
      status: status,
      updatedAt: DateTime.now(),
      isSynced: false,
    );
    await _repository.saveReadingItem(item, uid: _currentUid);
    _readingList = await _repository.loadReadingList();
    notifyListeners();
  }

  Future<void> updateStatus(String bookKey, ReadingStatus newStatus) async {
    final existing = findReadingItem(bookKey);
    if (existing == null) return;
    await upsertReadingItem(existing.book, newStatus);
  }

  Future<void> removeReadingItem(ReadingItem item) async {
    await _repository.removeReadingItem(item, uid: _currentUid);
    _readingList = await _repository.loadReadingList();
    notifyListeners();
  }

  Future<void> saveReview({
    String? id,
    required Book book,
    required int rating,
    required String comment,
  }) async {
    final review = BookReview(
      id: id ?? 'rev_${DateTime.now().microsecondsSinceEpoch}',
      bookKey: book.key,
      bookTitle: book.title,
      rating: rating.clamp(1, 5),
      comment: comment.trim(),
      updatedAt: DateTime.now(),
      isSynced: false,
    );
    await _repository.saveReview(review, uid: _currentUid);
    _reviews = await _repository.loadReviews();
    notifyListeners();
  }

  Future<void> deleteReview(String reviewId) async {
    await _repository.removeReview(reviewId, uid: _currentUid);
    _reviews = await _repository.loadReviews();
    notifyListeners();
  }

  Future<SyncSummary> syncNow() async {
    if (_currentUid == null || !_repository.cloudService.isAvailable) {
      _lastSyncMessage =
          'Mode lokal aktif. Hubungkan Firebase untuk sinkronisasi cloud.';
      notifyListeners();
      return const SyncSummary(syncedReadingItems: 0, syncedReviews: 0);
    }

    _isSyncing = true;
    notifyListeners();

    try {
      final summary = await _repository.syncPendingChanges(_currentUid!);
      _readingList = await _repository.loadReadingList();
      _reviews = await _repository.loadReviews();
      _lastSyncMessage = summary.totalSynced > 0
          ? 'Berhasil menyinkronkan ${summary.totalSynced} item ke Firestore.'
          : 'Semua data sudah tersinkronisasi.';
      return summary;
    } catch (e) {
      _lastSyncMessage = 'Sinkronisasi tertunda (offline): $e';
      return const SyncSummary(syncedReadingItems: 0, syncedReviews: 0);
    } finally {
      _isSyncing = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _cloudReadingSub?.cancel();
    _cloudReviewSub?.cancel();
    super.dispose();
  }
}