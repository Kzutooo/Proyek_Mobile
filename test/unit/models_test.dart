import 'package:buku_kampus/models/book.dart';
import 'package:buku_kampus/models/book_recommendation.dart';
import 'package:buku_kampus/models/book_review.dart';
import 'package:buku_kampus/models/reading_item.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Model Unit Tests', () {
    test('Book.fromOpenLibraryJson memetakan field dengan benar', () {
      final book = Book.fromOpenLibraryJson({
        'key': '/works/OL82563W',
        'title': 'Clean Architecture',
        'author_name': ['Robert C. Martin', 'Co-Author'],
        'first_publish_year': 2017,
        'cover_i': 123456,
        'subject': ['Software architecture'],
      });

      expect(book.key, '/works/OL82563W');
      expect(book.docId, 'works_OL82563W');
      expect(book.title, 'Clean Architecture');
      expect(book.author, 'Robert C. Martin, Co-Author');
      expect(book.publishYear, 2017);
      expect(
        book.coverUrl,
        'https://covers.openlibrary.org/b/id/123456-M.jpg',
      );
      expect(book.subject, 'Software architecture');
    });

    test('Book.toJson dan Book.fromJson konsisten (round-trip)', () {
      const original = Book(
        key: '/works/OL999W',
        title: 'Flutter in Action',
        author: 'Eric Windmill',
        publishYear: 2020,
        coverUrl: 'https://example.com/cover.jpg',
        subject: 'Mobile Development',
      );

      final restored = Book.fromJson(original.toJson());
      expect(restored, equals(original));
      expect(restored.title, original.title);
      expect(restored.publishYear, 2020);
    });

    test('ReadingStatus.fromCode mengembalikan status tepat dan fallback aman', () {
      expect(
        ReadingStatus.fromCode('sedang_dibaca'),
        ReadingStatus.reading,
      );
      expect(ReadingStatus.fromCode('selesai'), ReadingStatus.finished);
      expect(ReadingStatus.fromCode('tidak_dikenal'), ReadingStatus.wantToRead);
    });

    test('BookReview membatasi rating antara 1 sampai 5', () {
      final high = BookReview.fromJson({
        'id': 'r1',
        'book_key': '/works/OL1W',
        'book_title': 'Clean Code',
        'rating': 9,
        'comment': 'Sangat bagus',
      });
      final low = BookReview.fromJson({
        'id': 'r2',
        'book_key': '/works/OL1W',
        'book_title': 'Clean Code',
        'rating': 0,
        'comment': 'Kurang cocok',
      });

      expect(high.rating, 5);
      expect(low.rating, 1);
    });

    test('BookRecommendation.toJson dan fromJson bekerja sesuai format API', () {
      const rec = BookRecommendation(
        bookTitle: 'Algorithms',
        author: 'Robert Sedgewick',
        courseName: 'Struktur Data',
        reason: 'Referensi utama kuliah',
      );

      final json = rec.toJson();
      expect(json['title'], 'Algorithms');
      expect(json['body'], 'Referensi utama kuliah');

      final parsed = BookRecommendation.fromJson({...json, 'id': 101});
      expect(parsed.id, 101);
      expect(parsed.bookTitle, 'Algorithms');
      expect(parsed.courseName, 'Struktur Data');
    });
  });
}
