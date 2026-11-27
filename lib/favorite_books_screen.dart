
import 'package:flutter/material.dart';

import 'book.dart';
import 'cover_image.dart';

class FavoriteBooksScreen extends StatelessWidget {
  final List<Book> savedBooks;

  const FavoriteBooksScreen({
    super.key,
    required this.savedBooks,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Favourite Books'),
      ),

      body: savedBooks.isEmpty
          ? const Center(
              child: Text(
                'You have not saved any books yet.',
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(
                vertical: 8,
              ),
              itemCount: savedBooks.length,
              itemBuilder: (context, index) {
                final book = savedBooks[index];

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: ListTile(
                    contentPadding:
                        const EdgeInsets.symmetric(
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
                      padding: const EdgeInsets.only(
                        top: 5,
                      ),
                      child: Text(
                        'By ${book.author}'
                        '${book.firstPublishYear != null ? '\nFirst published: ${book.firstPublishYear}' : ''}',
                      ),
                    ),

                    isThreeLine:
                        book.firstPublishYear != null,
                  ),
                );
              },
            ),
    );
  }
}
