
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../book.dart';
import '../cover_image.dart';
import '../books_view_model.dart';
import '../favorite_books_screen.dart';
import '../calibration_store.dart';
import 'profile_screen.dart';
import 'buddies_screen.dart';
import 'bookshops_screen.dart';

// Displays books fetched from Open Library.
class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  late final BooksViewModel viewModel;

  StreamSubscription<AccelerometerEvent>? _shakeSubscription;

  final CalibrationStore _calibrationStore = CalibrationStore();

  List<double> _offsets = [0.0, 0.0, 0.0];

  DateTime? _lastShakeTime;

  bool _showingSurpriseDialog = false;

  @override
  void initState() {
    super.initState();

    viewModel = BooksViewModel();
    viewModel.load();

    _loadCalibrationOffsets();

    // Listen for phone movement.
    _shakeSubscription = accelerometerEventStream().listen(
      _onAccelerometerEvent,
      onError: (error) {
        debugPrint('Accelerometer error: $error');
      },
    );
  }

  // Load saved calibration offsets.
  // If calibration was skipped, the default offsets are zero.
  Future<void> _loadCalibrationOffsets() async {
    try {
      final offsets = await _calibrationStore.loadOffsets();

      if (!mounted) return;

      setState(() {
        _offsets = offsets;
      });
    } catch (e) {
      debugPrint('Could not load calibration offsets: $e');
    }
  }

  // Detect shaking using corrected accelerometer readings.
  void _onAccelerometerEvent(AccelerometerEvent event) {
    if (!mounted) return;

    // Ignore shakes if BooksScreen is not currently visible.
    if (ModalRoute.of(context)?.isCurrent != true) return;

    // Do not open another dialog if one is already showing.
    if (_showingSurpriseDialog) return;

    // Correct readings using saved calibration offsets.
    final x = event.x - _offsets[0];
    final y = event.y - _offsets[1];
    final z = event.z - _offsets[2];

    // Calculate total acceleration force.
    final force = math.sqrt(
      x * x + y * y + z * z,
    );

    // Detect a shake when force differs significantly from gravity.
    if ((force - 9.81).abs() > 8.0) {
      final now = DateTime.now();

      // Debounce: allow only one detection per second.
      if (_lastShakeTime != null &&
          now.difference(_lastShakeTime!) <
              const Duration(seconds: 1)) {
        return;
      }

      _lastShakeTime = now;

      _showSurpriseBook();
    }
  }

  // Display a randomly selected book.
  Future<void> _showSurpriseBook() async {
    if (!mounted ||
        _showingSurpriseDialog ||
        viewModel.books.isEmpty) {
      return;
    }

    final random = math.Random();

    final Book book = viewModel.books[
        random.nextInt(viewModel.books.length)];

    _showingSurpriseDialog = true;

    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Text('Surprise Me!'),

            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CoverImage(
                  url: book.coverUrl,
                ),

                const SizedBox(height: 16),

                Text(
                  book.title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'By ${book.author}',
                  textAlign: TextAlign.center,
                ),

                if (book.firstPublishYear != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    'First published: ${book.firstPublishYear}',
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),

            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: const Text('Shake again'),
              ),

              ElevatedButton.icon(
                onPressed: () {
                  // Save the selected book to favorites.
                  viewModel.toggleFavorite(book.title);

                  Navigator.pop(dialogContext);

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Book saved to Favorite Books!',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.favorite),
                label: const Text('Save to Reading List'),
              ),
            ],
          );
        },
      );
    } finally {
      _showingSurpriseDialog = false;
    }
  }

  @override
  void dispose() {
    // Stop listening to the accelerometer.
    _shakeSubscription?.cancel();

    viewModel.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Books'),
        actions: [
          // Open nearby bookshops.
          IconButton(
            icon: const Icon(Icons.storefront),
            tooltip: 'Bookshops Near You',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const BookshopsScreen(),
                ),
              );
            },
          ),

          // Open the user's profile.
          IconButton(
            icon: const Icon(Icons.person),
            tooltip: 'My Profile',
            onPressed: () async {
              await Navigator.push<void>(
                context,
                MaterialPageRoute(
                  builder: (context) => const ProfileScreen(),
                ),
              );

              // Reload offsets in case the user recalibrated.
              await _loadCalibrationOffsets();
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

            // Show an error only if there are no cached books.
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
                // display the books and an offline message.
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
