
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'book.dart';
import 'db_helper.dart';

class BooksViewModel extends ChangeNotifier {
  static const String _favoriteKey = 'favorite_book_titles';

  final Dio _dio = Dio();

  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  // Use the single DBHelper instance (Singleton).
  final DBHelper _dbHelper = DBHelper.instance;

  List<Book> books = [];

  Set<String> favoriteTitles = {};

  bool isLoading = true;

  String? errorMessage;

  // Load favorites, cached books, then fetch fresh books.
  Future<void> load() async {
    await _loadFavorites();
    await _loadCachedBooks();
    await fetchBooks();
  }

  // Load previously saved favorite titles.
  Future<void> _loadFavorites() async {
    try {
      final savedTitles =
          await _prefs.getStringList(_favoriteKey) ?? [];

      favoriteTitles = savedTitles.toSet();

      notifyListeners();
    } catch (e) {
      debugPrint('Error loading favorite books: $e');
    }
  }

  // Load books from SQLite before making an API request.
  Future<void> _loadCachedBooks() async {
    try {
      final cachedBooks = await _dbHelper.getCachedBooks();

      if (cachedBooks.isNotEmpty) {
        books = cachedBooks;

        isLoading = false;
        errorMessage = null;

        notifyListeners();
      }
    } catch (e) {
      // SQLite is not supported on Flutter Web.
      debugPrint('Error loading cached books: $e');
    }
  }

  // Fetch books from Open Library.
  Future<void> fetchBooks() async {
    isLoading = books.isEmpty;
    errorMessage = null;

    notifyListeners();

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

      final freshBooks = docs
          .map(
            (item) => Book.fromJson(
              item as Map<String, dynamic>,
            ),
          )
          .toList();

      // Use the API results as a fallback.
      List<Book> booksToDisplay = freshBooks;

      try {
        // Insert only books that are not already cached.
        await _dbHelper.cacheBooks(freshBooks);

        // Retrieve the stored books.
        // Existing cached records are preserved.
        final cachedBooks = await _dbHelper.getCachedBooks();

        if (cachedBooks.isNotEmpty) {
          booksToDisplay = cachedBooks;
        }
      } catch (e) {
        // For example, SQLite may be unavailable on Flutter Web.
        debugPrint('Error using SQLite cache: $e');
      }

      books = booksToDisplay;

      isLoading = false;
      errorMessage = null;

      notifyListeners();
    } catch (e) {
      isLoading = false;

      // Keep cached books visible if the API request fails.
      if (books.isEmpty) {
        errorMessage =
            'Could not load books. Please check your connection.';
      } else {
        errorMessage = null;
      }

      notifyListeners();

      debugPrint('Error fetching books: $e');
    }
  }

  // Add or remove a favorite book.
  Future<void> toggleFavorite(String title) async {
    if (favoriteTitles.contains(title)) {
      favoriteTitles.remove(title);
    } else {
      favoriteTitles.add(title);
    }

    notifyListeners();

    // Save the updated favorites.
    try {
      await _prefs.setStringList(
        _favoriteKey,
        favoriteTitles.toList(),
      );
    } catch (e) {
      debugPrint('Error saving favorite books: $e');
    }
  }

  @override
  void dispose() {
    _dio.close();
    super.dispose();
  }
}
