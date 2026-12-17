class BookRecommendation {
  final int? id;
  final String bookTitle;
  final String author;
  final String courseName;
  final String reason;

  const BookRecommendation({
    this.id,
    required this.bookTitle,
    required this.author,
    required this.courseName,
    required this.reason,
  });

  factory BookRecommendation.fromJson(Map<String, dynamic> json) {
    return BookRecommendation(
      id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}'),
      bookTitle: json['title'] as String? ?? json['bookTitle'] as String? ?? '',
      author: json['author'] as String? ?? '-',
      courseName: json['courseName'] as String? ?? 'Umum',
      reason: json['body'] as String? ?? json['reason'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': bookTitle,
      'author': author,
      'courseName': courseName,
      'body': reason,
      'userId': 1,
    };
  }
}
