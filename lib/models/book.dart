class Book {
  final String key;
  final String title;
  final String author;
  final int? publishYear;
  final String? coverUrl;
  final String? subject;

  const Book({
    required this.key,
    required this.title,
    required this.author,
    this.publishYear,
    this.coverUrl,
    this.subject,
  });

  /// Safe Firestore document ID (Firestore IDs cannot contain '/').
  String get docId => key.replaceAll('/', '_').replaceAll(RegExp(r'^_+'), '');

  factory Book.fromOpenLibraryJson(Map<String, dynamic> json) {
    final rawKey = (json['key'] as String?)?.trim();
    final title = (json['title'] as String?)?.trim();
    final authors = json['author_name'];
    String authorName = 'Penulis Tidak Diketahui';
    if (authors is List && authors.isNotEmpty) {
      authorName = authors.take(2).map((e) => e.toString()).join(', ');
    }

    final int? coverId = json['cover_i'] is int
        ? json['cover_i'] as int
        : int.tryParse('${json['cover_i'] ?? ''}');

    final subjects = json['subject'];
    String? firstSubject;
    if (subjects is List && subjects.isNotEmpty) {
      firstSubject = subjects.first.toString();
    }

    final int? year = json['first_publish_year'] is int
        ? json['first_publish_year'] as int
        : int.tryParse('${json['first_publish_year'] ?? ''}');

    return Book(
      key: (rawKey != null && rawKey.isNotEmpty)
          ? rawKey
          : '/works/${(title ?? 'book').hashCode}',
      title: (title != null && title.isNotEmpty) ? title : 'Tanpa Judul',
      author: authorName,
      publishYear: year,
      coverUrl: coverId != null
          ? 'https://covers.openlibrary.org/b/id/$coverId-M.jpg'
          : null,
      subject: firstSubject,
    );
  }

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      key: json['book_key'] as String? ?? json['key'] as String? ?? '',
      title: json['title'] as String? ?? 'Tanpa Judul',
      author: json['author'] as String? ?? 'Penulis Tidak Diketahui',
      publishYear: json['publish_year'] is int
          ? json['publish_year'] as int
          : int.tryParse('${json['publish_year'] ?? ''}'),
      coverUrl: json['cover_url'] as String?,
      subject: json['subject'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'book_key': key,
      'title': title,
      'author': author,
      'publish_year': publishYear,
      'cover_url': coverUrl,
      'subject': subject,
    };
  }

  Book copyWith({
    String? key,
    String? title,
    String? author,
    int? publishYear,
    String? coverUrl,
    String? subject,
  }) {
    return Book(
      key: key ?? this.key,
      title: title ?? this.title,
      author: author ?? this.author,
      publishYear: publishYear ?? this.publishYear,
      coverUrl: coverUrl ?? this.coverUrl,
      subject: subject ?? this.subject,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Book && runtimeType == other.runtimeType && key == other.key;

  @override
  int get hashCode => key.hashCode;
}
