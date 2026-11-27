
class Book {
  final String title;
  final String author;
  final int? firstPublishYear;
  final String? coverUrl;

  const Book({
    required this.title,
    required this.author,
    this.firstPublishYear,
    this.coverUrl,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    final List<dynamic> authors = json['author_name'] ?? [];
    final dynamic year = json['first_publish_year'];
    final int? coverId = json['cover_i'];

    return Book(
      title: json['title'] ?? 'Unknown Title',
      author: authors.isNotEmpty
          ? authors.first.toString()
          : 'Unknown Author',
      firstPublishYear: year is int ? year : null,
      coverUrl: coverId != null
          ? 'https://covers.openlibrary.org/b/id/$coverId-M.jpg'
          : null,
    );
  }

  // Convert Book into a Map for SQLite.
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'author': author,
      'firstPublishYear': firstPublishYear,
      'coverUrl': coverUrl,
    };
  }

  // Convert a SQLite Map back into a Book.
  factory Book.fromMap(Map<String, dynamic> map) {
    return Book(
      title: map['title'] as String,
      author: map['author'] as String? ?? 'Unknown Author',
      firstPublishYear: map['firstPublishYear'] as int?,
      coverUrl: map['coverUrl'] as String?,
    );
  }
}
