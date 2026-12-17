import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/book.dart';
import '../models/book_review.dart';
import '../models/reading_item.dart';

abstract class LocalLibraryStorage {
  Future<void> cacheSearchResults(String query, List<Book> books);
  Future<List<Book>> getCachedBooks({String? query});

  Future<List<ReadingItem>> getReadingList();
  Future<void> upsertReadingItem(ReadingItem item);
  Future<void> updateReadingStatus(
    String bookKey,
    ReadingStatus status, {
    bool isSynced = false,
  });
  Future<void> deleteReadingItem(String bookKey);
  Future<List<ReadingItem>> getUnsyncedReadingItems();
  Future<void> markReadingItemSynced(String bookKey);

  Future<List<BookReview>> getReviews({String? bookKey});
  Future<void> upsertReview(BookReview review);
  Future<void> deleteReview(String reviewId);
  Future<List<BookReview>> getUnsyncedReviews();
  Future<void> markReviewSynced(String reviewId);
}

class SqliteLocalDatabase implements LocalLibraryStorage {
  static const _dbName = 'buku_kampus.db';
  static const _dbVersion = 1;

  static const tableCachedBooks = 'cached_books';
  static const tableReadingList = 'reading_list';
  static const tableReviews = 'reviews';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, _dbName);
    _database = await openDatabase(
      fullPath,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tableCachedBooks (
            book_key TEXT PRIMARY KEY,
            query_text TEXT NOT NULL,
            title TEXT NOT NULL,
            author TEXT NOT NULL,
            publish_year INTEGER,
            cover_url TEXT,
            subject TEXT,
            cached_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE $tableReadingList (
            book_key TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            author TEXT NOT NULL,
            publish_year INTEGER,
            cover_url TEXT,
            subject TEXT,
            status TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            is_synced INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE $tableReviews (
            id TEXT PRIMARY KEY,
            book_key TEXT NOT NULL,
            book_title TEXT NOT NULL,
            rating INTEGER NOT NULL,
            comment TEXT NOT NULL,
            updated_at TEXT NOT NULL,
            is_synced INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
    );
    return _database!;
  }

  @override
  Future<void> cacheSearchResults(String query, List<Book> books) async {
    final db = await database;
    final normalizedQuery = query.trim().toLowerCase();
    final now = DateTime.now().toIso8601String();
    await db.transaction((txn) async {
      await txn.delete(
        tableCachedBooks,
        where: 'query_text = ?',
        whereArgs: [normalizedQuery],
      );
      for (final book in books) {
        await txn.insert(
          tableCachedBooks,
          {
            ...book.toJson(),
            'query_text': normalizedQuery,
            'cached_at': now,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  @override
  Future<List<Book>> getCachedBooks({String? query}) async {
    final db = await database;
    List<Map<String, dynamic>> rows;
    if (query != null && query.trim().isNotEmpty) {
      final normalized = query.trim().toLowerCase();
      rows = await db.query(
        tableCachedBooks,
        where: 'query_text = ? OR LOWER(title) LIKE ?',
        whereArgs: [normalized, '%$normalized%'],
        orderBy: 'cached_at DESC',
      );
      if (rows.isEmpty) {
        rows = await db.query(
          tableCachedBooks,
          orderBy: 'cached_at DESC',
          limit: 20,
        );
      }
    } else {
      rows = await db.query(
        tableCachedBooks,
        orderBy: 'cached_at DESC',
        limit: 20,
      );
    }
    return rows.map(Book.fromJson).toList();
  }

  @override
  Future<List<ReadingItem>> getReadingList() async {
    final db = await database;
    final rows = await db.query(
      tableReadingList,
      orderBy: 'updated_at DESC',
    );
    return rows.map(ReadingItem.fromJson).toList();
  }

  @override
  Future<void> upsertReadingItem(ReadingItem item) async {
    final db = await database;
    await db.insert(
      tableReadingList,
      item.toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> updateReadingStatus(
    String bookKey,
    ReadingStatus status, {
    bool isSynced = false,
  }) async {
    final db = await database;
    await db.update(
      tableReadingList,
      {
        'status': status.code,
        'updated_at': DateTime.now().toIso8601String(),
        'is_synced': isSynced ? 1 : 0,
      },
      where: 'book_key = ?',
      whereArgs: [bookKey],
    );
  }

  @override
  Future<void> deleteReadingItem(String bookKey) async {
    final db = await database;
    await db.delete(
      tableReadingList,
      where: 'book_key = ?',
      whereArgs: [bookKey],
    );
  }

  @override
  Future<List<ReadingItem>> getUnsyncedReadingItems() async {
    final db = await database;
    final rows = await db.query(
      tableReadingList,
      where: 'is_synced = ?',
      whereArgs: [0],
    );
    return rows.map(ReadingItem.fromJson).toList();
  }

  @override
  Future<void> markReadingItemSynced(String bookKey) async {
    final db = await database;
    await db.update(
      tableReadingList,
      {'is_synced': 1},
      where: 'book_key = ?',
      whereArgs: [bookKey],
    );
  }

  @override
  Future<List<BookReview>> getReviews({String? bookKey}) async {
    final db = await database;
    final rows = bookKey != null
        ? await db.query(
            tableReviews,
            where: 'book_key = ?',
            whereArgs: [bookKey],
            orderBy: 'updated_at DESC',
          )
        : await db.query(
            tableReviews,
            orderBy: 'updated_at DESC',
          );
    return rows.map(BookReview.fromJson).toList();
  }

  @override
  Future<void> upsertReview(BookReview review) async {
    final db = await database;
    await db.insert(
      tableReviews,
      review.toDbMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> deleteReview(String reviewId) async {
    final db = await database;
    await db.delete(
      tableReviews,
      where: 'id = ?',
      whereArgs: [reviewId],
    );
  }

  @override
  Future<List<BookReview>> getUnsyncedReviews() async {
    final db = await database;
    final rows = await db.query(
      tableReviews,
      where: 'is_synced = ?',
      whereArgs: [0],
    );
    return rows.map(BookReview.fromJson).toList();
  }

  @override
  Future<void> markReviewSynced(String reviewId) async {
    final db = await database;
    await db.update(
      tableReviews,
      {'is_synced': 1},
      where: 'id = ?',
      whereArgs: [reviewId],
    );
  }
}
