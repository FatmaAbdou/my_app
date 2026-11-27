
import 'package:flutter/material.dart';

import '../book.dart';
import '../cover_image.dart';
import '../books_view_model.dart';
import '../favorite_books_screen.dart';
import 'profile_screen.dart';
import 'buddies_screen.dart';

// Displays books fetched from Open Library.
class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  late final BooksViewModel viewModel;

  @override
  void initState() {
    super.initState();

    viewModel = BooksViewModel();
    viewModel.load();
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Books'),
        actions: [
          // Open the user's profile.
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'My Profile',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProfileScreen(),
                ),
              );
            },
          ),

          // Open the Reading Buddies screen.
          IconButton(
            icon: const Icon(Icons.groups),
            tooltip: 'Reading Buddies',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const BuddiesScreen(),
                ),
              );
            },
          ),

          // Open favorite books.
          IconButton(
            icon: const Icon(Icons.bookmark_rounded),
            tooltip: 'Favorite Books',
            onPressed: () {
              final savedBooks = viewModel.books
                  .where(
                    (book) => viewModel.favoriteTitles
                        .contains(book.title),
                  )
                  .toList();

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => FavoriteBooksScreen(
                    savedBooks: savedBooks,
                  ),
                ),
              );
            },
          ),
        ],
      ),

      body: SafeArea(
        child: ListenableBuilder(
          listenable: viewModel,
          builder: (context, child) {
            // Show loading indicator if there are no books yet.
            if (viewModel.isLoading && viewModel.books.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            // Show an error only if there are no cached books to display.
            if (viewModel.errorMessage != null &&
                viewModel.books.isEmpty) {
              return Center(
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
                        viewModel.errorMessage!,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () {
                          viewModel.load();
                        },
                        child: const Text('Try Again'),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (viewModel.books.isEmpty) {
              return const Center(
                child: Text('No books found.'),
              );
            }

            return Column(
              children: [
                // If fetching failed but cached books exist,
                // display the books and a small offline message.
                if (viewModel.errorMessage != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    color: Colors.orange.withValues(alpha: 0.15),
                    child: Text(
                      'Could not refresh books. Showing saved books instead.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.orange.shade900,
                      ),
                    ),
                  ),

                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: viewModel.books.length,
                    itemBuilder: (context, index) {
                      final Book book = viewModel.books[index];

                      final bool isFavorite =
                          viewModel.favoriteTitles.contains(book.title);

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

                          leading: CoverImage(
                            url: book.coverUrl,
                          ),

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

                          isThreeLine:
                              book.firstPublishYear != null,

                          // Toggle favorite status.
                          trailing: IconButton(
                            icon: Icon(
                              isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: isFavorite ? Colors.red : null,
                            ),
                            tooltip: isFavorite
                                ? 'Remove from favorites'
                                : 'Add to favorites',
                            onPressed: () {
                              viewModel.toggleFavorite(book.title);
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
