import 'dart:convert';

import 'package:buku_kampus/models/book_recommendation.dart';
import 'package:buku_kampus/services/open_library_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  group('OpenLibraryService Unit Tests', () {
    test('searchBooks mengembalikan daftar buku saat HTTP 200', () async {
      final mockClient = MockClient((request) async {
        expect(request.url.host, 'openlibrary.org');
        expect(request.url.queryParameters['q'], 'flutter');
        return http.Response(
          jsonEncode({
            'docs': [
              {
                'key': '/works/OL10W',
                'title': 'Flutter Apprentice',
                'author_name': ['Ray Wenderlich'],
                'first_publish_year': 2021,
              },
            ],
          }),
          200,
        );
      });

      final service = OpenLibraryService(client: mockClient);
      final books = await service.searchBooks('flutter');

      expect(books.length, 1);
      expect(books.first.title, 'Flutter Apprentice');
    });

    test('searchBooks melempar ApiException saat status HTTP error', () async {
      final mockClient = MockClient((_) async => http.Response('Error', 503));
      final service = OpenLibraryService(client: mockClient);

      expect(
        () => service.searchBooks('dart'),
        throwsA(isA<ApiException>()),
      );
    });

    test('submitRecommendation mengirim POST dan mengembalikan ID', () async {
      final mockClient = MockClient((request) async {
        expect(request.method, 'POST');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({...body, 'id': 101}),
          201,
        );
      });

      final service = OpenLibraryService(client: mockClient);
      final result = await service.submitRecommendation(
        const BookRecommendation(
          bookTitle: 'Refactoring',
          author: 'Martin Fowler',
          courseName: 'RPL',
          reason: 'Sangat relevan untuk tugas proyek',
        ),
      );

      expect(result.id, 101);
      expect(result.bookTitle, 'Refactoring');
    });
  });
}
