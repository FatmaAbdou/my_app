
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'SignupScreen.dart';
import 'main.dart';

class WelcomeScreen extends StatelessWidget {
  final String name;
  final VoidCallback onExploreBooks;

  const WelcomeScreen({
    super.key,
    required this.name,
    required this.onExploreBooks,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Welcome to Book Nook'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
  Icons.auto_stories,
  size: 56,
  color: Theme.of(context).colorScheme.primary,
),
                const SizedBox(height: 28),
                Text(
                  'Welcome, $name!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'A quiet corner for curious minds.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Your next favorite story is waiting for you.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: onExploreBooks,
                  icon: const Icon(Icons.auto_stories_rounded),
                  label: const Text('Explore Books'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
