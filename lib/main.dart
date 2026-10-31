
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'BookScreen.dart';
import 'SignupScreen.dart';
import 'WelcomeScreen.dart';

void main() {
  runApp(const BookNookApp());
}

const Color bookNookPlum = Color(0xFF76546A);
const Color bookNookRose = Color(0xFFE8D6DF);
const Color bookNookCream = Color(0xFFF8F3EF);
const Color bookNookText = Color(0xFF3D3039);

class BookNookApp extends StatefulWidget {
  const BookNookApp({super.key});

  @override
  State<BookNookApp> createState() => _BookNookAppState();
}

class _BookNookAppState extends State<BookNookApp> {
  ThemeMode _themeMode = ThemeMode.light;

  late final GoRouter _router;

  @override
  void initState() {
    super.initState();

    _router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) {
            return StartScreen(
              onToggleTheme: _toggleTheme,
            );
          },
        ),
        GoRoute(
          path: '/signup',
          builder: (context, state) {
            return SignUpScreen(
              onContinue: (name) {
                context.push('/welcome', extra: name);
              },
            );
          },
        ),
        GoRoute(
          path: '/welcome',
          builder: (context, state) {
            final name = state.extra as String? ?? 'Reader';

            return WelcomeScreen(
              name: name,
              onExploreBooks: () {
                context.push('/books');
              },
            );
          },
        ),
        GoRoute(
          path: '/books',
          builder: (context, state) => BooksScreen(),
          
        ),
      ],
    );
  }

  void _toggleTheme() {
    setState(() {
 if (_themeMode == ThemeMode.light) {
        _themeMode = ThemeMode.dark;
      } 
 else {
        _themeMode = ThemeMode.light;
      }
    });
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Book Nook',
      debugShowCheckedModeBanner: false,
      routerConfig: _router,
      themeMode: _themeMode,

      // Original light theme
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: bookNookCream,
        colorScheme: ColorScheme.fromSeed(
          seedColor: bookNookPlum,
          brightness: Brightness.light,
          surface: bookNookCream,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: bookNookPlum,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: bookNookPlum,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(
              horizontal: 28,
              vertical: 16,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: bookNookPlum,
          ),
        ),
      ),

      // Original dark theme
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: bookNookPlum,
          brightness: Brightness.dark,
          surface: const Color(0xFF292229),
        ),
        scaffoldBackgroundColor: const Color(0xFF211B21),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF332631),
          foregroundColor: bookNookCream,
          centerTitle: true,
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF332B33),
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: bookNookRose,
            foregroundColor: bookNookText,
            padding: const EdgeInsets.symmetric(
              horizontal: 28,
              vertical: 16,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: bookNookRose,
          ),
        ),
      ),
    );
  }
}

class StartScreen extends StatelessWidget {
  final VoidCallback onToggleTheme;

  const StartScreen({
    super.key,
    required this.onToggleTheme,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark =
        Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 46,
                  backgroundColor: isDark
                      ? const Color(0xFF493746)
                      : bookNookRose,
                  child: Icon(
                    Icons.menu_book_rounded,
                    size: 48,
                    color: isDark
                        ? bookNookRose
                        : bookNookPlum,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Book Nook',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'A quiet corner for curious minds.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 32),

                // Browse books from the API
                ElevatedButton(
                  onPressed: () => context.push('/books'),
                  child: const Text(
                    'Browse Books',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 8),

                // Create a reader profile
                TextButton.icon(
                  onPressed: () => context.push('/signup'),
                  icon: const Icon(
                    Icons.person_outline_rounded,
                  ),
                  label: const Text('Create Your Profile'),
                ),
                const SizedBox(height: 8),

                // Theme toggle
                TextButton.icon(
                  onPressed: onToggleTheme,
                  icon: Icon(
                    isDark
                        ? Icons.light_mode_rounded
                        : Icons.dark_mode_rounded,
                  ),
                  label: Text(
                    isDark
                        ? 'Switch to Light Theme'
                        : 'Switch to Dark Theme',
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
