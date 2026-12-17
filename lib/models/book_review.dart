class BookReview {
  final String id;
  final String bookKey;
  final String bookTitle;
  final int rating;
  final String comment;
  final DateTime updatedAt;
  final bool isSynced;

  const BookReview({
    required this.id,
    required this.bookKey,
    required this.bookTitle,
    required this.rating,
    required this.comment,
    required this.updatedAt,
    this.isSynced = false,
  });

  factory BookReview.fromJson(Map<String, dynamic> json) {
    return BookReview(
      id: json['id'] as String? ?? '',
      bookKey: json['book_key'] as String? ?? '',
      bookTitle: json['book_title'] as String? ?? 'Tanpa Judul',
      rating: (json['rating'] as int? ?? 5).clamp(1, 5),
      comment: json['comment'] as String? ?? '',
      updatedAt:
          DateTime.tryParse(json['updated_at'] as String? ?? '') ??
          DateTime.now(),
      isSynced: json['is_synced'] == 1 || json['is_synced'] == true,
    );
  }

  Map<String, dynamic> toDbMap() {
    return {
      'id': id,
      'book_key': bookKey,
      'book_title': bookTitle,
      'rating': rating,
      'comment': comment,
      'updated_at': updatedAt.toIso8601String(),
      'is_synced': isSynced ? 1 : 0,
    };
  }

  Map<String, dynamic> toFirestoreMap() {
    return {
      'id': id,
      'book_key': bookKey,
      'book_title': bookTitle,
      'rating': rating,
      'comment': comment,
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  BookReview copyWith({
    String? id,
    String? bookKey,
    String? bookTitle,
    int? rating,
    String? comment,
    DateTime? updatedAt,
    bool? isSynced,
  }) {
    return BookReview(
      id: id ?? this.id,
      bookKey: bookKey ?? this.bookKey,
      bookTitle: bookTitle ?? this.bookTitle,
      rating: rating ?? this.rating,
      comment: comment ?? this.comment,
      updatedAt: updatedAt ?? this.updatedAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }
}
