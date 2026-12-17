import 'book.dart';

enum ReadingStatus {
  wantToRead('ingin_dibaca', 'Ingin Dibaca'),
  reading('sedang_dibaca', 'Sedang Dibaca'),
  finished('selesai', 'Selesai');

  final String code;
  final String label;

  const ReadingStatus(this.code, this.label);

  static ReadingStatus fromCode(String? code) {
    for (final status in ReadingStatus.values) {
      if (status.code == code) return status;
    }
    return ReadingStatus.wantToRead;
  }
}

class ReadingItem {
  final Book book;
  final ReadingStatus status;
  final DateTime updatedAt;
  final bool isSynced;

  const ReadingItem({
    required this.book,
    required this.status,
    required this.updatedAt,
    this.isSynced = false,
  });

  String get bookKey => book.key;
  String get docId => book.docId;

  factory ReadingItem.fromJson(Map<String, dynamic> json) {
    return ReadingItem(
      book: Book.fromJson(json),
      status: ReadingStatus.fromCode(json['status'] as String?),
      updatedAt:
          DateTime.tryParse(json['updated_at'] as String? ?? '') ??
          DateTime.now(),
      isSynced: json['is_synced'] == 1 || json['is_synced'] == true,
    );
  }

  Map<String, dynamic> toDbMap() {
    return {
      'book_key': book.key,
      'title': book.title,
      'author': book.author,
      'publish_year': book.publishYear,
      'cover_url': book.coverUrl,
      'subject': book.subject,
      'status': status.code,
      'updated_at': updatedAt.toIso8601String(),
      'is_synced': isSynced ? 1 : 0,
    };
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      'book_key': book.key,
      'title': book.title,
      'author': book.author,
      'publish_year': book.publishYear,
      'cover_url': book.coverUrl,
      'subject': book.subject,
      'status': status.code,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  ReadingItem copyWith({
    Book? book,
    ReadingStatus? status,
    DateTime? updatedAt,
    bool? isSynced,
  }) {
    return ReadingItem(
      book: book ?? this.book,
      status: status ?? this.status,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }
}
