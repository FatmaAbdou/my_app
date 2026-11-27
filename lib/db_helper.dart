
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import 'book.dart';

class DBHelper {
  // Private constructor.
  DBHelper._privateConstructor();

  // The single instance of DBHelper.
  static final DBHelper instance = DBHelper._privateConstructor();

  // Factory constructor returns the same instance.
  factory DBHelper() {
    return instance;
  }

  // Shared database initialization future.
  // This also prevents multiple connections from opening simultaneously.
  static Future<Database>? _database;

  Future<Database> get database {
    return _database ??= _initDB();
  }

  // Initialize the SQLite database.
  Future<Database> _initDB() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'books.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE books (
            title TEXT PRIMARY KEY,
            author TEXT,
            firstPublishYear INTEGER,
            coverUrl TEXT
          )
        ''');
      },
    );
  }

  // Cache books without replacing existing records.
  Future<void> cacheBooks(List<Book> books) async {
  final db = await database;

  for (final book in books) {
    // Check whether this book is already cached.
    final existingBook = await db.query(
      'books',
      columns: ['title'],
      where: 'title = ?',
      whereArgs: [book.title],
      limit: 1,
    );

    // Insert only if the book does not already exist.
    if (existingBook.isEmpty) {
      await db.insert(
        'books',
        book.toMap(),
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
  }
}

  // Retrieve all books from the SQLite cache.
  Future<List<Book>> getCachedBooks() async {
    final db = await database;

    final result = await db.query('books');

    return result.map((map) => Book.fromMap(map)).toList();
  }

  // Close the database connection when appropriate.
  Future<void> closeDatabase() async {
    if (_database != null) {
      final db = await _database!;
      await db.close();
      _database = null;
    }
  }
}
