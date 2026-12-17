import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/book.dart';
import '../models/book_recommendation.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

abstract class BookApiService {
  Future<List<Book>> searchBooks(String query, {int limit = 20});
  Future<BookRecommendation> submitRecommendation(
    BookRecommendation recommendation,
  );
}

class OpenLibraryService implements BookApiService {
  static const _openLibraryBase = 'https://openlibrary.org/search.json';
  static const _recommendationBase =
      'https://jsonplaceholder.typicode.com/posts';
  static const _timeout = Duration(seconds: 10);

  final http.Client _client;

  OpenLibraryService({http.Client? client}) : _client = client ?? http.Client();

  @override
  Future<List<Book>> searchBooks(String query, {int limit = 20}) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      return <Book>[];
    }

    final uri = Uri.parse(_openLibraryBase).replace(
      queryParameters: {
        'q': trimmed,
        'limit': '$limit',
        'fields': 'key,title,author_name,first_publish_year,cover_i,subject',
      },
    );

    try {
      final response = await _client.get(uri).timeout(_timeout);
      if (response.statusCode != 200) {
        throw ApiException(
          'Gagal memuat katalog buku (HTTP ${response.statusCode}).',
          statusCode: response.statusCode,
        );
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final docs = decoded['docs'] as List<dynamic>? ?? <dynamic>[];
      return docs
          .whereType<Map<String, dynamic>>()
          .map(Book.fromOpenLibraryJson)
          .toList();
    } on TimeoutException {
      throw const ApiException(
        'Koneksi ke Open Library timeout. Periksa jaringan Anda.',
      );
    } on SocketException {
      throw const ApiException(
        'Tidak ada koneksi internet. Menampilkan data cache lokal jika tersedia.',
      );
    } on FormatException {
      throw const ApiException('Format respons dari server tidak valid.');
    }
  }

  @override
  Future<BookRecommendation> submitRecommendation(
    BookRecommendation recommendation,
  ) async {
    final uri = Uri.parse(_recommendationBase);
    try {
      final response = await _client
          .post(
            uri,
            headers: {'Content-Type': 'application/json; charset=UTF-8'},
            body: jsonEncode(recommendation.toJson()),
          )
          .timeout(_timeout);

      if (response.statusCode != 201 && response.statusCode != 200) {
        throw ApiException(
          'Gagal mengirim rekomendasi buku (HTTP ${response.statusCode}).',
          statusCode: response.statusCode,
        );
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      return BookRecommendation.fromJson(decoded);
    } on TimeoutException {
      throw const ApiException(
        'Pengiriman rekomendasi timeout. Coba lagi nanti.',
      );
    } on SocketException {
      throw const ApiException(
        'Tidak ada koneksi internet untuk mengirim rekomendasi.',
      );
    } on FormatException {
      throw const ApiException('Respons server rekomendasi tidak valid.');
    }
  }
}
