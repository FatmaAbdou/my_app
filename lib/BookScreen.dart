
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

// Represents one book returned by the API.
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
    final int? coverId = json['cover_i'];

    return Book(
      title: json['title'] ?? 'Unknown Title',
      author: authors.isNotEmpty
          ? authors.first.toString()
          : 'Unknown Author',
      firstPublishYear: json['first_publish_year'] is int
          ? json['first_publish_year'] as int
          : null,
      coverUrl: coverId != null
          ? 'https://covers.openlibrary.org/b/id/$coverId-M.jpg'
          : null,
    );
  }
}

// Displays a cover image with loading and error handling.
class CoverImage extends StatelessWidget {
  final String? url;
  final double width;

  const CoverImage({ 
    super.key,
    required this.url,
    this.width = 65,
  });

  @override
  Widget build(BuildContext context) {
    if (url == null) {
      return SizedBox(
        width: width,
        height: width * 1.4,
        child: const Icon(Icons.menu_book_rounded),
      );
    }

    return Image.network(
      url!,
      width: width,
      height: width * 1.4,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) { //done downloading
          return child; // child is the finished image that flutter built for me
        }

        return SizedBox(
          width: width,
          height: width * 1.4,
          child: const Center(
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) { //Called when the download fails. Return anything — here an outline book 
        return SizedBox(
          width: width,
          height: width * 1.4,
          child: const Icon(Icons.menu_book_rounded),
        );
      },
    );
  }
}

// Fetches and displays books from Open Library.
class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  final Dio _dio = Dio();

  List<Book> books = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    fetchBooks();
  }

  Future<void> fetchBooks() async {
    try {
      final response = await _dio.get(
        'https://openlibrary.org/search.json',
        queryParameters: {
          'q': 'subject:fiction',
          'fields':
              'title,author_name,first_publish_year,cover_i',
          'limit': 20,
        },
      );

      final List<dynamic> docs =
          response.data['docs'] as List<dynamic>;

      final fetchedBooks = docs
          .map(
            (item) => Book.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList();

      if (!mounted) return;

      setState(() {
        books = fetchedBooks;
        isLoading = false;
        errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage =
            'Could not load books. Please check your connection.';
      });

      debugPrint('Error fetching books: $e');
    }
  }

  @override
  void dispose() {
    _dio.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget body;

    if (isLoading) {
      body = const Center(
        child: CircularProgressIndicator(),
      );
    } else if (errorMessage != null) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.cloud_off_rounded,
                size: 48,
              ),
              const SizedBox(height: 12),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    isLoading = true;
                    errorMessage = null;
                  });
                  fetchBooks();
                },
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    } else if (books.isEmpty) {
      body = const Center(
        child: Text('No books found.'),
      );
    } else {
      body = ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: books.length,
        itemBuilder: (context, index) {
          final book = books[index];

          return Card(
            margin: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 10,
              ),
              leading: CoverImage(url: book.coverUrl),
              title: Text(
                book.title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Text(
                  'By ${book.author}'
                  '${book.firstPublishYear != null ? '\nFirst published: ${book.firstPublishYear}' : ''}',
                ),
              ),
              isThreeLine: book.firstPublishYear != null,
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Books'),
      ),
      body: SafeArea(child: body),
    );
  }
}
